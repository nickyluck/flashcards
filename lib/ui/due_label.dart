String dueTodayLabel({required int news, required int reviews}) {
  final total = news + reviews;
  final dueWord = total == 1 ? 'due' : 'dues';
  final newsWord = news == 1 ? 'nouvelle' : 'nouvelles';
  final reviewWord = reviews == 1 ? 'révision' : 'révisions';
  return '$total $dueWord aujourd\'hui · $news $newsWord · $reviews $reviewWord';
}

String studySessionLabel({
  required int news,
  required int reviews,
  required int learning,
}) {
  final total = news + reviews + learning;
  final cardWord = total == 1 ? 'carte' : 'cartes';
  final newsWord = news == 1 ? 'nouvelle' : 'nouvelles';
  final reviewWord = reviews == 1 ? 'révision' : 'révisions';
  final learningPart = learning == 0 ? '' : ' · $learning en apprentissage';
  return '$total $cardWord à étudier · $news $newsWord · $reviews $reviewWord$learningPart';
}

String waitingLabel({required int news, required int reviews}) {
  final newsWord = news == 1 ? 'nouvelle' : 'nouvelles';
  final reviewWord = reviews == 1 ? 'révision' : 'révisions';
  return 'Hors limite du jour : $news $newsWord · $reviews $reviewWord';
}
