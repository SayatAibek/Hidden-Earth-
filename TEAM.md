# Hidden Earth — Team Agreement

**Project:** Hidden Earth
**Course:** Mobile Development
**Team Size:** 2 Developers

## 1. Team Members

| Team Member | Role | Main Responsibilities |
|---|---|---|
| Aibek Sayat | Partner A — Explore & API Developer | Explore, OpenTripMap API, search, integration and testing |
| Merey | Partner B — Collection & Mobile Developer | My Places, CRUD, Profile, Settings, storage, Android release and documentation |

## 2. Responsibilities

| Project Area                      | Owner       | Reviewer    |
|-----------------------------------|-------------|-------------|
| Explore feature and tests         | Aibek Sayat | Merey       |
| OpenTripMap API integration       | Aibek Sayat | Merey       |
| Search and Place Details          | Aibek Sayat | Merey       |
| Core API architecture             | Aibek Sayat | Merey       |
| Integration and API tests         | Aibek Sayat | Merey       |
| My Places and CRUD                | Merey       | Aibek Sayat |
| Login, Profile and Settings       | Merey       | Aibek Sayat |
| Local and secure storage          | Merey       | Aibek Sayat |
| Android release and documentation | Merey       | Aibek Sayat |

Both developers participate in testing, debugging, integration and code review.

## 3. Development Workflow

1. Use one shared GitHub repository.
2. Work in separate feature branches.
3. Write clear and meaningful commit messages.
4. Create pull requests before merging into `main`.
5. Review each other's code.
6. Run Flutter tests before merging.
7. Keep API keys and signing credentials private.

## 4. Contribution Rules

Both developers must use their own Git identities.

If required by the course, each member must contribute at least 35% of the commits.

Contribution evidence will be checked using:

`git shortlog -sn --all`

Actual percentages will be recorded after the final commits.

## 5. Architecture Decisions

Our team selected:

- Flutter and Dart for mobile development.
- Feature-first project architecture.
- Provider and ChangeNotifier for state management.
- Repository pattern for API communication.
- OpenTripMap for geographical information.
- MockAPI for saved places and CRUD operations.
- Fake repositories for offline demonstrations.
- Secure storage for login sessions.
- Shared preferences for settings.
- Local cache for offline data.
- Camera and Gallery for profile photos.
- Local images for featured destinations.
- Signed APKs for Android releases.

Detailed decisions are documented in `hidden_earth/docs/decisions.md`.

## 6. Final Verification

- [ ] Both developers confirm responsibilities.
- [ ] Instructor approval verified.
- [ ] All Flutter tests pass.
- [ ] Both developers review the final code.
- [ ] GitHub contribution percentages verified.
- [ ] Android release files checked.
- [ ] Documentation and screenshots completed.

**Team Agreement Status:** Pending final confirmation.