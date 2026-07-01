# SmartFruit Software Project Management Plan

## 1. Project Title

SmartFruit: A Mobile Application for Non-Destructive Tomato Maturity and Quality Assessment Using RGB Image Processing

## 2. Objectives

- Build an Android Flutter app for tomato image capture and upload.
- Authenticate users and synchronize analysis history through Supabase.
- Extract RGB features from tomato images.
- Classify tomato maturity into green mature, half-ripe, and fully red-ripe.
- Estimate selected quality indicators: firmness, lycopene, and carotenoids.
- Produce FYP-ready documentation and test evidence.

## 3. Scope

In scope:

- Tomato-only MVP.
- Login-required mobile app.
- Online image and result storage.
- RGB-based image processing.
- Threshold/rule/regression prediction.
- SRS, SDD, SPMP, and database schema.

Out of scope:

- Multi-fruit support.
- Deep learning model training.
- Actual laboratory result entry.
- iOS/web production release.

## 4. Timeline

| Phase | Duration | Deliverables |
| --- | ---: | --- |
| Planning and design | 1 week | SRS, SDD, SPMP, schema |
| Flutter foundation | 1 week | Auth, navigation, theme |
| Image workflow | 2 weeks | Capture/upload, confirmation, analysis |
| Supabase integration | 1 week | Storage, records, history |
| Validation and testing | 2 weeks | Test cases, result validation, fixes |
| Documentation and viva prep | 1 week | Final report material, demo script |

## 5. Risks

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Small dataset | Limits prediction accuracy | Use explainable estimates and state limitations |
| Poor lighting/background | Segmentation failure | Require black background and reject unsuitable images |
| Supabase setup delay | Blocks sync | Use documented schema and runtime config |
| Scope creep | Delays MVP | Keep ML and multi-fruit support as future work |

## 6. Quality Plan

- Run Flutter static analysis.
- Test image analysis service with known RGB cases.
- Test Supabase RLS manually after schema deployment.
- Demo with controlled black-background tomato images.
- Report limitations honestly in viva.

