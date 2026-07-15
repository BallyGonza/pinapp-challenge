# Feature 001 — Post List

## Overview

As a user, I want to browse a list of posts fetched from the backend, search/filter them dynamically, and mark posts as "liked" so that I can quickly find and interact with content in memory without a full reload.

## User Story

**Given** the app is launched  
**When** the post list screen loads  
**Then** I see posts retrieved from `GET /posts` (JSONPlaceholder)  
**And** each post displays at minimum: title and a like indicator  
**And** I can type in a search field to filter posts by title or body in real time  
**And** I can toggle a like on any post, and the UI updates immediately  
**And** liked state persists in memory for the current session (no remote persistence)

## Scope

### In scope

- Fetch all posts from `/posts` on initial load
- Display posts in a scrollable list
- Search/filter bar at the top of the screen
- In-memory reactive like toggle per post (`isLiked`)
- Loading, success, empty-search, and error states
- Full test coverage across Data → Domain → Presentation layers

### Out of scope

- Post detail navigation (Feature 002)
- Comments (Feature 003 — native Method Channels)
- Persistent like storage (SQLite, Hive, SharedPreferences)
- Authentication or pagination

## Acceptance Criteria

| # | Criterion | Verification |
|---|-----------|--------------|
| AC-1 | Posts load from `/posts` on screen open | Unit test (datasource + repository) + widget test (loading → success) |
| AC-2 | Loading indicator shown while fetching | `blocTest` on `PostListCubit` |
| AC-3 | Error message shown when fetch fails | `blocTest` + widget test |
| AC-4 | Search field filters posts by title **or** body (case-insensitive) | Usecase test + `blocTest` |
| AC-5 | Empty search shows all posts; no-match search shows empty state | Usecase test + widget test |
| AC-6 | Tapping like toggles `isLiked` and updates list item immediately | `blocTest` + widget test |
| AC-7 | Like state survives search filter changes within the session | `blocTest` |
| AC-8 | No business logic in widgets — filtering and like toggling live in Cubit/usecases | Code review / architecture check |
| AC-9 | Zero linter warnings | `flutter analyze` passes |

## API Contract

- **Endpoint:** `GET https://jsonplaceholder.typicode.com/posts`
- **Response:** JSON array of post objects

```json
{
  "userId": 1,
  "id": 1,
  "title": "sunt aut facere repellat provident occaecati excepturi optio reprehenderit",
  "body": "quia et suscipit..."
}
```

- **`isLiked`** is **not** returned by the API — it is initialized to `false` in the domain layer and managed in memory.

## Non-Functional Requirements

- Follow Feature-First + Clean Architecture (`AGENTS.md`)
- Cubit for state management (no code generation)
- All models extend `Equatable`
- Single injected `Dio` instance from `core/network/`
- English code, comments, and tests

## Dependencies

- **Core setup (000):** `DioClient`, `AppTheme`, folder structure
- **Blocks:** Feature 002 (post-detail) will consume the same `Post` entity and like state

## Open Questions

- [ ] Should search debounce be added, or filter synchronously on each keystroke? *(Default: synchronous — sufficient for in-memory list of ~100 posts)*
- [ ] Display body preview truncated, or title only in list item? *(To decide during UI implementation)*
