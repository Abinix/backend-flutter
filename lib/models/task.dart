class Task {
  final String id;
  final String title;
  final String description;
  final String priority;
  final String status;
  final String? dueDate;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    this.dueDate,
  });

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        description: j['description'] ?? '',
        priority: j['priority'] ?? 'medium',
        status: j['status'] ?? 'todo',
        dueDate: j['dueDate'],
      );
}
