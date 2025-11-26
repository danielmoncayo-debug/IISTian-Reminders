import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/task.dart';
import '../theme.dart';
import '../services/notification_service.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? task;
  AddTaskScreen({this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late String title;
  String category = 'Work';
  String recurrence = 'None';
  int urgency = 1;
  DateTime selectedDate = DateTime.now();

  final Box<Task> taskBox = Hive.box<Task>('tasks');

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      title = widget.task!.title;
      category = widget.task!.category;
      recurrence = widget.task!.recurrence;
      urgency = widget.task!.urgency;
      selectedDate = widget.task!.scheduledDate;
    } else {
      title = '';
    }
  }

  Future<void> saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final task = widget.task;
    if (task != null) {
      task.title = title;
      task.category = category;
      task.recurrence = recurrence;
      task.urgency = urgency;
      task.scheduledDate = selectedDate;
      await task.save();
      await NotificationService.scheduleTaskNotification(task);
    } else {
      final newTask = Task(
        title: title,
        category: category,
        recurrence: recurrence,
        urgency: urgency,
        scheduledDate: selectedDate,
        position: taskBox.length, // place at bottom
      );
      await taskBox.add(newTask);
      await NotificationService.scheduleTaskNotification(newTask);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.task != null ? 'Edit Task' : 'Add Task')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: title,
                decoration: InputDecoration(labelText: 'Task Title'),
                validator: (v) => v!.isEmpty ? 'Enter a title' : null,
                onSaved: (v) => title = v!,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: category,
                items: AppTheme.categoryColors.keys
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (v) => setState(() => category = v!),
                decoration: InputDecoration(labelText: 'Category'),
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: recurrence,
                items: ['None', 'Hourly', 'Daily', 'Weekly', 'Monthly']
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) => setState(() => recurrence = v!),
                decoration: InputDecoration(labelText: 'Recurrence'),
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: urgency,
                items: [1, 2, 3, 4]
                    .map((u) =>
                        DropdownMenuItem(value: u, child: Text(AppTheme.urgencyLabels[u]!)))
                    .toList(),
                onChanged: (v) => setState(() => urgency = v!),
                decoration: InputDecoration(labelText: 'Urgency'),
              ),
              SizedBox(height: 16),
              ListTile(
                title: Text('Date & Time'),
                subtitle: Text('${selectedDate.toLocal()}'),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100));
                  if (date != null) {
                    final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(selectedDate));
                    if (time != null) {
                      setState(() {
                        selectedDate = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    }
                  }
                },
              ),
              SizedBox(height: 24),
              ElevatedButton(
                child: Text('Save Task'),
                onPressed: saveTask,
              ),
            ],
          ),
        ),
      ),
    );
  }
}