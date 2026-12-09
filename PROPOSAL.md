
# Hidden Earth — Final Project Proposal

**Status:** Draft; instructor approval pending.  
**Users:** Curious students and casual explorers.

**Purpose:** Help users discover unusual places worldwide and build a personal list of places they wish to visit or have visited.

## Features and ownership

| Feature | Scope | Owner |
|---|---|---|
| `features/explore/` | Public catalogue, API search, details, offline cache | Partner A |
| `features/collection/` | Saved places, ratings, plans; complete server CRUD | Partner B |
| `features/account/` | Login, stored token, profile/photo, settings, sign out | Partner B |

Each feature has its own model, repository, ChangeNotifier, screens and tests. Names/reviewers are assigned in `TEAM.md` before approval.

## Seven screens

1. **Login:** validation, in-flight loading, error, stored sign-in.
2. **Explore:** server search with debounce, pull-to-refresh, four states, cached-data banner, responsive grid.
3. **Place Details:** image, nested location/description, external link, save action.
4. **My Places:** four states, Retry, saved items, confirm-before-delete, responsive layout.
5. **Add/Edit Place:** validation, date picker, dropdown, unsaved-changes warning.
6. **Settings/Profile:** theme, category, camera photo, persistent preferences, logout.
7. **About:** app version, release/debug mode, environment, host, licences.

## APIs and models

**Public catalogue:** OpenTripMap (`https://api.opentripmap.com/0.1/`), pending API key and Postman check.

`Place(xid, name, kinds, point{lat,lon}, image?, description?)`

Nested point, nullable images/text.

**CRUD:** MockAPI.io `/savedPlaces`; exact HTTPS base URL pending.

`SavedPlace(id, placeXid, country, status, plannedDate?, budget, notes, rating)`

GET/POST/PUT/DELETE.

A screen combines both resources by `placeXid`; the join is unit tested.

## Storage, device and split

Token → secure storage.

Theme/category → shared preferences.

Last catalogue/timestamp → application-documents file.

Camera photo → persistent file with permission checks.

Whole app works offline with `USE_FAKES=true`.

A owns Explore, core/api, tests.

B owns Collection, Account, core/storage, release.

Both review PRs.

## Risks

1. **Missing catalogue photos/API limits:** placeholders, error states, deterministic fakes.
2. **No network on exam day:** cached catalogue and full offline Fake mode.

**Approval:** No implementation before instructor approval; obtain written confirmation that this Final Project can also count for Lab 2.
