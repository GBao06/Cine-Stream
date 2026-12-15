// Pass your own key at build time:
//   flutter run --dart-define-from-file=.env.json
// or:
//   flutter run --dart-define=TMDB_API_KEY=your_key
const API_KEY = String.fromEnvironment('TMDB_API_KEY');

final List<Map<String, dynamic>> categories = [];
