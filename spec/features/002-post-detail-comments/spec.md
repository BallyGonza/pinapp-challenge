# Feature 002 — Post Detail & Native Comments

> Merged from the original **002 · post-detail** and **003 · native-comments** roadmap items. Comments only ever appear inside the detail screen, so they are specified, planned, and built together — this avoids a throwaway UI placeholder and lets the native Method Channel bridge be designed directly against the real screen from day one.

## Overview

As a user, I want to tap a post from the list to see its full content, toggle its "like" state, and read its comments — fetched natively via platform-specific HTTP calls (Kotlin/Android, Swift/iOS) — so that I get a complete, interactive view of a single post without any comment-fetching logic living in Dart.

## User Story

**Given** I am viewing the post list
**When** I tap on a post card
**Then** I navigate to a detail screen showing the post's full title, body, and author (`userId`)
**And** I see a like button reflecting the current `isLiked` state
**And** tapping the like button toggles the state immediately on the detail screen
**And** when I navigate back to the list, the like state I toggled is reflected there too
**And** I see a "Comments" section that loads comments for this post through a native Method Channel (no `Dio`, no Dart HTTP client involved)
**And** I see a loading indicator while comments are being fetched, the comments list once loaded, or an error with retry if the native call fails

## Scope

### In scope

**Post detail**
- `PostDetailPage` reachable by tapping a `PostListItem`
- Full title + full body display (no truncation)
- Like toggle button, wired to the same like logic as the list (`PostListCubit`, reused — no new state source)
- Two-way reactivity: like changes on either screen (list or detail) are visible on the other without a manual refresh

**Native comments**
- `Comment` domain entity: `id`, `postId`, `name`, `email`, `body`
- `CommentsRepository` contract + `GetComments` usecase
- A `MethodChannel`-backed datasource (`CommentsNativeDatasourceImpl`) that invokes native code
- **Android (Kotlin):** `MainActivity.kt` handles the channel call, performs the HTTP GET to `https://jsonplaceholder.typicode.com/comments?postId={postId}` using platform APIs (no third-party native libraries), and returns parsed data (or a structured error) across the channel
- **iOS (Swift):** `AppDelegate.swift` does the equivalent using `URLSession`
- `CommentsCubit` + `CommentsState` managing loading/success/failure/empty states, scoped per `postId`
- A `CommentsSection` widget replacing what would otherwise be a static placeholder — renders the real list, loading spinner, or error+retry
- Typed error mapping from `PlatformException` to the existing `NetworkException` / `ServerException` / `ParseException` (reused from `core/network/`, since they are generic transport failures, not `Dio`-specific)
- Full test coverage across Data → Domain → Presentation layers, including mocked `MethodChannel` calls

### Out of scope

- Comment posting/editing/deleting
- Comment pagination or caching
- Offline persistence of comments
- Deep-linking / restoring detail screen from a killed app state
- Hero/shared-element transitions (Feature 003 — ui-polish-animations)

## Acceptance Criteria

| # | Criterion | Verification |
|---|-----------|--------------|
| AC-1 | Tapping a `PostListItem` opens `PostDetailPage` for that post | Widget test (navigation) |
| AC-2 | Detail screen shows full, untruncated title and body | Widget test |
| AC-3 | Like button on detail screen reflects `isLiked` from shared state | Widget test |
| AC-4 | Toggling like on detail screen updates the same underlying state used by the list | Widget test (reuses 001's tested `toggleLike`) |
| AC-5 | Navigating back to the list shows the updated like state without re-fetching | Widget/integration test |
| AC-6 | On opening the detail screen, comments are requested via a native `MethodChannel` call — never via `Dio` or `http` | Datasource test (verifies channel invocation, no network package used) |
| AC-7 | Comments loading state shows a spinner in the comments section only (post content is already visible) | `blocTest` + widget test |
| AC-8 | Successful fetch renders each comment's `name`, `email`, and `body` | Widget test |
| AC-9 | A failed native call (`PlatformException`) renders an error message with a retry action | `blocTest` + widget test |
| AC-10 | Empty comments list renders a "No comments yet" state, not an error | Widget test |
| AC-11 | No business logic in widgets — post lookup, like toggling, and comment state management live in Cubits/usecases | Code review / architecture check |
| AC-12 | Zero linter warnings (Dart); native code compiles without warnings on both platforms | `flutter analyze` + platform build |

## Native Method Channel Contract

- **Channel name:** `com.pinapp.pinapp_challenge/comments`
- **Method:** `getComments`
- **Arguments:** `{ "postId": <int> }`
- **Success result:** `List<Map>` — each map matches the JSON shape of a JSONPlaceholder comment:

```json
{
  "postId": 1,
  "id": 1,
  "name": "id labore ex et quam laborum",
  "email": "Eliseo@gardner.biz",
  "body": "laudantium enim quasi est quidem magnam voluptate ipsam eos ..."
}
```

- **Failure result:** native throws a structured error with one of these codes, mapped 1:1 to Dart exceptions:

| Native error code | Dart exception |
|--------------------|-----------------|
| `NETWORK_ERROR` (timeout, no connectivity) | `NetworkException` |
| `SERVER_ERROR` (non-2xx HTTP response) | `ServerException` |
| `PARSE_ERROR` (malformed JSON) | `ParseException` |
| any other/unrecognized code | `NetworkException` (safe fallback) |

- The native side is solely responsible for the HTTP call and JSON parsing; Dart only receives already-structured data or a typed error. This satisfies the mission constraint that comment fetching must **not** happen in Dart.

## Non-Functional Requirements

- Follow Feature-First + Clean Architecture (`AGENTS.md`) — both post detail and comments extend the existing `posts` feature (`lib/features/posts/`); no new top-level feature folder, since comments are always scoped 1:1 to a post and have no reuse elsewhere.
- `PostListCubit` is reused as-is for like state — this is what guarantees list/detail reactivity with zero extra plumbing.
- `CommentsCubit` is a new, separate Cubit (one per detail screen instance) — comments are an independent async resource from the post list/like state and should not share a state class with it.
- Only `data/datasources/` may reference the native bridge (`MethodChannel`); `domain/` and `presentation/` never import `dart:ui`/`services` platform channel types directly — they depend on the abstract `CommentsRepository`.
- No third-party native dependencies (Kotlin/Swift) — use platform-standard HTTP APIs only, consistent with "Cero Dependencia de Magic Generators" / avoiding excessive dependencies.
- All new state derivations stay in Cubits/state classes, never in a widget's `build()`.
- English code, comments, and tests — including Kotlin and Swift.

## Dependencies

- **Feature 001 (post-list):** `Post` entity, `PostRepository`, `PostListCubit`, `PostListState`, `TogglePostLike` usecase — reused as-is for the detail/like portion.
- **Blocks:** Feature 003 (ui-polish-animations) will add Hero transitions between the list and this detail screen — no structural changes to this feature are expected to support that.

## Open Questions

- [ ] Should the like button on the detail screen use a `FloatingActionButton` or an `AppBar` action instead of an inline button? *(Default: inline button below body, consistent with list item style — revisit during Feature 003 UI polish)*
- [ ] Should comments auto-retry once on transient network errors before showing the error state? *(Default: no auto-retry; manual retry button only, to keep the Cubit simple and testable)*
