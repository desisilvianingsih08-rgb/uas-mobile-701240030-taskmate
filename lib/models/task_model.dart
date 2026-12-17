
class Task {
  final int? id;
  final String title;
  final String subject;
  final String description;
  final String deadline;
  final bool isCompleted;

  Task({
    this.id,
    required this.title,
    required this.subject,
    required this.description,
    required this.deadline,
    this.isCompleted = false,
  });

  // Mengubah data Map menjadi objek Task
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      subject: map['subject'] as String,
      description: map['description'] as String,
      deadline: map['deadline'] as String,
      isCompleted: (map['isCompleted'] as int) == 1,
    );
  }

  // Mengubah objek Task menjadi Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'description': description,
      'deadline': deadline,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }
}
