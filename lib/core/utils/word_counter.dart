class WordCounter {
  static int countWords(String text) {
    if (text.trim().isEmpty) return 0;
    final words = text.trim().split(RegExp(r'\s+'));
    return words.where((w) => w.isNotEmpty).length;
  }

  static int countCharacters(String text) {
    return text.length;
  }

  static int calculateReadingTimeMinutes(String text) {
    final words = countWords(text);
    // Average reading speed: 200 words per minute
    final minutes = (words / 200).ceil();
    return minutes < 1 ? 1 : minutes;
  }
}
