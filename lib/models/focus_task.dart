class FocusTask {
  final String id;
  final String title;
  final bool isDone;
  final DateTime createdAt;

  const FocusTask({
    required this.id,
    required this.title,
    this.isDone = false,
    required this.createdAt,
  });

  FocusTask copyWith({String? title, bool? isDone}) => FocusTask(
        id: id,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isDone': isDone,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FocusTask.fromJson(Map<String, dynamic> json) => FocusTask(
        id: json['id'] as String,
        title: json['title'] as String,
        isDone: json['isDone'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
