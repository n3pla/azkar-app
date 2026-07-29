/// Maps a category id to its scene-art filename within a skin's asset
/// folder (`assets/skins/<skin>/<file>`).
const Map<String, String> categoryImageFiles = {
  'morning': 'morning.png',
  'evening': 'evening.png',
  'after_prayer': 'after_prayer.png',
  'before_sleep': 'before_sleep.png',
};

String categoryImageFile(String categoryId) =>
    categoryImageFiles[categoryId] ?? 'morning.png';
