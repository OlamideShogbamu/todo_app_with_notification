import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:flutter/material.dart';

part 'todo.g.dart';

@JsonSerializable()
@HiveType(typeId: 0)
class Todo extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  bool isDone;

  @HiveField(4)
  String? parentId;

  @HiveField(5)
  List<String> subTodoIds;

  @HiveField(6)
  int order;

  @HiveField(7)
  DateTime? deadline;

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  DateTime? completedAt;

  @HiveField(10)
  bool hasNotifications;

  Todo({
    required this.id,
    required this.title,
    required this.description,
    this.isDone = false,
    this.parentId,
    List<String>? subTodoIds,
    this.order = 0,
    this.deadline,
    DateTime? createdAt,
    this.completedAt,
    this.hasNotifications = false,
  }) : subTodoIds = subTodoIds ?? [],
       createdAt = createdAt ?? DateTime.now();

  // Deadline status getters
  bool get isOverdue =>
      deadline != null && DateTime.now().isAfter(deadline!) && !isDone;

  bool get isDueToday =>
      deadline != null && _isSameDay(deadline!, DateTime.now());

  bool get isDueTomorrow {
    if (deadline == null) return false;
    final tomorrow = DateTime.now().add(Duration(days: 1));
    return _isSameDay(deadline!, tomorrow);
  }

  bool get isDueSoon {
    if (deadline == null || isDone) return false;
    final now = DateTime.now();
    final timeDiff = deadline!.difference(now);
    return timeDiff.inHours <= 24 && timeDiff.inHours > 0;
  }

  Duration? get timeUntilDeadline {
    if (deadline == null || isDone) return null;
    final now = DateTime.now();
    return deadline!.isAfter(now) ? deadline!.difference(now) : null;
  }

  String get deadlineText {
    if (deadline == null) return '';
    if (isDone) return 'Completed';
    if (isOverdue) return 'Overdue';
    if (isDueToday) return 'Due Today';
    if (isDueTomorrow) return 'Due Tomorrow';

    final timeLeft = timeUntilDeadline;
    if (timeLeft == null) return 'Overdue';

    if (timeLeft.inDays > 0) {
      return '${timeLeft.inDays} days left';
    } else if (timeLeft.inHours > 0) {
      return '${timeLeft.inHours} hours left';
    } else if (timeLeft.inMinutes > 0) {
      return '${timeLeft.inMinutes} minutes left';
    } else {
      return 'Due now';
    }
  }

  Color get deadlineColor {
    if (isDone) return Colors.green;
    if (isOverdue) return Colors.red;
    if (isDueToday) return Colors.orange;
    if (isDueSoon) return Colors.blue;
    return Colors.grey;
  }

  IconData get deadlineIcon {
    if (isDone) return Icons.check_circle;
    if (isOverdue) return Icons.warning;
    if (isDueToday) return Icons.today;
    if (isDueSoon) return Icons.schedule;
    return Icons.event;
  }

  static bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  // Factory methods
  factory Todo.fromJson(Map<String, dynamic> json) => _$TodoFromJson(json);
  Map<String, dynamic> toJson() => _$TodoToJson(this);
}
