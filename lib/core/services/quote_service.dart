import 'dart:math';

class DailyQuote {
  final String text;
  final String author;

  const DailyQuote({required this.text, required this.author});
}

class QuoteService {
  static const List<DailyQuote> _quotes = [
    DailyQuote(
      text: "Journaling is like whispering to one's self and listening at the same time.",
      author: "Mina Murray",
    ),
    DailyQuote(
      text: "Fill your paper with the breathings of your heart.",
      author: "William Wordsworth",
    ),
    DailyQuote(
      text: "In the journal I do not just express myself more freely than I tend to do in person. I create myself.",
      author: "Susan Sontag",
    ),
    DailyQuote(
      text: "Writing in a journal reminds you of your goals and of your learning in life.",
      author: "Robin Sharma",
    ),
    DailyQuote(
      text: "Keep a notebook. Travel with it, eat with it, sleep with it. Slap into it every stray thought.",
      author: "Jack London",
    ),
    DailyQuote(
      text: "What a wonderful thought it is that some of the best days of our lives haven't even happened yet.",
      author: "Anne Frank",
    ),
    DailyQuote(
      text: "Start writing, no matter what. The water does not flow until the faucet is turned on.",
      author: "Louis L'Amour",
    ),
  ];

  static DailyQuote getTodayQuote() {
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return _quotes[dayOfYear % _quotes.length];
  }

  static DailyQuote getRandomQuote() {
    final random = Random();
    return _quotes[random.nextInt(_quotes.length)];
  }
}
