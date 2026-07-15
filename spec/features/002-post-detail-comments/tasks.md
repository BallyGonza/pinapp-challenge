# Feature 002 — Post Detail & Native Comments — Tasks

> Checklist ordered by layer: **Data → Domain → Presentation → Native → Tests**.
> Post detail/like reuses Feature 001 contracts (no changes there). Comments are entirely new across all layers.

---

## Prerequisites (Feature 001 — post-list)

- [x] `Post` entity, `PostRepository`, `PostRepositoryImpl`
- [x] `PostListCubit` + `PostListState` with `toggleLike`
- [x] `PostListItem`, `PostListView`, `PostListPage`

---

## Domain Layer (Comments)

- [x] Create `Comment` entity in `domain/entities/comment.dart`
  - [x] Extend `Equatable`; fields: `id`, `postId`, `name`, `email`, `body`
  - [x] No `fromJson`, no Flutter/platform imports
- [x] Create abstract `CommentsRepository` in `domain/repositories/comments_repository.dart`
  - [x] `Future<List<Comment>> getComments(int postId)`
- [x] Create `GetComments` usecase in `domain/usecases/get_comments.dart`
  - [x] Single `call(int postId)` delegating to the repository

## Domain Layer (Post Detail — reused)

- [x] Add `Post? postById(int id)` to `PostListState`

---

## Data Layer (Comments)

- [x] Create `CommentDto` in `data/datasources/models/comment_dto.dart`
  - [x] Extend `Equatable`
  - [x] Hand-written `fromJson(Map<Object?, Object?>)` (method channel codec types, not `Map<String, dynamic>`)
- [x] Create `CommentsNativeDatasource` abstract contract
- [x] Implement `CommentsNativeDatasourceImpl`
  - [x] Constructor-injected `MethodChannel` (default channel name `com.example.pinapp_challenge/comments` — aligned with the actual `applicationId`/`namespace` instead of the placeholder `com.pinapp.*` used in the spec draft)
  - [x] `fetchComments(postId)` → `invokeMethod('getComments', {'postId': postId})`
  - [x] Map `PlatformException` codes (`NETWORK_ERROR`/`SERVER_ERROR`/`PARSE_ERROR`) to typed exceptions
  - [x] Handle malformed/unexpected payload shape → `ParseException`
- [x] Implement `CommentsRepositoryImpl` in `data/repositories/comments_repository_impl.dart`
  - [x] Inject `CommentsNativeDatasource`
  - [x] Map DTOs → `Comment` entities
  - [x] Propagate exceptions from datasource unchanged

### Data Tests (Comments)

- [x] `test/.../comments_native_datasource_test.dart`
  - [x] Success: mocked channel returns list → parsed `Comment` DTOs
  - [x] `PlatformException(code: 'NETWORK_ERROR')` → `NetworkException`
  - [x] `PlatformException(code: 'SERVER_ERROR')` → `ServerException`
  - [x] `PlatformException(code: 'PARSE_ERROR')` → `ParseException`
  - [x] Unrecognized error code → falls back to `NetworkException`
  - [x] Malformed map in result list → `ParseException`
- [x] `test/.../comments_repository_impl_test.dart`
  - [x] Maps DTOs to entities correctly
  - [x] Propagates datasource exceptions unchanged

---

## Presentation Layer (Comments)

- [x] Create `CommentsState` in `presentation/controllers/comments_state.dart`
  - [x] `CommentsStatus` enum: `initial`, `loading`, `success`, `failure`
  - [x] Fields: `comments`, `errorMessage`; computed `isEmpty`
  - [x] `copyWith` + `Equatable`
- [x] Create `CommentsCubit` in `presentation/controllers/comments_cubit.dart`
  - [x] Inject `GetComments`
  - [x] `loadComments(postId)` — emit loading → success/failure
- [x] Create `CommentsSection` widget (`presentation/widgets/comments_section.dart`)
  - [x] `BlocBuilder<CommentsCubit, CommentsState>`
  - [x] Loading spinner, comment list (name/email/body), empty state, error + retry button

### Presentation Tests (Comments)

- [x] `test/.../comments_cubit_test.dart`
  - [x] `loadComments`: initial → loading → success
  - [x] `loadComments`: initial → loading → failure (one case per exception type)
- [x] `test/.../comments_section_test.dart`
  - [x] Renders loading indicator
  - [x] Renders list of comments with name/email/body
  - [x] Renders empty state when list is empty
  - [x] Renders error message + retry button; tapping retry calls `loadComments` again

---

## Presentation Layer (Post Detail — reused/new widgets)

- [x] Add `onTap` callback to `PostListItem`
- [x] Update `PostListView` to navigate on tap (push `PostDetailPage` inside `BlocProvider.value` for `PostListCubit`)
- [x] Create `PostDetailPage` (`presentation/widgets/post_detail_page.dart`)
  - [x] Accepts `required int postId`
  - [x] Creates its own `BlocProvider<CommentsCubit>` (DI: datasource → repository → usecase → cubit), calls `loadComments(postId)`
  - [x] Does **not** create a new `PostListCubit` — reuses the one provided by the navigating route
- [x] Create `PostDetailView` (`presentation/widgets/post_detail_view.dart`)
  - [x] `BlocBuilder<PostListCubit, PostListState>` looks up `state.postById(postId)`
  - [x] Renders full title, full body, `userId` byline, like button
  - [x] Embeds `CommentsSection` below the post content
  - [x] "Post not found" fallback when `postById` returns `null`
- [x] Update `lib/features/posts/posts.dart` — export all new types/widgets

### Presentation Tests (Post Detail)

- [x] `test/.../post_list_state_test.dart`
  - [x] `postById` returns the matching post / `null` for unknown id
- [x] `test/.../post_detail_view_test.dart`
  - [x] Renders full title/body/byline
  - [x] Like button reflects/toggles `isLiked` via `cubit.toggleLike`
  - [x] Renders `CommentsSection`
  - [x] "Post not found" fallback
- [x] Extend the `PostListView`/`PostListPage` widget test suite
  - [x] Covered end-to-end by the new `post_detail_navigation_test.dart` (tap → detail with correct post) instead of duplicating in `post_list_page_test.dart`
- [x] `test/.../post_detail_navigation_test.dart` (integration)
  - [x] List → tap → detail shows post + comments load → toggle like → pop → list reflects updated like state

---

## Native Implementation

### Android

- [x] Register `MethodChannel('com.example.pinapp_challenge/comments')` in `MainActivity.kt`
- [x] Handle `getComments` method: read `postId`, fetch via `HttpURLConnection` on a background `Thread` (used instead of `Dispatchers.IO` to avoid adding a `kotlinx-coroutines` Gradle dependency not already present in the project — still fully off the main thread, result posted back via `Handler(Looper.getMainLooper())`)
- [x] Parse JSON response with `org.json` (no new Gradle dependency)
- [x] Map errors to `NETWORK_ERROR` / `SERVER_ERROR` / `PARSE_ERROR` via `result.error(...)`
- [x] Verified via `flutter build apk --debug` (Gradle/Kotlin compiles cleanly, APK produced)
- [ ] Manual smoke test on an Android emulator/device — **pending**, run `flutter run` and exercise the detail/comments flow

### iOS

- [x] Register `FlutterMethodChannel` with the same name in `AppDelegate.swift`
- [x] Handle `getComments` method: read `postId`, fetch via `URLSession`
- [x] Parse JSON response with `JSONSerialization` (no new CocoaPods dependency)
- [x] Map errors to `NETWORK_ERROR` / `SERVER_ERROR` / `PARSE_ERROR` via `FlutterError`
- [ ] Manual smoke test on an iOS simulator/device — **pending**, this environment has no macOS/Xcode toolchain to build or run it; verify on a Mac before shipping

---

## Integration & Quality Gate

- [x] `flutter analyze` — zero warnings
- [x] `flutter test` — all tests pass (61 tests total; existing 001 tests still pass unmodified)
- [ ] Manual smoke test: `flutter run` on Android — tap a post, verify comments load, toggle like, go back — **pending**
- [ ] Manual smoke test: `flutter run` on iOS — same flow — **pending** (no macOS available in this environment)
- [x] Update `spec/constitution/roadmap.md` — move 002 to **Hecho ✅**

---

## Definition of Done

- [x] All tasks above checked, except the two manual on-device smoke tests explicitly called out as pending above
- [x] No `Dio`/`http` package involved anywhere in the comments path — verified by code review of imports
- [x] No new domain entity/repository introduced for post detail beyond `postById` (confirmed reuse of Feature 001 contracts)
- [x] No business logic in widgets — all lookups/derivations live in Cubits/state
- [x] Like state is provably shared (single `PostListCubit` instance) between list and detail — covered by `post_detail_navigation_test.dart`
- [x] `CommentsCubit` is page-scoped (created fresh per `PostDetailPage`, not shared/global)
- [x] Native Kotlin code compiles without warnings (verified via `flutter build apk --debug`); Swift code follows the shared error-code contract but could not be compiled in this Windows environment — verify on macOS/Xcode before release
- [x] Barrel file exports only public APIs
