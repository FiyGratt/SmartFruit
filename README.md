SmartFruit: Tomato Quality Analyzer

SmartFruit is a Flutter mobile application developed for preliminary tomato quality assessment using image-based analysis. The app allows users to capture or upload tomato images, analyze tomato maturity, estimate selected quality indicators, and store assessment records digitally using Supabase.

Overview

SmartFruit helps users perform a simple tomato quality assessment through a mobile application. Instead of relying only on manual visual inspection, the app uses image-based analysis to support tomato maturity classification and quality estimation.

The system is designed for educational, prototype, and research purposes. It is not intended to replace laboratory-based postharvest quality testing.

Features
Capture tomato image using phone camera
Upload tomato image from gallery
Analyze tomato maturity stage
Extract RGB-based image features
Estimate selected quality indicators
Store analysis records in Supabase
Upload tomato images to Supabase Storage
View previous analysis history
Export analysis records
Simple and user-friendly mobile interface
Quality Indicators

The app focuses on preliminary tomato quality assessment based on image-related features.

The selected indicators include:

Tomato maturity stage
RGB color features
Lycopene estimation
Carotenoids estimation
Firmness estimation

These values are estimates and may be affected by lighting, camera quality, background, and image clarity.

Tech Stack
Category	Technology
Mobile Framework	Flutter
Programming Language	Dart
State Management	Riverpod
Backend	Supabase
Database	Supabase PostgreSQL
Storage	Supabase Storage
Image Source	Camera / Gallery
Platform	Android
