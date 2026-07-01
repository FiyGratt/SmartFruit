import 'package:flutter_dotenv/flutter_dotenv.dart';

final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';

final supabasePublishableKey = dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ?? '';

final imageBucket = dotenv.env['SUPABASE_IMAGE_BUCKET'] ?? 'tomato-images';

const profilesTable = 'profiles';
const analysisRecordsTable = 'analysis_records';