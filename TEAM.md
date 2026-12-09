
# Hidden Earth — Team Agreement

**Status:** Draft. Complete names and confirm roles with your partner before instructor approval.

## Owners and reviewers

| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/explore/` + tests | Partner A (name pending) | Partner B |
| `lib/features/collection/` + tests | Partner B (name pending) | Partner A |
| `lib/features/account/` + tests | Partner B (name pending) | Partner A |
| `lib/core/api/` | Partner A (name pending) | Partner B |
| `lib/core/storage/` | Partner B (name pending) | Partner A |
| Integration and remaining tests | Partner A (name pending) | Partner B |
| Release, Android signing, documentation | Partner B (name pending) | Partner A |

## Workflow

- One shared GitHub repository, one branch per task named `feature/<name>`.
- A change reaches `main` only through a pull request approved by the other partner, with at least one useful review comment.
- Each developer commits under their own Git name and email.
- Neither contributor may have fewer than 35% of the commits (`git shortlog -sn`).
- Use specific commit messages, for example: `Add offline catalogue cache` rather than `fix` or `final`.
- Each feature must have its owner and matching tests.
- Both partners learn the other person's design decisions.

## APIs

- Catalogue: OpenTripMap, `https://api.opentripmap.com/0.1/` (API key required; test in Postman).
- Collection: MockAPI.io `/savedPlaces`; actual HTTPS base URL: **PENDING**.
- API evidence: add screenshots to `docs/` before starting Dart code.

## Decisions (draft, confirm owner and alternatives)

| Decision | Owner | Rejected alternative |
|---|---|---|
| OpenTripMap for geographic catalogue | Partner A | Hardcoded attractions only |
| MockAPI.io for persisted collection CRUD | Partner B | Writing our own backend |
| Feature-first folders plus state/data/UI layers | Partner A | All widgets in one `main.dart` |
| HTTP and Fake implementations behind repositories | Partner A | Calling HTTP directly from screens |
| Secure storage for authentication token | Partner B | Plain shared preferences token |
| File cache for offline catalogue | Partner A | No offline catalogue |
| Shared preferences for theme and default filter | Partner B | Losing settings on restart |
| Camera photo on profile with permissions | Partner B | Camera permission at app launch |

## Contribution evidence and approvals

- `git shortlog -sn` output: **ADD ON DEFENCE DAY**.
- Instructor approval of `PROPOSAL.md`: **PENDING**.
- Written approval for one Final Project to count for Lab 2: **PENDING CONFIRMATION**.
- Both partners confirm agreement: **PENDING**.
