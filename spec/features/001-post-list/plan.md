# Feature 001 — Post List — Implementation Plan

## Architecture Overview

```
PostListPage (BlocProvider)
  └── PostListView (dumb widget)
        └── PostListCubit
              ├── GetPosts (usecase)
              ├── SearchPosts (usecase)
              └── TogglePostLike (usecase)
                    └── PostRepository (abstract, domain)
                          └── PostRepositoryImpl (data)
                                └── PostsRemoteDatasource
                                      └── Dio (injected from core)
```

**Dependency rule:** Presentation → Domain ← Data. No layer skipping.

---

## 1. Domain Layer

### 1.1 Entity — `Post`

Pure Dart, no Flutter/package imports, extends `Equatable`.

| Field | Type | Source | Notes |
|-------|------|--------|-------|
| `id` | `int` | API | Primary key |
| `userId` | `int` | API | Author reference |
| `title` | `String` | API | Used in search |
| `body` | `String` | API | Used in search |
| `isLiked` | `bool` | App | Defaults to `false`; toggled in memory |

```dart
final class Post extends Equatable {
  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.isLiked = false,
  });

  Post copyWith({ ... });

  @override
  List<Object?> get props => [id, userId, title, body, isLiked];
}
```

### 1.2 Repository Contract — `PostRepository`

Abstract class in `domain/repositories/post_repository.dart`.

```dart
abstract class PostRepository {
  /// Fetches all posts from the remote API.
  Future<List<Post>> getPosts();

  /// Returns posts whose [title] or [body] contain [query] (case-insensitive).
  /// If [query] is empty, returns [posts] unchanged.
  List<Post> filterPosts({required List<Post> posts, required String query});

  /// Toggles [isLiked] for the post matching [postId] in [posts].
  List<Post> toggleLike({required List<Post> posts, required int postId});
}
```

> **Note:** `filterPosts` and `toggleLike` are synchronous in-memory operations. They live on the repository (or dedicated usecases) to keep the Cubit thin and testable. The repository may delegate to pure functions internally.

### 1.3 Usecases

| Class | File | Responsibility |
|-------|------|----------------|
| `GetPosts` | `get_posts.dart` | `call()` → `repository.getPosts()` |
| `SearchPosts` | `search_posts.dart` | `call(posts, query)` → `repository.filterPosts(...)` |
| `TogglePostLike` | `toggle_post_like.dart` | `call(posts, postId)` → `repository.toggleLike(...)` |

Each usecase: single `call()` method, constructor-injected `PostRepository`.

---

## 2. Data Layer

### 2.1 DTO — `PostDto`

Lives in `data/datasources/models/post_dto.dart` (or co-located with datasource). Extends `Equatable`. Hand-written `fromJson` — **no code generation**.

| Field | JSON key | Type |
|-------|----------|------|
| `userId` | `userId` | `int` |
| `id` | `id` | `int` |
| `title` | `title` | `String` |
| `body` | `body` | `String` |

```dart
factory PostDto.fromJson(Map<String, dynamic> json) {
  return PostDto(
    userId: json['userId'] as int,
    id: json['id'] as int,
    title: json['title'] as String,
    body: json['body'] as String,
  );
}
```

### 2.2 Datasource — `PostsRemoteDatasource`

```dart
abstract class PostsRemoteDatasource {
  Future<List<PostDto>> fetchPosts();
}

class PostsRemoteDatasourceImpl implements PostsRemoteDatasource {
  PostsRemoteDatasourceImpl({required Dio dio}) : _dio = dio;
  final Dio _dio;

  @override
  Future<List<PostDto>> fetchPosts() async {
    final response = await _dio.get<List<dynamic>>('/posts');
    // map + throw typed exceptions on failure
  }
}
```

**Exception mapping:**

| Dio error | Domain exception |
|-----------|------------------|
| Connection timeout | `NetworkException` |
| 4xx / 5xx | `ServerException` |
| Parse failure | `ParseException` |

Define lightweight exception classes in `domain/` or `core/` (e.g. `core/network/network_exceptions.dart`).

### 2.3 Repository Implementation — `PostRepositoryImpl`

```dart
class PostRepositoryImpl implements PostRepository {
  PostRepositoryImpl({required PostsRemoteDatasource remoteDatasource})
      : _remoteDatasource = remoteDatasource;

  @override
  Future<List<Post>> getPosts() async {
    final dtos = await _remoteDatasource.fetchPosts();
    return dtos.map(_toEntity).toList();
  }

  Post _toEntity(PostDto dto) => Post(
    id: dto.id,
    userId: dto.userId,
    title: dto.title,
    body: dto.body,
  );
  // filterPosts + toggleLike — pure in-memory transforms
}
```

---

## 3. Presentation Layer

### 3.1 Cubit State — `PostListState`

Extends `Equatable`. Use a single state class with status enum (no code generation).

```dart
enum PostListStatus { initial, loading, success, failure }

final class PostListState extends Equatable {
  const PostListState({
    this.status = PostListStatus.initial,
    this.posts = const [],
    this.filteredPosts = const [],
    this.searchQuery = '',
    this.errorMessage,
  });

  final PostListStatus status;
  final List<Post> posts;           // master list (includes like state)
  final List<Post> filteredPosts;   // view model after search
  final String searchQuery;
  final String? errorMessage;

  bool get isEmptySearchResult =>
      status == PostListStatus.success &&
      searchQuery.isNotEmpty &&
      filteredPosts.isEmpty;

  PostListState copyWith({ ... });

  @override
  List<Object?> get props => [status, posts, filteredPosts, searchQuery, errorMessage];
}
```

### 3.2 Cubit — `PostListCubit`

```dart
class PostListCubit extends Cubit<PostListState> {
  PostListCubit({
    required GetPosts getPosts,
    required SearchPosts searchPosts,
    required TogglePostLike togglePostLike,
  }) : ...;

  Future<void> loadPosts();
  void search(String query);
  void toggleLike(int postId);
}
```

**State transitions:**

| Action | From | To |
|--------|------|-----|
| `loadPosts()` | `initial` | `loading` → `success` / `failure` |
| `search(query)` | `success` | `success` (updated `filteredPosts`) |
| `toggleLike(id)` | `success` | `success` (updated `posts` + re-filtered `filteredPosts`) |

### 3.3 Widgets (deferred — spec only)

| Widget | Role |
|--------|------|
| `PostListPage` | Provides `BlocProvider<PostListCubit>`, triggers `loadPosts()` |
| `PostListView` | Renders search bar + list; dispatches to Cubit |
| `PostListItem` | Dumb card: title, body preview, like button |

**Page vs View pattern:** `BlocProvider` lives in `PostListPage`, never in `PostListView`.

---

## 4. Dependency Injection (App Startup)

At `main()` or `PinAppChallengeApp`:

```dart
final dio = DioClient.create();
final postsRemoteDatasource = PostsRemoteDatasourceImpl(dio: dio);
final postRepository = PostRepositoryImpl(remoteDatasource: postsRemoteDatasource);

// Provided via RepositoryProvider / constructor in PostListPage
```

No service-locator package — constructor injection only.

---

## 5. File Map

```
lib/features/posts/
├── posts.dart
├── data/
│   ├── datasources/
│   │   ├── models/post_dto.dart
│   │   └── posts_remote_datasource.dart
│   └── repositories/
│       └── post_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── post.dart
│   ├── repositories/
│   │   └── post_repository.dart
│   └── usecases/
│       ├── get_posts.dart
│       ├── search_posts.dart
│       └── toggle_post_like.dart
└── presentation/
    ├── controllers/
    │   ├── post_list_cubit.dart
    │   └── post_list_state.dart
    └── widgets/
        ├── post_list_page.dart
        ├── post_list_view.dart
        └── post_list_item.dart
```

---

## 6. Testing Strategy

| Layer | File | Key scenarios |
|-------|------|---------------|
| Datasource | `posts_remote_datasource_test.dart` | 200 OK, timeout, 500, malformed JSON |
| Repository | `post_repository_impl_test.dart` | DTO→entity mapping, exception propagation, filter, toggle |
| Usecases | `get_posts_test.dart`, etc. | Happy path + edge cases |
| Cubit | `post_list_cubit_test.dart` | All state transitions (see §3.2) |
| Widgets | `post_list_page_test.dart` | Loading, success, error, empty search, like tap |

All mocks via `mocktail`. No real network calls in tests.

---

## 7. Risks & Mitigations

| Risk | Mitigation |
|------|------------|
| Like state lost on re-fetch | Only fetch once on load; mutations are in-memory on `posts` |
| Search performance on large lists | JSONPlaceholder returns 100 posts — synchronous filter is fine |
| Layer boundary violations | Barrel imports only; code review against `AGENTS.md` checklist |
