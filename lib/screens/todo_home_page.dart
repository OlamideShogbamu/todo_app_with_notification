import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/todo_service.dart';

// Enhanced StylishTodoItem with deadline support
class StylishTodoItem extends StatelessWidget {
  final Todo todo;
  final List<Todo> subTodos;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onAddSubTodo;
  final Function(Todo) onToggleSubTodo;
  final Function(Todo) onDeleteSubTodo;
  final Function(int, int, {String? parentId}) onReorderSubTodos;

  const StylishTodoItem({
    super.key,
    required this.todo,
    required this.subTodos,
    required this.onToggle,
    required this.onDelete,
    required this.onAddSubTodo,
    required this.onToggleSubTodo,
    required this.onDeleteSubTodo,
    required this.onReorderSubTodos,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: _getCardColor(colorScheme), // Enhanced: Color based on deadline
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: onToggle,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: todo.isDone
                            ? colorScheme.primary
                            : colorScheme.onSurface.withOpacity(0.4),
                        width: 2,
                      ),
                      color: todo.isDone
                          ? colorScheme.primary
                          : Colors.transparent,
                    ),
                    child: todo.isDone
                        ? Icon(
                            Icons.check,
                            size: 20,
                            color: colorScheme.onPrimary,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        todo.title,
                        style: textTheme.titleMedium?.copyWith(
                          decoration: todo.isDone
                              ? TextDecoration.lineThrough
                              : null,
                          color: todo.isDone
                              ? colorScheme.onSurface.withOpacity(0.6)
                              : colorScheme.onSurface,
                        ),
                      ),
                      // Enhanced: Add deadline chip
                      if (todo.deadline != null) ...[
                        const SizedBox(height: 4),
                        _buildDeadlineChip(todo, colorScheme, textTheme),
                      ],
                      if (todo.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          todo.description,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.7),
                            decoration: todo.isDone
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (subTodos.isNotEmpty)
                  _buildSubTodoCount(colorScheme, textTheme),
                IconButton(
                  icon: Icon(
                    Icons.add_circle_outline,
                    color: colorScheme.primary.withOpacity(0.7),
                  ),
                  onPressed: onAddSubTodo,
                ),
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: colorScheme.error.withOpacity(0.7),
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
            // Display sub-todos if any
            if (subTodos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 48.0, top: 8.0),
                child: Column(
                  children: subTodos
                      .map(
                        (subTodo) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: () => onToggleSubTodo(subTodo),
                                borderRadius: BorderRadius.circular(15),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: subTodo.isDone
                                          ? colorScheme.primary
                                          : colorScheme.onSurface.withOpacity(
                                              0.3,
                                            ),
                                      width: 1.5,
                                    ),
                                    color: subTodo.isDone
                                        ? colorScheme.primary.withOpacity(0.8)
                                        : Colors.transparent,
                                  ),
                                  child: subTodo.isDone
                                      ? Icon(
                                          Icons.check,
                                          size: 16,
                                          color: colorScheme.onPrimary,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      subTodo.title,
                                      style: textTheme.bodyMedium?.copyWith(
                                        decoration: subTodo.isDone
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: subTodo.isDone
                                            ? colorScheme.onSurface.withOpacity(
                                                0.5,
                                              )
                                            : colorScheme.onSurface.withOpacity(
                                                0.8,
                                              ),
                                      ),
                                    ),
                                    // Enhanced: Mini deadline chip for subtodos
                                    if (subTodo.deadline != null) ...[
                                      const SizedBox(height: 2),
                                      _buildMiniDeadlineChip(
                                        subTodo,
                                        colorScheme,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: colorScheme.onSurface.withOpacity(0.5),
                                ),
                                onPressed: () => onDeleteSubTodo(subTodo),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Enhanced: Get card color based on deadline status
  Color _getCardColor(ColorScheme colorScheme) {
    if (todo.isDone) return colorScheme.surface;
    if (todo.isOverdue) return Colors.red.shade50;
    if (todo.isDueToday) return Colors.orange.shade50;
    if (todo.isDueSoon) return Colors.blue.shade50;
    return colorScheme.surface;
  }

  // Enhanced: Build deadline status chip
  Widget _buildDeadlineChip(
    Todo todo,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: todo.deadlineColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: todo.deadlineColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(todo.deadlineIcon, size: 12, color: todo.deadlineColor),
          const SizedBox(width: 4),
          Text(
            todo.deadlineText,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: todo.deadlineColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (todo.hasNotifications) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.notifications_active,
              size: 10,
              color: todo.deadlineColor,
            ),
          ],
        ],
      ),
    );
  }

  // Enhanced: Mini deadline chip for subtodos
  Widget _buildMiniDeadlineChip(Todo subTodo, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: subTodo.deadlineColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: subTodo.deadlineColor.withOpacity(0.3),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(subTodo.deadlineIcon, size: 8, color: subTodo.deadlineColor),
          const SizedBox(width: 2),
          Text(
            subTodo.deadlineText,
            style: TextStyle(
              fontSize: 8,
              color: subTodo.deadlineColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Enhanced: Show progress of subtodos
  Widget _buildSubTodoCount(ColorScheme colorScheme, TextTheme textTheme) {
    final completedCount = subTodos.where((todo) => todo.isDone).length;
    final totalCount = subTodos.length;
    final isAllCompleted = completedCount == totalCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: isAllCompleted
            ? Colors.green.shade100
            : colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$completedCount/$totalCount',
        style: textTheme.bodySmall?.copyWith(
          fontSize: 10,
          color: isAllCompleted ? Colors.green.shade700 : colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// Enhanced AddTodoDialog with deadline support
class AddTodoDialog extends StatefulWidget {
  final Function(String title, String description, DateTime? deadline)
  onAdd; // Enhanced signature

  const AddTodoDialog({super.key, required this.onAdd});

  @override
  _AddTodoDialogState createState() => _AddTodoDialogState();
}

class _AddTodoDialogState extends State<AddTodoDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _titleErrorText;
  DateTime? _selectedDeadline;
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _titleErrorText = _titleController.text.trim().isEmpty
          ? 'Title cannot be empty'
          : null;
    });

    if (_titleErrorText == null) {
      final deadline = _getFullDateTime();
      widget.onAdd(
        _titleController.text.trim(),
        _descriptionController.text.trim(),
        deadline,
      );
      Navigator.of(context).pop();
    }
  }

  DateTime? _getFullDateTime() {
    if (_selectedDeadline == null) return null;

    if (_selectedTime != null) {
      return DateTime(
        _selectedDeadline!.year,
        _selectedDeadline!.month,
        _selectedDeadline!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );
    }

    return DateTime(
      _selectedDeadline!.year,
      _selectedDeadline!.month,
      _selectedDeadline!.day,
      23,
      59,
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(Duration(days: 1));
    final targetDate = DateTime(date.year, date.month, date.day);

    if (targetDate == today) {
      return 'Today';
    } else if (targetDate == tomorrow) {
      return 'Tomorrow';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      title: Text('Add New Task', style: textTheme.titleLarge),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Task Title',
                hintText: 'e.g., Buy groceries',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                errorText: _titleErrorText,
                prefixIcon: Icon(Icons.edit_note, color: colorScheme.primary),
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Description (Optional)',
                hintText: 'e.g., Milk, eggs, bread...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: Icon(
                  Icons.description,
                  color: colorScheme.secondary,
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            // Enhanced: Deadline section
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        color: colorScheme.secondary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Deadline (optional)',
                        style: textTheme.titleSmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(
                            _selectedDeadline == null
                                ? 'Pick Date'
                                : _formatDate(_selectedDeadline!),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _selectedDeadline == null
                              ? null
                              : _pickTime,
                          icon: const Icon(Icons.access_time, size: 16),
                          label: Text(
                            _selectedTime == null
                                ? 'Pick Time'
                                : _selectedTime!.format(context),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_selectedDeadline != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.event,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Deadline: ${_formatDate(_selectedDeadline!)} ${_selectedTime != null ? "at ${_selectedTime!.format(context)}" : ""}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _selectedDeadline = null;
                                _selectedTime = null;
                              });
                            },
                            icon: Icon(
                              Icons.clear,
                              size: 16,
                              color: colorScheme.onSurface.withOpacity(0.6),
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 24,
                              minHeight: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: colorScheme.onSurface.withOpacity(0.6),
          ),
          child: Text('Cancel', style: textTheme.labelLarge),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          child: Text(
            'Add Task',
            style: textTheme.labelLarge?.copyWith(color: colorScheme.onPrimary),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        _selectedDeadline = date;
        _selectedTime ??= const TimeOfDay(hour: 23, minute: 59);
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 23, minute: 59),
    );

    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }
}

class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key});

  @override
  _TodoHomePageState createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  final TodoService _todoService = TodoService();
  List<Todo> rootTodos = [];

  @override
  void initState() {
    super.initState();
    _todoService.initialize(); // Enhanced: Ensure service is initialized
    _loadTodos();
  }

  void _loadTodos() {
    setState(() {
      rootTodos = _todoService.getRootTodos();
    });
  }

  void _addTodo({String? parentId}) {
    showDialog(
      context: context,
      builder: (context) => AddTodoDialog(
        onAdd: (title, description, deadline) async {
          // Enhanced: Accept deadline parameter
          final todo = Todo(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: title,
            description: description,
            deadline: deadline, // Enhanced: Set deadline
            parentId: parentId,
            order: parentId == null
                ? rootTodos.length
                : _todoService.getSubTodos(parentId).length,
          );

          await _todoService.addTodo(todo); // Enhanced: Use async addTodo
          _loadTodos();
        },
      ),
    );
  }

  void _toggleTodo(Todo todo) async {
    // Enhanced: Use async method
    await _todoService.toggleTodoCompletion(
      todo,
    ); // Enhanced: Use service method
    _loadTodos();
  }

  void _deleteTodo(Todo todo) async {
    // Enhanced: Use async method
    await _todoService.deleteTodo(todo); // Enhanced: Use service method
    _loadTodos();
  }

  void _reorderTodos(int oldIndex, int newIndex, {String? parentId}) async {
    // Enhanced: Use async method
    List<Todo> currentList = parentId == null
        ? rootTodos
        : _todoService.getSubTodos(parentId);

    if (newIndex > oldIndex) newIndex--;

    final Todo item = currentList.removeAt(oldIndex);
    currentList.insert(newIndex, item);

    await _todoService.reorderTodos(
      currentList,
    ); // Enhanced: Use service method
    _loadTodos();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: colorScheme.primary.withOpacity(0.1),
              child: Icon(Icons.person_rounded, color: colorScheme.primary),
            ),
            const SizedBox(width: 10),
            Text('Hello, theSHOGBAMU!', style: textTheme.headlineSmall),
          ],
        ),
        actions: [
          // Enhanced: Add deadline stats
          if (rootTodos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _todoService.overdueTodos > 0
                        ? Colors.red.shade100
                        : colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _todoService.overdueTodos > 0
                        ? '${_todoService.overdueTodos} overdue'
                        : '${_todoService.todayTodos} due today',
                    style: textTheme.bodySmall?.copyWith(
                      color: _todoService.overdueTodos > 0
                          ? Colors.red.shade700
                          : colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
            onPressed: () {
              // Handle settings action
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Your Tasks',
                    style: textTheme.headlineMedium?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Text(
                  '${rootTodos.where((t) => !t.isDone).length} pending',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: rootTodos.isEmpty
                ? _buildEmptyState(colorScheme, textTheme)
                : ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: rootTodos.length,
                    onReorder: (oldIndex, newIndex) =>
                        _reorderTodos(oldIndex, newIndex),
                    itemBuilder: (context, index) {
                      final todo = rootTodos[index];
                      return StylishTodoItem(
                        key: ValueKey(todo.id),
                        todo: todo,
                        subTodos: _todoService.getSubTodos(todo.id),
                        onToggle: () => _toggleTodo(todo),
                        onDelete: () => _deleteTodo(todo),
                        onAddSubTodo: () => _addTodo(parentId: todo.id),
                        onToggleSubTodo: _toggleTodo,
                        onDeleteSubTodo: _deleteTodo,
                        onReorderSubTodos:
                            (oldIndex, newIndex, {String? parentId}) =>
                                _reorderTodos(
                                  oldIndex,
                                  newIndex,
                                  parentId: todo.id,
                                ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTodo(),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme, TextTheme textTheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt_rounded,
            size: 80,
            color: colorScheme.onSurface.withOpacity(0.2),
          ),
          const SizedBox(height: 24),
          Text(
            'No tasks yet!',
            style: textTheme.headlineSmall?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              'Tap the "+" button below to add your first task and get organized.',
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
