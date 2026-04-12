import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/board_controller.dart';
import '../../controllers/theme_controller.dart';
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
      child: Consumer2<BoardController, ThemeController>(
        builder: (context, boardController, themeController, child) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Row(
              children: [
                // ЛЕВАЯ ПАНЕЛЬ
                _buildLeftSidebar(context),
                
                // ОСНОВНОЙ КОНТЕНТ
                Expanded(
                  child: Column(
                    children: [
                      _buildHeader(context, themeController),
                      Expanded(
                        child: boardController.isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : boardController.error != null
                                ? _buildErrorBanner(context, boardController.error!)
                                : Scrollbar(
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
                                        final tasks = boardController.columns[pid] ?? [];
                                        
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
                                  ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLeftSidebar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: 260,
      color: isDark ? const Color(0xFF2D2F33) : Colors.white,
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
                    color: isDark ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Рабочие места',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _buildSidebarItem(context, Icons.dashboard, 'Доски'),
                _buildSidebarItem(context, Icons.people, 'Участник'),
                _buildSidebarItem(context, Icons.settings, 'Настройки'),
                const SizedBox(height: 16),
                Text(
                  'Отмечено звездочкой',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                _buildSidebarItem(context, Icons.star, 'Доска команды', isStarred: true),
                _buildSidebarItem(context, Icons.person, 'Сергей Клюйков'),
                _buildSidebarItem(context, Icons.email, 'sergeyvkl@gmail.com'),
                _buildSidebarItem(context, Icons.telegram, '@Sergeyklyuykov'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(BuildContext context, IconData icon, String title, {bool isStarred = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return ListTile(
      dense: true,
      leading: Icon(
        icon,
        size: 18,
        color: isStarred && !isDark ? Colors.amber : null,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isStarred ? FontWeight.w500 : FontWeight.normal,
          color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
        ),
      ),
      onTap: () {},
    );
  }

  Widget _buildHeader(BuildContext context, ThemeController themeController) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: isDark ? const Color(0xFF2D2F33) : Colors.white,
      child: Row(
        children: [
          Text(
            'Доска команды',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.grey.shade800,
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
          
          // КНОПКА ПЕРЕКЛЮЧЕНИЯ ТЕМЫ
          IconButton(
            icon: Icon(
              themeController.isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: isDark ? Colors.white70 : Colors.grey.shade700,
            ),
            onPressed: () {
              themeController.toggleTheme();
            },
            tooltip: themeController.isDarkMode ? 'Светлая тема' : 'Темная тема',
          ),
          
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

  Widget _buildErrorBanner(BuildContext context, String error) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: isDark ? Colors.red.shade900.withOpacity(0.3) : Colors.red.shade50,
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: isDark ? Colors.red.shade300 : Colors.red.shade700,
          ),
          const SizedBox(width: 8),
          Text(
            error,
            style: TextStyle(
              color: isDark ? Colors.red.shade300 : Colors.red.shade700,
            ),
          ),
        ],
      ),
    );
  }
}