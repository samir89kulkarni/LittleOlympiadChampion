# Little Olympiad Champion — Modular Xcode Project

## Project structure
- `App/`: app entry point and tab navigation
- `Models/`: `Subject` and `Question` models
- `Data/`: `QuestionBank` JSON loading and query helpers
- `Views/Home/`: home screen and subject card
- `Views/Practice/`: subject browsing, filters and mock-test entry
- `Views/Quiz/`: quiz flow, feedback and results
- `Views/Progress/`: saved progress and reusable stat card
- `Questions/question-bank.json`: 1,000 offline question records

## Open and run
1. Extract this folder on a Mac with Xcode installed.
2. Open `LittleOlympiadChampion.xcodeproj`.
3. Choose an iPhone/iPad simulator and press Run.
4. To use a real iPhone, set your own Apple development team under Signing & Capabilities and choose a unique Bundle Identifier.

The project is configured for iOS 16+ and bundles the JSON question bank as a resource.

## Question source
No official past papers were supplied. The bank is generated practice in common Olympiad styles and is not verified official past-paper content. Have a Class 1 teacher review the questions before publishing.

## Build status
The project structure and file references have been generated, but it has not been compiled in Xcode in this environment. Xcode on macOS is required to build and sign the app.


## Protocol-based architecture

The app now uses dependency inversion for its core data services:

- `QuestionRepository` defines the question-query contract.
- `JSONQuestionRepository` loads the bundled question bank and implements that contract.
- `ProgressRepository` defines progress persistence operations.
- `UserDefaultsProgressRepository` stores quiz progress using `UserDefaults`.
- `AppDependencies` injects repository implementations through SwiftUI's environment.

Views depend on protocols rather than the concrete JSON loader. A future remote API, database, or test fake can implement the same protocols without rewriting the UI. This is protocol-oriented dependency injection within one Xcode target (not separate Swift Package modules).

To use a fake repository in previews/tests, construct an `AppDependencies` value with your fake implementations and inject it using `.environment(\\.appDependencies, dependencies)`.


## Topic-wise question bank
The question bank now contains 500 questions: 5 subjects × 10 topics × exactly 10 questions per topic. Each topic offers Easy, Medium, and Hard filters. Topic-level answered counts and accuracy are stored locally. The mixed mock test samples questions across the complete bank.
