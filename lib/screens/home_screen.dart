import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../theme.dart';
import 'add_task_screen.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Box<Task> taskBox = Hive.box<Task>('tasks');

  void toggleDone(Task task) {
    task.isDone = !task.isDone;
    task.save();
  }

  void deleteTask(Task task) {
    task.delete();
  }

  void reorderTasks(int oldIndex, int newIndex) {
    final tasks = taskBox.values.toList();
    tasks.sort((a, b) => a.position.compareTo(b.position));

    if (newIndex > oldIndex) newIndex -= 1;
    final movedTask = tasks.removeAt(oldIndex);
    tasks.insert(newIndex, movedTask);

    // Update position field without clearing box
    for (int i = 0; i < tasks.length; i++) {
      tasks[i].position = i;
      tasks[i].save();
    }
    setState(() {}); // rebuild
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('IISTian Reminders'),
        actions: [
          IconButton(
            icon: Icon(themeProvider.isDark ? Icons.wb_sunny : Icons.nightlight_round),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: taskBox.listenable(),
        builder: (context, Box<Task> box, _) {
          final tasks = box.values.toList();
          if (tasks.isEmpty) return Center(child: Text('No tasks yet.'));
          tasks.sort((a, b) => a.position.compareTo(b.position));

          return ReorderableListView.builder(
            itemCount: tasks.length,
            onReorder: reorderTasks,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return Dismissible(
                key: Key(task.key.toString()),
                background: Container(
                  color: Colors.green,
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.only(left: 20),
                  child: Icon(Icons.check, color: Colors.white),
                ),
                secondaryBackground: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.only(right: 20),
                  child: Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  if (direction == DismissDirection.startToEnd) {
                    toggleDone(task);
                    return false;
                  } else if (direction == DismissDirection.endToStart) {
                    deleteTask(task);
                    return true;
                  }
                  return false;
                },
                child: Card(
                  color: AppTheme.categoryColors[task.category]?.withOpacity(0.2),
                  child: ListTile(
                    title: Text(task.title,
                        style: TextStyle(
                          decoration: task.isDone ? TextDecoration.lineThrough : null,
                          color: AppTheme.urgencyColors[task.urgency],
                        )),
                    subtitle: Text(
                        "${task.category} • ${task.recurrence} • ${AppTheme.urgencyLabels[task.urgency]}\n${task.scheduledDate}"),
                    trailing: Icon(Icons.drag_handle),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddTaskScreen(task: task),
                        )),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => AddTaskScreen())),
      ),
    );
  }
}