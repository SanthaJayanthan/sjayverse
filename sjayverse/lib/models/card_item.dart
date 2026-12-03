class CardItem {
  final String id;
  final String deckId;
  String question;
  String answer;

  CardItem({
    required this.id,
    required this.deckId,
    required this.question,
    required this.answer,
  });

  factory CardItem.fromJson(Map<String, dynamic> json) {
    return CardItem(
      id: json['id'],
      deckId: json['deckId'],
      question: json['question'],
      answer: json['answer'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'deckId': deckId,
      'question': question,
      'answer': answer,
    };
  }
}
