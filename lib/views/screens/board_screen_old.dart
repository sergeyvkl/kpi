import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/board_controller.dart';
import '../widgets/column_widget.dart';

class BoardScreen extends StatelessWidget {
  final ScrollController _scrollController = ScrollController(); 
  final Map<int, String> folderNames = {
    318200: '📋 Бухгалтерия',
    317719: '✅ Завершено',
    318194: '🤖 ТГ бот',
    318139: '📌 Текучка',
    4257: '📁 Задачи',
  };

  BoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BoardController()..loadTasks(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F2F5),
        body: Row(
          children: [
            // ЛЕВАЯ ПАНЕЛЬ
            _buildLeftSidebar(),
            
            // ОСНОВНОЙ КОНТЕНТ
            Expanded(
              child: Column(
                children: [
                  _buildHeader(),

                  Expanded(
                    child: Consumer<BoardController>(
                      builder: (context, controller, child) {
                        if (controller.isLoading) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        
                        if (controller.error != null) {
                          return _buildErrorBanner(controller.error!);
                        }

                        // Scrollbar добавлен здесь
                        return Scrollbar(
                          controller: _scrollController,
                          thumbVisibility: true,
                          thickness: 8.0,
                          radius: const Radius.circular(4),
                          child: ListView.builder(
                            controller: _scrollController,
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.all(16),
                            itemCount: folderNames.length,
                            itemBuilder: (context, index) {
                              final entry = folderNames.entries.elementAt(index);
                              final pid = entry.key;
                              final title = entry.value;
                              final tasks = controller.columns[pid] ?? [];
                              
                              return Container(
                                width: 300,
                                margin: const EdgeInsets.only(right: 12),
                                child: ColumnWidget(
                                  title: title,
                                  pid: pid,
                                  tasks: tasks,
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftSidebar() {
    return Container(
      width: 260,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Icon(Icons.grid_view, size: 20, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'KPI-DRIVE',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Рабочие места',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.dashboard, size: 18),
                  title: const Text('Доски'),
                  onTap: () {},
                ),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.people, size: 18),
                  title: const Text('Участник'),
                  onTap: () {},
                ),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.settings, size: 18),
                  title: const Text('Настройки'),
                  onTap: () {},
                ),
                const SizedBox(height: 16),
                Text(
                  'Отмечено звездочкой',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.star, size: 18, color: Colors.amber),
                  title: const Text(
                    'Доска команды',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  onTap: () {},
                ),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.star_border, size: 18),
                  title: const Text('Сергей Клюйков'),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        children: [
          Text(
            'Доска команды',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.star_border, size: 20),
            onPressed: () {},
          ),
          const SizedBox(width: 16),
          CircleAvatar(
            radius: 12,
            backgroundColor: Colors.grey.shade300,
          ),
          const SizedBox(width: 4),
          CircleAvatar(
            radius: 12,
            backgroundColor: Colors.blue.shade100,
            child: const Text('+3', style: TextStyle(fontSize: 10)),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
          CircleAvatar(
            radius: 14,
            backgroundColor: Colors.blue.shade700,
            child: const Text(
              'JD',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Приглашение'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade50,
              foregroundColor: Colors.blue.shade700,
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: Colors.red.shade50,
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: 8),
          Text(error, style: TextStyle(color: Colors.red.shade700)),
        ],
      ),
    );
  }
}