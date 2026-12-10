# Hidden Earth - Architecture Decisions

## Project Overview

Hidden Earth is a Flutter application for discovering natural places around the world and managing personal travel destinations.

The application uses OpenTripMap for public place data and MockAPI for saved places.

## Architecture Decisions

| # | Decision | Owner | Rejected Alternative |
|---|---|---|---|
| 1 | Use Flutter and Dart for cross-platform development. | Shared | Native Android only |
| 2 | Organize code into feature-first folders. | Shared | All code inside main.dart |
| 3 | Use Provider and ChangeNotifier for application state. | Shared | Using setState for all application state |
| 4 | Use OpenTripMap for discovering places. | Explore | Hardcoded place catalogue |
| 5 | Use MockAPI for saved places CRUD operations. | Collection | Custom backend server |
| 6 | Keep HTTP requests inside repositories. | Shared | HTTP requests inside widgets |
| 7 | Use Fake repositories for offline demonstrations. | Shared | Real API dependency during exams |
| 8 | Store authentication sessions in secure storage. | Account | SharedPreferences for session tokens |
| 9 | Store theme and default destination in SharedPreferences. | Account | Reset preferences on restart |
| 10 | Cache OpenTripMap responses for offline access. | Explore | Online-only catalogue |
| 11 | Use debounced destination search. | Explore | Sending requests on every keystroke |
| 12 | Join MockAPI and OpenTripMap data using place identifiers. | Collection | Separate disconnected details |
| 13 | Use image_picker for profile photos. | Account | No device photo feature |
| 14 | Persist selected profile photos locally. | Account | Temporary image cache only |
| 15 | Use signed APK releases with obfuscation and archived symbols. | Release | Debug APK distribution |

## Quality Assurance

- Flutter analyze reports no issues.
- 80 automated tests pass.
- The application supports Real API and Fake modes.
- The architecture layer-checking script is included.
- Android arm64 release APKs have been built.

## Security

- Local API configuration is excluded from Git.
- Android signing passwords and keystore files are private.
- Release symbols are archived separately.
- Real API credentials must not be published publicly.

## Team Review

Replace role-based owners with the actual team member names in the final version of TEAM.md.

Both developers must understand the technical decisions made in each other's areas.
