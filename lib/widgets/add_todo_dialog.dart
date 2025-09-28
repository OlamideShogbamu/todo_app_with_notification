// lib/widgets/add_todo_dialog.dart (Enhanced with deadline picker)
import 'package:flutter/material.dart';

class AddTodoDialog extends StatefulWidget {
  final Function(String title, String description, DateTime? deadline) onAdd;

  const AddTodoDialog({super.key, required this.onAdd});

  @override
  AddTodoDialogState createState() => AddTodoDialogState();
}

class AddTodoDialogState extends State<AddTodoDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime? _selectedDeadline;
  TimeOfDay? _selectedTime;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add New Task'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTitleField(),
              SizedBox(height: 16),
              _buildDescriptionField(),
              SizedBox(height: 16),
              _buildDeadlineSection(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel'),
        ),
        ElevatedButton(onPressed: _handleSubmit, child: Text('Add')),
      ],
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: InputDecoration(
        labelText: 'Title',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.task),
      ),
      validator: (value) {
        if (value?.trim().isEmpty ?? true) {
          return 'Please enter a title';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: InputDecoration(
        labelText: 'Description (optional)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.description),
      ),
      maxLines: 3,
    );
  }

  Widget _buildDeadlineSection() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule, color: Colors.grey.shade600),
              SizedBox(width: 8),
              Text(
                'Deadline (optional)',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: Icon(Icons.calendar_today, size: 18),
                  label: Text(
                    _selectedDeadline == null
                        ? 'Pick Date'
                        : _formatDate(_selectedDeadline!),
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _selectedDeadline == null ? null : _pickTime,
                  icon: Icon(Icons.access_time, size: 18),
                  label: Text(
                    _selectedTime == null
                        ? 'Pick Time'
                        : _selectedTime!.format(context),
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
          if (_selectedDeadline != null)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(Icons.event, size: 16, color: Colors.blue.shade700),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Deadline: ${_formatFullDateTime()}',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _clearDeadline,
                      icon: Icon(
                        Icons.clear,
                        size: 18,
                        color: Colors.grey.shade600,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(minWidth: 32, minHeight: 32),
                      tooltip: 'Clear deadline',
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
      helpText: 'Select deadline date',
    );

    if (date != null) {
      setState(() {
        _selectedDeadline = date;
        // Set default time to end of day if no time is selected
        _selectedTime ??= TimeOfDay(hour: 23, minute: 59);
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay(hour: 23, minute: 59),
      helpText: 'Select deadline time',
    );

    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  void _clearDeadline() {
    setState(() {
      _selectedDeadline = null;
      _selectedTime = null;
    });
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

  String _formatFullDateTime() {
    if (_selectedDeadline == null) return '';

    String dateStr = _formatDate(_selectedDeadline!);
    if (_selectedTime != null) {
      dateStr += ' at ${_selectedTime!.format(context)}';
    }
    return dateStr;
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

    // Default to end of day
    return DateTime(
      _selectedDeadline!.year,
      _selectedDeadline!.month,
      _selectedDeadline!.day,
      23,
      59,
    );
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onAdd(
        _titleController.text.trim(),
        _descriptionController.text.trim(),
        _getFullDateTime(),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
