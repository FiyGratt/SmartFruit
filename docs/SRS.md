# SmartFruit Software Requirements Specification

## 1. Introduction

SmartFruit is an Android mobile application for non-destructive tomato maturity and quality assessment using RGB image processing. The app converts the existing RStudio-based tomato image analysis workflow into a mobile tool that researchers, lab assistants, inspectors, and consumers can use to capture a tomato image, extract RGB features, classify maturity, estimate selected quality indicators, and save the analysis online.

## 2. Supported Evidence

The project is directly supported by the provided tomato thesis, article, R scripts, CSV datasets, and spreadsheet results. These resources support:

- Tomato-only assessment for the current scope.
- Three maturity classes: green mature, half-ripe, and fully red-ripe.
- Smartphone image capture against a black background.
- RGB feature extraction and threshold-based segmentation.
- Relationship between RGB features and quality parameters such as firmness, pH, lycopene, and carotenoids.
- Explainable threshold/rule/regression methods as a realistic MVP approach.

The available dataset is small, so deep learning is not part of the MVP.

## 3. Users And Roles

- Consumer: captures and views personal tomato assessments.
- Researcher: captures assessments, views technical RGB/quality values, and exports records.
- Lab Assistant: captures assessments and supports controlled image acquisition.
- Inspector: reviews analysis history and quality estimates for screening.
- Admin: manages user roles and can review all project records.

## 4. Functional Requirements

- FR1: Users shall register, sign in, sign out, and recover access using Supabase Auth.
- FR2: Users shall select their role during profile setup.
- FR3: Users shall capture a tomato image using the camera.
- FR4: Users shall upload a tomato image from the gallery.
- FR5: Users shall confirm the image before analysis.
- FR6: The app shall guide users to capture tomatoes on a black background.
- FR7: The app shall reject unsuitable images when quality checks fail.
- FR8: The app shall segment the tomato area using image-processing rules.
- FR9: The app shall calculate mean red, green, and blue intensity values.
- FR10: The app shall classify maturity as green mature, half-ripe, or fully red-ripe.
- FR11: The app shall estimate firmness, lycopene, and carotenoids using calibrated regression/rule logic.
- FR12: The app shall display RGB values and quality estimates to the user.
- FR13: The app shall upload the image to Supabase Storage.
- FR14: The app shall save analysis records to Supabase PostgreSQL.
- FR15: Users shall view synchronized analysis history after login on any device.
- FR16: Users shall open individual analysis details.
- FR17: Users shall delete their own analysis records.
- FR18: Users shall export analysis data as CSV text.
- FR19: Researcher, lab assistant, inspector, and admin roles shall be able to view more technical detail than consumers.

## 5. Non-Functional Requirements

- NFR1: Android-first mobile application.
- NFR2: Processing should complete within 3 seconds on a normal demo device for typical images.
- NFR3: The app should remain usable with temporary network interruption and clearly show sync errors.
- NFR4: The interface shall be polished, friendly, and understandable for non-technical users.
- NFR5: English-only interface.
- NFR6: No dark mode is required for MVP.
- NFR7: Source code shall avoid storing Supabase keys directly in committed code.

## 6. Data Requirements

Each analysis record shall store:

- User ID
- User role
- Image URL/path
- Mean red, green, and blue values
- Predicted maturity stage
- Confidence score
- Estimated firmness
- Estimated lycopene
- Estimated carotenoids
- Optional location text
- Optional user note
- Date/time
- Processing version

Actual lab result entry is excluded from MVP.

## 7. Security And Privacy Requirements

- Users shall only access their own records by default.
- Admins may access all records using role-based policies.
- Uploaded images shall be stored in a Supabase Storage bucket.
- Row Level Security shall be enabled for all application tables.
- Authentication shall be required before accessing analysis features.

## 8. Constraints

- No additional tomato samples will be collected.
- Predictions are estimates based on limited available data and should not be presented as certified laboratory measurements.
- Best image capture requires a black background and reasonable lighting.

