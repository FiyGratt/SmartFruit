# SmartFruit Software Design Description

## 1. Architecture

SmartFruit uses a Flutter client with Supabase as the backend. The app follows a feature-oriented layered structure:

- Presentation: screens, widgets, navigation, visual states.
- Application: controllers and state holders.
- Domain: entities, prediction rules, image-analysis models.
- Data: Supabase authentication, database, storage, and repositories.

## 2. Flutter Structure

```text
lib/
  main.dart
  src/
    app/
    auth/
    analysis/
    history/
    settings/
    shared/
```

## 3. Main Components

- SupabaseConfig: reads backend configuration from `--dart-define`.
- AuthService: sign in, sign up, sign out, session access.
- ProfileService: profile creation and role storage.
- ImageAnalysisService: decodes image bytes, checks quality, segments tomato pixels, calculates RGB statistics.
- PredictionService: converts RGB statistics into maturity stage and quality estimates.
- AnalysisRepository: uploads images and persists analysis records.
- CsvExportService: creates exportable CSV text for records.

## 4. Image Processing Design

The MVP uses explainable RGB image processing:

1. Decode selected image.
2. Resize internally for performance.
3. Inspect brightness and contrast.
4. Identify tomato candidate pixels using RGB channel rules.
5. Reject image if tomato pixel ratio is too low or the background is not sufficiently dark.
6. Calculate mean RGB values from segmented pixels.
7. Run maturity classification and quality estimation.

Recommended capture condition: single tomato on a black background.

## 5. Prediction Design

Classification uses the provided dataset trends:

- Green mature: high green intensity and low red-green difference.
- Half-ripe: red is high and green is moderate.
- Fully red-ripe: green intensity is low and red is dominant.

Quality estimation uses calibrated linear interpolation/regression from available study ranges. Results are displayed as estimates with confidence notes.

## 6. Supabase Interaction

- Auth handles login sessions.
- Storage bucket `tomato-images` stores uploaded tomato images.
- Table `profiles` stores user display name and role.
- Table `analysis_records` stores computed metrics and image URL.

## 7. State Management

The MVP uses Flutter `ChangeNotifier` services through inherited application state. This keeps the project lightweight and understandable for FYP evaluation. Riverpod can be introduced later if the app grows.

## 8. Error Handling

- Missing Supabase configuration: show setup screen.
- Invalid login: show authentication error.
- Poor image quality: show rejection reason and capture tips.
- Upload/database failure: show sync error and allow retry.
- Empty history: show friendly empty state.

