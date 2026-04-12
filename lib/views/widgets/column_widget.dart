import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/board_controller.dart';
import '../../models/task_model.dart';
import 'task_card.dart';

class ColumnWidget extends StatelessWidget {
  final String title;
  final int pid;
  final List<Task> tasks;

  const ColumnWidget({
    super.key, 
    required this.title, 
    required this.pid, 
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2F33) : const Color(0xFFF1F2F4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок колонки
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : Colors.grey.shade800,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    tasks.length.toString(),
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.more_horiz,
                  size: 18,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                ),
              ],
            ),
          ),
          
          // Список задач с вертикальной прокруткой
          Expanded(
            child: DragTarget<Task>(
              builder: (context, candidateData, rejectedData) {
                return Container(
                  color: candidateData.isNotEmpty 
                      ? Colors.blue.withOpacity(0.1) 
                      : Colors.transparent,
                  child: ReorderableColumn(
                    key: ValueKey('column_$pid'),
                    pid: pid,
                    tasks: tasks,
                  ),
                );
              },
              onAcceptWithDetails: (details) {
                final task = details.data;
                final controller = Provider.of<BoardController>(context, listen: false);
                int newOrder = tasks.isEmpty ? 1 : tasks.last.order + 1;
                controller.moveTask(task: task, newParentId: pid, newOrder: newOrder);
              },
            ),
          ),
          
          // Кнопка "Add a card"
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Создание карточек в рамках ТЗ не требуется'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.add,
                      size: 18,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Add a card',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReorderableColumn extends StatelessWidget {
  final int pid;
  final List<Task> tasks;

  const ReorderableColumn({
    super.key,
    required this.pid,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableListView(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      buildDefaultDragHandles: false,
      proxyDecorator: (child, index, animation) {
        return Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(8),
          child: child,
        );
      },
      children: tasks.map((task) {
        return Draggable<Task>(
          key: ValueKey(task.id),
          data: task,
          feedback: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 270,
              child: TaskCard(task: task),
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.4,
            child: TaskCard(task: task),
          ),
          child: TaskCard(
            key: ValueKey('card_${task.id}'),
            task: task,
          ),
        );
      }).toList(),
      onReorder: (oldIndex, newIndex) {
        if (oldIndex < newIndex) newIndex -= 1;
        final task = tasks[oldIndex];
        final controller = Provider.of<BoardController>(context, listen: false);
        
        int newOrder;
        if (newIndex == 0) {
          newOrder = 1;
        } else if (newIndex >= tasks.length - 1) {
          newOrder = tasks.last.order + 1;
        } else {
          newOrder = tasks[newIndex].order;
          if (newOrder <= 0) newOrder = 1;
        }
        
        if (task.parentId == pid) {
          controller.moveTask(task: task, newParentId: pid, newOrder: newOrder);
        }
      },
    );
  }
}