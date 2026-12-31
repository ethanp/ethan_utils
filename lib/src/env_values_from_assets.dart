import 'package:flutter_dotenv/flutter_dotenv.dart';

Map<String, String> get envValues =>
    dotenv.isInitialized ? dotenv.env : const {};
