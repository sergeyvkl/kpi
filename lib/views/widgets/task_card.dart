import 'package:flutter/material.dart';
import '../../models/task_model.dart';

class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF3D4047) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : Colors.grey.shade900,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          
          Row(
            children: [
              if (task.id % 2 == 0)
                Icon(
                  Icons.subject,
                  size: 16,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              
              if (task.id % 2 == 0)
                const SizedBox(width: 8),
              
              if (task.id % 3 == 0)
                Row(
                  children: [
                    Icon(
                      Icons.check_box_outlined,
                      size: 16,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '2/3',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              
              if (task.id % 3 == 0)
                const SizedBox(width: 8),
              
              if (task.id % 4 == 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: task.id % 5 == 0 
                        ? (isDark ? Colors.red.shade900 : Colors.red.shade50)
                        : (isDark ? Colors.grey.shade800 : Colors.grey.shade100),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: task.id % 5 == 0 
                            ? Colors.red.shade300
                            : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'July 15',
                        style: TextStyle(
                          fontSize: 12,
                          color: task.id % 5 == 0 
                              ? Colors.red.shade300
                              : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                        ),
                      ),
                    ],
                  ),
                ),
              
              if (task.id % 4 == 0)
                const SizedBox(width: 8),
              
              const Spacer(),
              
              CircleAvatar(
                radius: 10,
                backgroundColor: isDark ? Colors.blue.shade900 : Colors.blue.shade100,
                child: Text(
                  'A',
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Colors.blue.shade200 : Colors.blue.shade700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}