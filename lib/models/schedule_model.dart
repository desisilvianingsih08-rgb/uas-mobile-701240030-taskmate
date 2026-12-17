
class Schedule {
  final int? id;
  final String subject;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String lecturer;
  final String room;

  const Schedule({
    this.id,
    required this.subject,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.lecturer,
    required this.room,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject': subject,
      'dayOfWeek': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
      'lecturer': lecturer,
      'room': room,
    };
  }

  factory Schedule.fromMap(Map<String, dynamic> map) {
    return Schedule(
      id: map['id'] as int?,
      subject: map['subject'] as String,
      dayOfWeek: map['dayOfWeek'] as int,
      startTime: map['startTime'] as String,
      endTime: map['endTime'] as String,
      lecturer: map['lecturer'] as String,
      room: map['room'] as String,
    );
  }

  Schedule copyWith({
    int? id,
    String? subject,
    int? dayOfWeek,
    String? startTime,
    String? endTime,
    String? lecturer,
    String? room,
  }) {
    return Schedule(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      lecturer: lecturer ?? this.lecturer,
      room: room ?? this.room,
    );
  }
}
