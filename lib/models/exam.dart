class Exam {
  final String subject;
  final String format;
  final DateTime date;

  Exam({required this.subject, required this.format, required this.date});

  // Превращаем объект в строку для сохранения
  Map<String, dynamic> toJson() => {
    'subject': subject,
    'format': format,
    'date': date.toIso8601String(),
  };

  // Восстанавливаем объект из строки
  factory Exam.fromJson(Map<String, dynamic> json) => Exam(
    subject: json['subject'],
    format: json['format'],
    date: DateTime.parse(json['date']),
  );
}