import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/task_item.dart';
import '../../../data/services/storage_service.dart';

class TaskChecklistWidget extends ConsumerStatefulWidget {
  final Map<String, dynamic>? params;

  const TaskChecklistWidget({
    super.key,
    this.params,
  });

  @override
  ConsumerState<TaskChecklistWidget> createState() =>
      _TaskChecklistWidgetState();
}

class _TaskChecklistWidgetState extends ConsumerState<TaskChecklistWidget> {
  List<TaskItem> _tasks = [];

  @override
  void initState() {
    super.initState();
    _initializeTasks();
  }

  void _initializeTasks() {
    if (widget.params != null && widget.params!['tasks'] != null) {
      final taskTitles = widget.params!['tasks'] as List<dynamic>;
      _tasks = taskTitles
          .map((title) => TaskItem(title: title.toString()))
          .toList();
    } else {
      // Default tasks
      _tasks = [
        TaskItem(title: 'Take a 5-minute break'),
        TaskItem(title: 'Drink a glass of water'),
        TaskItem(title: 'Stretch your body'),
      ];
    }

    // Save to storage
    for (final task in _tasks) {
      StorageService.saveTaskItem(task);
    }
  }

  Future<void> _toggleTask(TaskItem task) async {
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
    );

    await StorageService.saveTaskItem(updatedTask);

    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final completedCount = _tasks.where((t) => t.isCompleted).length;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.taskChecklistTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.taskChecklistSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                CircularProgressIndicator(
                  value: _tasks.isEmpty ? 0 : completedCount / _tasks.length,
                  backgroundColor: Colors.grey.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.moodVeryGood,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...(_tasks.map((task) {
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  task.title,
                  style: TextStyle(
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: task.isCompleted
                        ? Colors.grey
                        : Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                value: task.isCompleted,
                activeColor: AppTheme.moodVeryGood,
                onChanged: (_) => _toggleTask(task),
              );
            }).toList()),
            if (completedCount == _tasks.length && _tasks.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.moodVeryGood.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.celebration,
                      color: AppTheme.moodVeryGood,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Great job! All tasks completed! 🎉',
                        style: TextStyle(
                          color: AppTheme.moodVeryGood,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
