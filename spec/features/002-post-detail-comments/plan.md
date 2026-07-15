# Feature 002 — Post Detail & Native Comments — Implementation Plan

## Architecture Overview

```
PostListView (existing)
  └── PostListItem.onTap ──navigates──▶ PostDetailPage(postId)
                                          │  BlocProvider.value(PostListCubit)  ← same instance, no new state source
                                          ▼
                                        PostDetailView
                                          ├── reads Post via state.postById(postId)   [reused from 001]
                                          ├── like button → cubit.toggleLike(postId)  [reused from 001]
                                          └── BlocProvider(create: CommentsCubit(...)..loadComments(postId))
                                                └── CommentsSection
                                                      ├── GetComments (usecase)
                                                      └── CommentsRepository (abstract, domain)
                                                            └── CommentsRepositoryImpl (data)
                                                                  └── CommentsNativeDatasource
                                                                        └── MethodChannel
                                                                              ├── Android → MainActivity.kt → HttpURLConnection
                                                                              └── iOS → AppDelegate.swift → URLSession
```

**Two independent verticals, one screen:** post detail/like reuses Feature 001's `PostListCubit` unchanged; comments get a brand-new, self-contained Cubit/usecase/repository/datasource stack. They compose in `PostDetailView` but never share state — a failed comments fetch cannot affect the post/like state and vice versa.

---

## 1. Domain Layer

### 1.1 Entity — `Comment`

Pure Dart, no Flutter/package imports, extends `Equatable`.

```dart
final class Comment extends Equatable {
  const Comment({
    required this.id,
    required this.postId,
    required this.name,
    required this.email,
    required this.body,
  });

  final int id;
  final int postId;
  final String name;
  final String email;
  final String body;

  @override
  List<Object?> get props => [id, postId, name, email, body];
}
```

### 1.2 Repository Contract — `CommentsRepository`

```dart
abstract class CommentsRepository {
  /// Fetches all comments for [postId] via the native platform bridge.
  Future<List<Comment>> getComments(int postId);
}
```

### 1.3 Usecase — `GetComments`

```dart
class GetComments {
  const GetComments(this._repository);
  final CommentsRepository _repository;

  Future<List<Comment>> call(int postId) => _repository.getComments(postId);
}
```

### 1.4 State addition — `PostListState.postById` (from the original 002 plan)

```dart
/// Returns the post matching [id], or null if not found.
Post? postById(int id) {
  for (final post in posts) {
    if (post.id == id) return post;
  }
  return null;
}
```

---

## 2. Data Layer

### 2.1 DTO — `CommentDto`

Hand-written `fromJson` — no code generation. Lives in `data/datasources/models/comment_dto.dart`.

```dart
final class CommentDto extends Equatable {
  const CommentDto({
    required this.id,
    required this.postId,
    required this.name,
    required this.email,
    required this.body,
  });

  factory CommentDto.fromJson(Map<Object?, Object?> json) {
    final id = json['id'];
    final postId = json['postId'];
    final name = json['name'];
    final email = json['email'];
    final body = json['body'];

    if (id is! int || postId is! int || name is! String ||
        email is! String || body is! String) {
      throw const FormatException('Invalid comment JSON');
    }

    return CommentDto(id: id, postId: postId, name: name, email: email, body: body);
  }

  final int id;
  final int postId;
  final String name;
  final String email;
  final String body;

  @override
  List<Object?> get props => [id, postId, name, email, body];
}
```

> Note the `Map<Object?, Object?>` typing — Flutter's standard method channel codec decodes native maps with `Object?` keys/values, not `String`/`dynamic` directly.

### 2.2 Datasource — `CommentsNativeDatasource`

```dart
abstract class CommentsNativeDatasource {
  Future<List<CommentDto>> fetchComments(int postId);
}

class CommentsNativeDatasourceImpl implements CommentsNativeDatasource {
  CommentsNativeDatasourceImpl({
    MethodChannel channel = const MethodChannel('com.pinapp.pinapp_challenge/comments'),
  }) : _channel = channel;

  final MethodChannel _channel;

  @override
  Future<List<CommentDto>> fetchComments(int postId) async {
    try {
      final result = await _channel.invokeMethod<List<Object?>>(
        'getComments',
        {'postId': postId},
      );

      if (result == null) throw const ParseException();

      return result
          .map((item) => CommentDto.fromJson(item as Map<Object?, Object?>))
          .toList();
    } on PlatformException catch (exception) {
      throw _mapPlatformException(exception);
    } on FormatException {
      throw const ParseException();
    }
  }

  Exception _mapPlatformException(PlatformException exception) {
    switch (exception.code) {
      case 'NETWORK_ERROR':
        return const NetworkException();
      case 'SERVER_ERROR':
        return const ServerException();
      case 'PARSE_ERROR':
        return const ParseException();
      default:
        return const NetworkException();
    }
  }
}
```

**Testability:** the `MethodChannel` is constructor-injected (with a default), so tests can pass a channel wired to `TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler`.

### 2.3 Repository Implementation — `CommentsRepositoryImpl`

```dart
class CommentsRepositoryImpl implements CommentsRepository {
  CommentsRepositoryImpl({required this._datasource});
  final CommentsNativeDatasource _datasource;

  @override
  Future<List<Comment>> getComments(int postId) async {
    final dtos = await _datasource.fetchComments(postId);
    return dtos.map(_toEntity).toList();
  }

  Comment _toEntity(CommentDto dto) => Comment(
    id: dto.id,
    postId: dto.postId,
    name: dto.name,
    email: dto.email,
    body: dto.body,
  );
}
```

---

## 3. Presentation Layer

### 3.1 State — `CommentsState`

```dart
enum CommentsStatus { initial, loading, success, failure }

final class CommentsState extends Equatable {
  const CommentsState({
    this.status = CommentsStatus.initial,
    this.comments = const [],
    this.errorMessage,
  });

  final CommentsStatus status;
  final List<Comment> comments;
  final String? errorMessage;

  bool get isEmpty => status == CommentsStatus.success && comments.isEmpty;

  CommentsState copyWith({...});

  @override
  List<Object?> get props => [status, comments, errorMessage];
}
```

### 3.2 Cubit — `CommentsCubit`

```dart
class CommentsCubit extends Cubit<CommentsState> {
  CommentsCubit({required GetComments getComments})
      : _getComments = getComments,
        super(const CommentsState());

  final GetComments _getComments;

  Future<void> loadComments(int postId) async {
    emit(state.copyWith(status: CommentsStatus.loading));
    try {
      final comments = await _getComments(postId);
      emit(state.copyWith(status: CommentsStatus.success, comments: comments));
    } on NetworkException catch (e) {
      emit(state.copyWith(status: CommentsStatus.failure, errorMessage: e.message));
    } on ServerException catch (e) {
      emit(state.copyWith(status: CommentsStatus.failure, errorMessage: e.message));
    } on ParseException catch (e) {
      emit(state.copyWith(status: CommentsStatus.failure, errorMessage: e.message));
    }
  }
}
```

### 3.3 Navigation (unchanged from original 002 plan)

`PostListItem` gains `onTap`; `PostListView` pushes `PostDetailPage` wrapped in `BlocProvider.value(value: cubit)` for the **existing** `PostListCubit` only. `CommentsCubit` is provided separately, inside `PostDetailPage`/`PostDetailView`, since it is specific to that screen instance.

### 3.4 Widgets

| Widget | Role |
|--------|------|
| `PostDetailPage` | Wraps `PostDetailView` in a fresh `BlocProvider<CommentsCubit>` (created here, with DI wiring: `CommentsNativeDatasourceImpl` → `CommentsRepositoryImpl` → `GetComments` → `CommentsCubit`), and triggers `loadComments(postId)`. The `PostListCubit` is *not* created here — it's already provided by the navigating route. |
| `PostDetailView` | `BlocBuilder<PostListCubit, PostListState>` for post/like content; renders `CommentsSection` below it. |
| `CommentsSection` | `BlocBuilder<CommentsCubit, CommentsState>`; renders loading spinner / comment list (`name`, `email`, `body` per item) / empty state / error+retry. Purely dumb — all decisions read from `CommentsState`. |

```dart
class PostDetailPage extends StatelessWidget {
  const PostDetailPage({required this.postId, super.key});
  final int postId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        const datasource = CommentsNativeDatasourceImpl();
        final repository = CommentsRepositoryImpl(datasource: datasource);
        return CommentsCubit(getComments: GetComments(repository))
          ..loadComments(postId);
      },
      child: PostDetailView(postId: postId),
    );
  }
}
```

---

## 4. Native Implementation

### 4.1 Android — `MainActivity.kt`

- Register a `MethodChannel` named `com.pinapp.pinapp_challenge/comments` in `configureFlutterEngine`.
- On method `getComments`, read `postId` from `call.arguments`, launch a coroutine (`Dispatchers.IO`) that:
  1. Opens `HttpURLConnection` to `https://jsonplaceholder.typicode.com/comments?postId=$postId`
  2. Reads the response body, parses with `org.json.JSONArray` (built into the Android SDK — no new Gradle dependency)
  3. Converts to a `List<Map<String, Any>>` and calls `result.success(list)` on the main thread
  4. On `IOException`/timeout → `result.error("NETWORK_ERROR", ...)`; on non-2xx HTTP code → `result.error("SERVER_ERROR", ...)`; on `JSONException` → `result.error("PARSE_ERROR", ...)`

### 4.2 iOS — `AppDelegate.swift`

- Register the same-named `FlutterMethodChannel` in `application(_:didFinishLaunchingWithOptions:)`.
- On method `getComments`, read `postId` from `call.arguments as? [String: Any]`, use `URLSession.shared.dataTask` to:
  1. Fetch `https://jsonplaceholder.typicode.com/comments?postId=\(postId)`
  2. Parse with `JSONSerialization.jsonObject(with:)` into `[[String: Any]]`
  3. Call `result(array)` on the main thread
  4. On transport error → `result(FlutterError(code: "NETWORK_ERROR", ...))`; on non-2xx → `"SERVER_ERROR"`; on JSON error → `"PARSE_ERROR"`

Both platforms use only standard SDK networking/JSON APIs — no CocoaPods/Gradle third-party additions.

---

## 5. File Map

```
lib/features/posts/
├── posts.dart                                        # + new exports
├── data/
│   ├── datasources/
│   │   ├── models/
│   │   │   └── comment_dto.dart                       # NEW
│   │   └── comments_native_datasource.dart             # NEW
│   └── repositories/
│       └── comments_repository_impl.dart               # NEW
├── domain/
│   ├── entities/
│   │   └── comment.dart                                # NEW
│   ├── repositories/
│   │   └── comments_repository.dart                    # NEW
│   └── usecases/
│       └── get_comments.dart                           # NEW
└── presentation/
    ├── controllers/
    │   ├── post_list_state.dart                        # + postById(id)
    │   ├── comments_cubit.dart                         # NEW
    │   └── comments_state.dart                          # NEW
    └── widgets/
        ├── post_list_item.dart                          # + onTap callback
        ├── post_list_view.dart                          # wire onTap → navigation
        ├── post_detail_page.dart                        # NEW
        ├── post_detail_view.dart                        # NEW
        └── comments_section.dart                        # NEW

android/app/src/main/kotlin/.../MainActivity.kt          # + method channel handler
ios/Runner/AppDelegate.swift                             # + method channel handler
```

---

## 6. Testing Strategy

| Layer | File | Key scenarios |
|-------|------|----------------|
| State | `post_list_state_test.dart` | `postById` finds existing post; returns `null` for unknown id |
| Datasource | `comments_native_datasource_test.dart` | Mocked `MethodChannel` returns list → parsed `CommentDto`s; `PlatformException(NETWORK_ERROR/SERVER_ERROR/PARSE_ERROR)` → correct exception; malformed map → `ParseException` |
| Repository | `comments_repository_impl_test.dart` | DTO→entity mapping; exception propagation |
| Usecase | `get_comments_test.dart` | Delegates to repository; propagates failure |
| Cubit | `comments_cubit_test.dart` | `loadComments`: initial → loading → success; initial → loading → failure (each exception type) |
| Widgets | `comments_section_test.dart` | Loading spinner; renders comment list (name/email/body); empty state; error + retry tap re-invokes `loadComments` |
| Widgets | `post_detail_view_test.dart` | Renders title/body/author; like button reflects/toggles `isLiked`; embeds `CommentsSection` |
| Widgets | `post_list_view_test.dart` (extend) | Tapping a `PostListItem` navigates to `PostDetailPage` with the correct `postId` |
| Integration | `post_detail_navigation_test.dart` | List → tap → detail shows post + comments load → toggle like → pop → list reflects like |

All mocks via `mocktail`. `MethodChannel` mocked via Flutter's test binding — no real native code executes in `flutter test` (native code is verified via platform-specific manual smoke tests / instrumented runs).

---

## 7. Risks & Mitigations

| Risk | Mitigation |
|------|------------|
| Native code differences between Android/iOS error semantics | Unified error-code contract (`NETWORK_ERROR`/`SERVER_ERROR`/`PARSE_ERROR`) enforced on both platforms, tested only on the Dart side (mocked channel); manual smoke test on each platform before marking done |
| `MethodChannel` standard codec can't transmit custom Dart types | Native side returns only `List`/`Map`/`String`/`int` — the standard codec's supported types — never a custom object |
| Comments Cubit created per navigation could leak/duplicate calls on rebuild | `BlocProvider(create: ...)` (not `.value`) scopes `CommentsCubit` to the page's lifetime; disposed automatically on pop |
| Confusing two Cubits on one screen | Clear separation: `PostListCubit` via `.value` (shared), `CommentsCubit` via `create` (page-scoped) — documented here and in code comments at the provider call sites |
