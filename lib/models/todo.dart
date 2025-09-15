class Todo {
  final int? id;
  String title;
  String description;
  DateTime? dueDate;
  String priority; // 'สูง', 'กลาง', 'ต่ำ'
  bool isDone;
  Todo({
    this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.priority = 'กลาง',
    this.isDone = false,
  });
  // แปลงเป็น Map ส ำหรับบันทึกลง SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'due_date': dueDate?.toIso8601String(),
      'priority': priority,
      'is_done': isDone ? 1 : 0,
    };
  }

  // สร้ำงจำก Map ที่อ่ำนจำก SQLite
  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      dueDate: map['due_date'] != null && map['due_date'] != ''
          ? DateTime.tryParse(map['due_date'])
          : null,
      priority: map['priority'] as String? ?? 'กลาง',
      isDone: (map['is_done'] as int) == 1,
    );
  }
}
