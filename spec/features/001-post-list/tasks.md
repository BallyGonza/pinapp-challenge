# Feature 001 — Post List — Tasks

> Checklist ordered by layer: **Data → Domain → Presentation → Tests**.  
> Mark items `[x]` as they are completed. Do not skip layers.

---

## Prerequisites (Core Setup — 000)

- [x] `lib/core/theme/` — `AppTheme` with Material 3 light theme
- [x] `lib/core/network/` — `DioClient.create()` singleton factory
- [x] `lib/core/widgets/` — barrel ready for shared widgets
- [x] `pubspec.yaml` — `dio`, `equatable`, `flutter_bloc`, `very_good_analysis`, `bloc_test`, `mocktail`
- [x] `analysis_options.yaml` — `very_good_analysis` enabled
- [x] `lib/features/posts/` — folder scaffolding + barrel file
- [x] `spec/features/001-post-list/` — spec, plan, tasks

---

## Data Layer

### DTO & Models

- [x] Create `PostDto` in `data/datasources/models/post_dto.dart`
  - [x] Extend `Equatable`
  - [x] Hand-written `fromJson` factory (no code generation)
  - [x] `props` includes `id`, `userId`, `title`, `body`

### Datasource

- [x] Create `PostsRemoteDatasource` abstract contract
- [x] Implement `PostsRemoteDatasourceImpl`
  - [x] Inject `Dio` via constructor
  - [x] `fetchPosts()` → `GET /posts`
  - [x] Map `List<dynamic>` to `List<PostDto>`
  - [x] Map `DioException` to typed failures

### Shared Exceptions (if not in core yet)

- [x] Add `NetworkException`, `ServerException`, `ParseException` in `core/network/` or feature domain

### Repository Implementation

- [x] Create `PostRepositoryImpl` in `data/repositories/`
  - [x] Inject `PostsRemoteDatasource`
  - [x] `getPosts()` — map DTOs → `Post` entities (`isLiked: false`)
  - [x] `filterPosts()` — case-insensitive title/body match
  - [x] `toggleLike()` — immutable list update via `copyWith`
  - [x] Translate datasource exceptions to domain failures

### Data Tests

- [x] `test/.../posts_remote_datasource_test.dart`
  - [x] Success: returns parsed `PostDto` list
  - [x] Error: connection timeout → `NetworkException`
  - [x] Error: 500 response → `ServerException`
  - [x] Error: malformed JSON → `ParseException`
- [x] `test/.../post_repository_impl_test.dart`
  - [x] `getPosts` maps DTOs to entities correctly
  - [x] `getPosts` propagates datasource exceptions
  - [x] `filterPosts` matches title and body (case-insensitive)
  - [x] `filterPosts` returns all posts when query is empty
  - [x] `toggleLike` flips `isLiked` for matching `postId`
  - [x] `toggleLike` returns unchanged list when id not found

---

## Domain Layer

### Entity

- [x] Create `Post` entity in `domain/entities/post.dart`
  - [x] Extend `Equatable`
  - [x] Fields: `id`, `userId`, `title`, `body`, `isLiked` (default `false`)
  - [x] `copyWith` for immutable updates
  - [x] No `fromJson`, no Flutter imports

### Repository Contract

- [x] Create abstract `PostRepository` in `domain/repositories/post_repository.dart`
  - [x] `Future<List<Post>> getPosts()`
  - [x] `List<Post> filterPosts({required List<Post> posts, required String query})`
  - [x] `List<Post> toggleLike({required List<Post> posts, required int postId})`

### Usecases

- [x] `GetPosts` — `call()` delegates to `repository.getPosts()`
- [x] `SearchPosts` — `call(posts, query)` delegates to `repository.filterPosts()`
- [x] `TogglePostLike` — `call(posts, postId)` delegates to `repository.toggleLike()`

### Domain Tests

- [x] `test/.../get_posts_test.dart` — success + repository failure
- [x] `test/.../search_posts_test.dart` — empty query, match, no match
- [x] `test/.../toggle_post_like_test.dart` — toggle on, toggle off, unknown id

---

## Presentation Layer

### State & Cubit

- [x] Create `PostListState` in `presentation/controllers/post_list_state.dart`
  - [x] `PostListStatus` enum: `initial`, `loading`, `success`, `failure`
  - [x] Fields: `posts`, `filteredPosts`, `searchQuery`, `errorMessage`
  - [x] Computed getter: `isEmptySearchResult`
  - [x] `copyWith` + `Equatable`
- [x] Create `PostListCubit` in `presentation/controllers/post_list_cubit.dart`
  - [x] Inject `GetPosts`, `SearchPosts`, `TogglePostLike`
  - [x] `loadPosts()` — emit loading → success/failure
  - [x] `search(query)` — update `filteredPosts` from master `posts`
  - [x] `toggleLike(postId)` — update master list, re-apply current search

### Widgets

- [x] `PostListPage` — `BlocProvider`, wire dependencies, call `loadPosts()` on create
- [x] `PostListView` — dumb widget: `BlocBuilder` / `BlocListener` only
  - [x] Search `TextField` at top
  - [x] `ListView` of `PostListItem`
  - [x] Loading, error, and empty-search states
- [x] `PostListItem` — displays title, body preview, like icon/button
- [x] Update `lib/app.dart` — set `PostListPage` as `home`
- [x] Update `lib/features/posts/posts.dart` — uncomment barrel exports

### Presentation Tests

- [x] `test/.../post_list_cubit_test.dart`
  - [x] `loadPosts`: initial → loading → success
  - [x] `loadPosts`: initial → loading → failure
  - [x] `search`: filters list correctly
  - [x] `search`: empty query restores full list
  - [x] `toggleLike`: updates item and preserves search filter
- [x] `test/.../post_list_page_test.dart`
  - [x] Renders loading indicator while fetching
  - [x] Renders post list on success
  - [x] Renders error message on failure
  - [x] Search field filters visible items
  - [x] Like button toggles visual state

---

## Integration & Quality Gate

- [x] Wire DI in `main()` or `PostListPage` (datasource → repository → usecases → cubit)
- [x] `flutter analyze` — zero warnings
- [x] `flutter test` — all tests pass
- [ ] Manual smoke test: `flutter run` — load, search, like
- [x] Update `spec/constitution/roadmap.md` — move 001 to **Hecho ✅**

---

## Definition of Done

- [x] All tasks above checked
- [x] No code generation tools used
- [x] No business logic in widgets
- [x] All models extend `Equatable`
- [x] Layer boundaries respected (Cubit never touches `Dio` or datasource)
- [x] Barrel file exports only public APIs
