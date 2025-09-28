import 'package:flutter/material.dart';
import '../models/todo.dart';

class TodoItem extends StatefulWidget {
  final Todo todo;
  final List<Todo> subTodos;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onAddSubTodo;
  final Function(Todo) onToggleSubTodo;
  final Function(Todo) onDeleteSubTodo;
  final Function(int, int) onReorderSubTodos;

  const TodoItem({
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
  _TodoItemState createState() => _TodoItemState();
}

class _TodoItemState extends State<TodoItem> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4),
      elevation: 2,
      color: _getCardColor(), // Enhanced: Color based on deadline status
      child: Column(
        children: [
          _buildMainTile(),
          if (isExpanded && widget.subTodos.isNotEmpty) _buildSubTodos(),
        ],
      ),
    );
  }

  // Enhanced: Get card color based on deadline status
  Color _getCardColor() {
    if (widget.todo.isDone) return Colors.grey.shade50;
    if (widget.todo.isOverdue) return Colors.red.shade50;
    if (widget.todo.isDueToday) return Colors.orange.shade50;
    if (widget.todo.isDueSoon) return Colors.blue.shade50;
    return Colors.white;
  }

  Widget _buildMainTile() {
    return ListTile(
      leading: Checkbox(
        value: widget.todo.isDone,
        onChanged: (_) => widget.onToggle(),
        activeColor: Colors.green,
      ),
      title: Column(
        // Enhanced: Column to add deadline chip
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.todo.title,
            style: TextStyle(
              decoration: widget.todo.isDone
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              color: widget.todo.isDone ? Colors.grey : Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          // Enhanced: Add deadline chip if deadline exists
          if (widget.todo.deadline != null)
            Padding(
              padding: EdgeInsets.only(top: 4),
              child: _buildDeadlineChip(),
            ),
        ],
      ),
      subtitle: widget.todo.description.isNotEmpty
          ? Padding(
              // Enhanced: Add padding for better spacing
              padding: EdgeInsets.only(top: 4),
              child: Text(
                widget.todo.description,
                style: TextStyle(
                  decoration: widget.todo.isDone
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  color: widget.todo.isDone
                      ? Colors.grey
                      : Colors.grey.shade600,
                ),
              ),
            )
          : null,
      trailing: _buildTrailing(),
    );
  }

  // Enhanced: Build deadline status chip
  Widget _buildDeadlineChip() {
    if (widget.todo.deadline == null) return SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: widget.todo.deadlineColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.todo.deadlineColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.todo.deadlineIcon,
            size: 12,
            color: widget.todo.deadlineColor,
          ),
          SizedBox(width: 4),
          Text(
            widget.todo.deadlineText,
            style: TextStyle(
              fontSize: 10,
              color: widget.todo.deadlineColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Enhanced: Show notification icon if notifications are active
          if (widget.todo.hasNotifications)
            Padding(
              padding: EdgeInsets.only(left: 4),
              child: Icon(
                Icons.notifications_active,
                size: 10,
                color: widget.todo.deadlineColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTrailing() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.subTodos.isNotEmpty) _buildSubTodoCount(),
        _buildExpandButton(),
        _buildMenuButton(),
      ],
    );
  }

  // Enhanced: Show progress of subtodos (completed/total)
  Widget _buildSubTodoCount() {
    final completedCount = widget.subTodos.where((todo) => todo.isDone).length;
    final totalCount = widget.subTodos.length;
    final isAllCompleted = completedCount == totalCount;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      margin: EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: isAllCompleted ? Colors.green.shade100 : Colors.blue.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$completedCount/$totalCount',
        style: TextStyle(
          fontSize: 10,
          color: isAllCompleted ? Colors.green.shade700 : Colors.blue.shade700,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildExpandButton() {
    return IconButton(
      icon: Icon(
        isExpanded ? Icons.expand_less : Icons.expand_more,
        color: Colors.grey.shade600,
      ),
      onPressed: () {
        setState(() {
          isExpanded = !isExpanded;
        });
      },
      padding: EdgeInsets.all(8), // Enhanced: Better padding
      constraints: BoxConstraints(minWidth: 32, minHeight: 32),
    );
  }

  // Enhanced: Add deadline editing option to menu
  Widget _buildMenuButton() {
    return PopupMenuButton(
      icon: Icon(Icons.more_vert, color: Colors.grey.shade600),
      padding: EdgeInsets.all(8),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'add_subtodo',
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, size: 20),
              SizedBox(width: 8),
              Text('Add Subtask'),
            ],
          ),
        ),
        // Enhanced: Add deadline editing option
        if (widget.todo.deadline != null)
          PopupMenuItem(
            value: 'edit_deadline',
            child: Row(
              children: [
                Icon(Icons.schedule, size: 20),
                SizedBox(width: 8),
                Text('Edit Deadline'),
              ],
            ),
          ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 20, color: Colors.red),
              SizedBox(width: 8),
              Text('Delete', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        if (value == 'add_subtodo') {
          widget.onAddSubTodo();
        } else if (value == 'edit_deadline') {
          _showDeadlineDialog(); // Enhanced: Show deadline editing dialog
        } else if (value == 'delete') {
          _showDeleteDialog();
        }
      },
    );
  }

  Widget _buildSubTodos() {
    return Container(
      margin: EdgeInsets.only(left: 16, right: 8, bottom: 8),
      child: ReorderableListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: widget.subTodos.length,
        onReorder: widget.onReorderSubTodos,
        itemBuilder: (context, index) {
          final subTodo = widget.subTodos[index];
          return _buildSubTodoItem(subTodo);
        },
      ),
    );
  }

  // Enhanced: Add deadline display to subtodos
  Widget _buildSubTodoItem(Todo subTodo) {
    return Card(
      key: ValueKey(subTodo.id),
      margin: EdgeInsets.symmetric(vertical: 2),
      color: Colors.grey.shade50,
      child: ListTile(
        dense: true,
        leading: Checkbox(
          value: subTodo.isDone,
          onChanged: (_) => widget.onToggleSubTodo(subTodo),
          activeColor: Colors.green,
        ),
        title: Column(
          // Enhanced: Add deadline info to subtodos
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              subTodo.title,
              style: TextStyle(
                decoration: subTodo.isDone
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                color: subTodo.isDone ? Colors.grey : Colors.black87,
                fontSize: 14,
              ),
            ),
            // Enhanced: Mini deadline chip for subtodos
            if (subTodo.deadline != null)
              Padding(
                padding: EdgeInsets.only(top: 2),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 1),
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
                      Icon(
                        subTodo.deadlineIcon,
                        size: 10,
                        color: subTodo.deadlineColor,
                      ),
                      SizedBox(width: 2),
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
                ),
              ),
          ],
        ),
        subtitle: subTodo.description.isNotEmpty
            ? Text(
                subTodo.description,
                style: TextStyle(
                  decoration: subTodo.isDone
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  color: subTodo.isDone ? Colors.grey : Colors.grey.shade600,
                  fontSize: 12,
                ),
              )
            : null,
        trailing: IconButton(
          icon: Icon(
            Icons.delete_outline,
            size: 18,
            color: Colors.red.shade400,
          ),
          onPressed: () => widget.onDeleteSubTodo(subTodo),
          padding: EdgeInsets.all(4),
          constraints: BoxConstraints(minWidth: 28, minHeight: 28),
        ),
      ),
    );
  }

  // Enhanced: Dialog for editing deadlines
  void _showDeadlineDialog() {
    DateTime? selectedDate = widget.todo.deadline != null
        ? DateTime(
            widget.todo.deadline!.year,
            widget.todo.deadline!.month,
            widget.todo.deadline!.day,
          )
        : null;
    TimeOfDay? selectedTime = widget.todo.deadline != null
        ? TimeOfDay.fromDateTime(widget.todo.deadline!)
        : null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit Deadline'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.calendar_today),
                title: Text(
                  selectedDate == null
                      ? 'No date selected'
                      : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                ),
                trailing: Icon(Icons.edit),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate ?? DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 365)),
                  );
                  if (date != null) {
                    setDialogState(() {
                      selectedDate = date;
                      selectedTime ??= TimeOfDay(hour: 23, minute: 59);
                    });
                  }
                },
              ),
              if (selectedDate != null)
                ListTile(
                  leading: Icon(Icons.access_time),
                  title: Text(selectedTime?.format(context) ?? 'No time'),
                  trailing: Icon(Icons.edit),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime:
                          selectedTime ?? TimeOfDay(hour: 23, minute: 59),
                    );
                    if (time != null) {
                      setDialogState(() => selectedTime = time);
                    }
                  },
                ),
            ],
          ),
          actions: [
            if (widget.todo.deadline != null)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Note: You'll need to add an onUpdateDeadline callback
                  // to your widget to handle deadline updates
                  print('Remove deadline for ${widget.todo.title}');
                },
                child: Text('Remove Deadline'),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedDate == null
                  ? null
                  : () {
                      final deadline = selectedTime != null
                          ? DateTime(
                              selectedDate!.year,
                              selectedDate!.month,
                              selectedDate!.day,
                              selectedTime!.hour,
                              selectedTime!.minute,
                            )
                          : DateTime(
                              selectedDate!.year,
                              selectedDate!.month,
                              selectedDate!.day,
                              23,
                              59,
                            );
                      Navigator.of(context).pop();
                      // Note: You'll need to add an onUpdateDeadline callback
                      // to your widget to handle deadline updates
                      print(
                        'Update deadline for ${widget.todo.title} to $deadline',
                      );
                    },
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete this task and all its subtasks?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onDelete();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }
}
