String dueTodayLabel({required int news, required int reviews}) {
  final total = news + reviews;
  final dueWord = total == 1 ? 'due' : 'dues';
  final newsWord = news == 1 ? 'nouvelle' : 'nouvelles';
  final reviewWord = reviews == 1 ? 'révision' : 'révisions';
  return '$total $dueWord aujourd\'hui · $news $newsWord · $reviews $reviewWord';
}
