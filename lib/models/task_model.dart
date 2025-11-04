

enum TaskStatus {
  todo,
  inProgress,
  done;

  static TaskStatus fromString(String statusStr) {
    switch (statusStr) {
      case 'inProgress':
        return TaskStatus.inProgress;
      case 'done':
        return TaskStatus.done;
      case 'todo':
      default:
        return TaskStatus.todo;
    }
  }

  String toJsonString() {
    return toString().split('.').last;
  }
}

class TaskModel {
  final String id;
  String title;
  String description;
  final DateTime createdAt;
  TaskStatus status;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.createdAt,
    this.status = TaskStatus.todo,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: TaskStatus.fromString(json['status'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'status': status.toJsonString(),
    };
  }
}

