# Hidden Earth

Hidden Earth is a Flutter mobile application for discovering interesting
places around the world and creating a personal travel collection.

## Project Overview

The application helps users explore natural attractions and destinations
using the OpenTripMap API. Users can view place information, save their
favourite destinations, and manage travel plans through My Places.

The project was developed for the Mobile Development course.

## Main Features

- Explore attractions and destinations around the world.
- Search for locations using OpenTripMap.
- Browse eight featured regions with local photographs.
- View place details, descriptions and coordinates.
- Save attractions to My Places.
- Edit saved destinations, status, rating, notes and budget.
- Delete saved places with confirmation.
- Demo login and logout with persistent session storage.
- View profile and travel statistics.
- Select a profile picture using Camera or Gallery.
- Save the profile picture locally.
- Switch between light and dark themes.
- Remember the default destination.
- Use cached attraction data when offline.
- Retry failed API requests.
- Run an offline demonstration using Fake repositories.
- View application information on the About screen.

## Featured Destinations

1. Salar de Uyuni — Bolivia
2. Cappadocia — Türkiye
3. Antelope Canyon — United States
4. Almaty — Kazakhstan
5. Kyoto — Japan
6. Reykjavik — Iceland
7. Paris — France
8. Rome — Italy

Local region images are located in `assets/places/`.

These are representative region photographs. A region image may be
shown for several nearby attractions, rather than showing an exact
photograph of every individual place.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter / Dart | Mobile application development |
| Provider / ChangeNotifier | State management |
| OpenTripMap API | Geographical catalogue and place details |
| MockAPI | Saved places and CRUD operations |
| HTTP repositories | API communication |
| Fake repositories | Offline demonstration and testing |
| flutter_secure_storage | Secure session persistence |
| shared_preferences | Theme and destination preferences |
| Local file cache | Offline catalogue |
| image_picker | Camera and Gallery |
| Flutter Test | Unit and widget testing |
| Git / GitHub | Version control and collaboration |

## Application Architecture

The project follows a feature-first structure.

    lib/
      core/
        api/
        cache/
        storage/
      features/
        account/
        collection/
        explore/
      main.dart

    assets/
      places/

    docs/
      screenshots/
      decisions.md
      PHOTO_SOURCES.md

    test/
    tool/

Screens and widgets handle the interface.
ChangeNotifiers manage application state.
Repositories handle API requests and data access.

## Installation

Requirements:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android Emulator or physical Android device

Install dependencies:

    flutter pub get

Check available devices:

    flutter devices

## Running the Application

### Real API Mode

Create a private `local_config.json` containing the required
OpenTripMap API key.

Run on Android:

    flutter run -d emulator-5554 --dart-define-from-file=local_config.json

Run on Chrome:

    flutter run -d chrome --dart-define-from-file=local_config.json

Replace the device ID when necessary.

Do not commit API keys or private configuration files.

### Fake Mode

Run without live API connections:

    flutter run -d chrome --dart-define=USE_FAKES=true

Fake Mode uses predefined sample data for demonstrations and tests.

## API Integration

### OpenTripMap

API: https://api.opentripmap.com/0.1/

Used for:

- Searching destinations
- Retrieving nearby attractions
- Loading place details
- Reading coordinates and geographical information

### MockAPI

Collection resource: `/api/v1/saved_places`

Operations:

| Method | Action |
|---|---|
| GET | Read saved places |
| POST | Create a saved place |
| PUT | Update a saved place |
| DELETE | Delete a saved place |

The saved place's `placeId` corresponds to the OpenTripMap `xid`.

The authentication feature is a demonstration login system,
not a production identity provider.

## Offline Support

The real API implementation includes a local catalogue cache.
Previously loaded information can be shown when available offline.

Fake Mode is separate and provides deterministic sample data
without external API connections.

## Testing

Run static analysis:

    flutter analyze

Run automated tests:

    flutter test

Run architecture checks:

    bash tool/check_layers.sh

The project includes automated unit and widget tests for core
functions, state management, saved places and UI behaviour.

## Android Release

The application supports signed Android release builds.

Release build script:

    bash tool/build_release.sh

Version 1.1.0 uses build number 2.

Signing credentials and keystore files must remain private.
Debug symbols are stored separately.

Do not publicly distribute a Real API APK with an embedded
API key unless that exposure has been assessed and accepted.

## Screenshots

Final Android screenshots are stored in:

    docs/screenshots/

The screenshot set includes Explore, Place Details, My Places,
Profile and About.

## Documentation

- [Team Agreement](../TEAM.md)
- [Changelog](CHANGELOG.md)
- [Architecture Decisions](docs/decisions.md)
- [Photo Sources](docs/PHOTO_SOURCES.md)

## GitHub Repository

https://github.com/SayatAibek/Hidden-Earth-

## Project Status

Final Project — December 2026.

Third-party geographical information and photographs remain
subject to their respective terms and licences.
