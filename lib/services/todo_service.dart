import 'package:hive/hive.dart';
import '../models/todo.dart';
import 'notification_service.dart';

class TodoService {
  static final TodoService _instance = TodoService._internal();
  factory TodoService() => _instance;
  TodoService._internal();

  late Box<Todo> _todoBox;
  final NotificationService _notificationService = NotificationService();

  void initialize() {
    _todoBox = Hive.box<Todo>('todos');
    _rescheduleAllNotifications();
  }

  // Basic CRUD operations
  List<Todo> getAllTodos() => _todoBox.values.toList();

  List<Todo> getRootTodos() {
    final todos = getAllTodos();
    final rootTodos = todos.where((todo) => todo.parentId == null).toList();
    rootTodos.sort((a, b) => a.order.compareTo(b.order));
    return rootTodos;
  }

  List<Todo> getSubTodos(String parentId) {
    final todos = getAllTodos();
    final subTodos = todos.where((todo) => todo.parentId == parentId).toList();
    subTodos.sort((a, b) => a.order.compareTo(b.order));
    return subTodos;
  }

  // Enhanced methods with notification support
  Future<void> addTodo(Todo todo) async {
    await _todoBox.put(todo.id, todo);

    // Add to parent if it's a subtodo
    if (todo.parentId != null) {
      final parent = _todoBox.get(todo.parentId!);
      if (parent != null) {
        parent.subTodoIds.add(todo.id);
        await parent.save();
      }
    }

    // Schedule notifications if deadline is set
    if (todo.deadline != null) {
      final scheduled = await _notificationService
          .scheduleDeadlineNotifications(todo);
      if (scheduled) {
        todo.hasNotifications = true;
        await todo.save();
      }
    }
  }

  Future<void> updateTodo(Todo todo) async {
    await todo.save();

    // Update notifications
    await _notificationService.cancelNotificationsForTodo(todo.id);

    if (todo.deadline != null && !todo.isDone) {
      final scheduled = await _notificationService
          .scheduleDeadlineNotifications(todo);
      todo.hasNotifications = scheduled;
    } else {
      todo.hasNotifications = false;
    }

    await todo.save();
  }

  Future<void> toggleTodoCompletion(Todo todo) async {
    final wasCompleted = todo.isDone;
    todo.isDone = !todo.isDone;
    todo.completedAt = todo.isDone ? DateTime.now() : null;

    // Cancel notifications if completed
    if (todo.isDone) {
      await _notificationService.cancelNotificationsForTodo(todo.id);
      todo.hasNotifications = false;
    } else if (todo.deadline != null) {
      // Reschedule notifications if uncompleted and has deadline
      final scheduled = await _notificationService
          .scheduleDeadlineNotifications(todo);
      todo.hasNotifications = scheduled;
    }

    await todo.save();

    // Show completion notification
    if (!wasCompleted && todo.isDone) {
      await _notificationService.showInstantNotification(
        title: 'Task Completed! 🎉',
        body: 'Great job completing "${todo.title}"',
      );
    }
  }

  Future<void> deleteTodo(Todo todo) async {
    // Delete all sub-todos recursively
    final subTodoIds = List<String>.from(todo.subTodoIds);
    for (String subTodoId in subTodoIds) {
      final subTodo = _todoBox.get(subTodoId);
      if (subTodo != null) {
        await deleteTodo(subTodo);
      }
    }

    // Cancel notifications
    await _notificationService.cancelNotificationsForTodo(todo.id);

    // Remove from parent if it's a subtodo
    if (todo.parentId != null) {
      final parent = _todoBox.get(todo.parentId!);
      if (parent != null) {
        parent.subTodoIds.remove(todo.id);
        await parent.save();
      }
    }

    await _todoBox.delete(todo.id);
  }

  Future<void> reorderTodos(List<Todo> todos) async {
    for (int i = 0; i < todos.length; i++) {
      todos[i].order = i;
      await todos[i].save();
    }
  }

  // Deadline management
  Future<void> updateTodoDeadline(String todoId, DateTime? newDeadline) async {
    final todo = _todoBox.get(todoId);
    if (todo == null) return;

    // Cancel existing notifications
    await _notificationService.cancelNotificationsForTodo(todoId);

    // Update deadline
    todo.deadline = newDeadline;

    // Schedule new notifications if needed
    if (newDeadline != null && !todo.isDone) {
      final scheduled = await _notificationService
          .scheduleDeadlineNotifications(todo);
      todo.hasNotifications = scheduled;
    } else {
      todo.hasNotifications = false;
    }

    await todo.save();
  }

  // Reschedule all notifications (called on app startup)
  Future<void> _rescheduleAllNotifications() async {
    final todos = getAllTodos();
    print('📅 Rescheduling notifications for ${todos.length} todos...');

    int rescheduled = 0;
    for (final todo in todos) {
      if (todo.deadline != null && !todo.isDone) {
        final scheduled = await _notificationService
            .scheduleDeadlineNotifications(todo);
        if (scheduled != todo.hasNotifications) {
          todo.hasNotifications = scheduled;
          await todo.save();
        }
        if (scheduled) rescheduled++;
      } else if (todo.hasNotifications) {
        // Clean up notifications for todos that no longer need them
        await _notificationService.cancelNotificationsForTodo(todo.id);
        todo.hasNotifications = false;
        await todo.save();
      }
    }

    print('✅ Rescheduled notifications for $rescheduled todos');
  }

  // Statistics and filters
  List<Todo> getOverdueTodos() =>
      getAllTodos().where((todo) => todo.isOverdue).toList();

  List<Todo> getTodayTodos() =>
      getAllTodos().where((todo) => todo.isDueToday && !todo.isDone).toList();

  List<Todo> getUpcomingTodos() {
    return getAllTodos()
        .where(
          (todo) => todo.deadline != null && !todo.isDone && !todo.isOverdue,
        )
        .toList()
      ..sort((a, b) => a.deadline!.compareTo(b.deadline!));
  }

  // Statistics
  int get totalTodos => getAllTodos().length;
  int get completedTodos => getAllTodos().where((todo) => todo.isDone).length;
  int get pendingTodos => getAllTodos().where((todo) => !todo.isDone).length;
  int get overdueTodos => getOverdueTodos().length;
  int get todayTodos => getTodayTodos().length;
}
