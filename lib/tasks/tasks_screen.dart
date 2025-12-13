import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../main.dart'; // для analytics и crashlytics

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _controller = TextEditingController();
  final _db = FirebaseFirestore.instance;
  
  String get _userId => FirebaseAuth.instance.currentUser?.uid ?? '';

  CollectionReference get _tasksRef => 
      _db.collection('users').doc(_userId).collection('tasks');

  Future<void> _addTask() async {
    if (_controller.text.trim().isEmpty) return;
    
    await _tasksRef.add({
      'title': _controller.text.trim(),
      'completed': false,
      'priority': 'normal',
      'createdAt': FieldValue.serverTimestamp(),
    });
    
    await _db.collection('users').doc(_userId).set({
      'tasksCount': FieldValue.increment(1),
    }, SetOptions(merge: true));
    
    // Analytics: логируем создание задачи
    analytics.logEvent(name: 'task_created');
    
    _controller.clear();
  }

  Future<void> _toggleTask(String id, bool current) async {
    await _tasksRef.doc(id).update({
      'completed': !current,
      'completedAt': !current ? FieldValue.serverTimestamp() : null,
    });
    
    // Analytics: логируем выполнение задачи
    if (!current) {
      analytics.logEvent(name: 'task_completed');
    }
  }

  Future<void> _setPriority(String id, String priority) async {
    await _tasksRef.doc(id).update({'priority': priority});
    
    // Analytics: логируем изменение приоритета
    analytics.logEvent(
      name: 'task_priority_changed',
      parameters: {'priority': priority},
    );
  }

  Future<void> _deleteTask(String id) async {
    await _tasksRef.doc(id).delete();
    await _db.collection('users').doc(_userId).set({
      'tasksCount': FieldValue.increment(-1),
    }, SetOptions(merge: true));
    
    // Analytics: логируем удаление
    analytics.logEvent(name: 'task_deleted');
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'high': return Colors.red;
      case 'low': return Colors.grey;
      default: return Colors.orange;
    }
  }

  // ⚠️ ОПАСНЫЕ МЕТОДЫ ДЛЯ ТЕСТИРОВАНИЯ CRASHLYTICS
  
  void _testNonFatalError() {
    try {
      // Симулируем ошибку парсинга данных
      final badData = {'count': 'not_a_number'};
      final count = badData['count'] as int; // Это вызовет ошибку!
      print(count);
    } catch (e, stack) {
      // Записываем non-fatal ошибку в Crashlytics
      crashlytics.recordError(e, stack, reason: 'Ошибка парсинга данных');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Non-fatal error отправлен в Crashlytics!')),
      );
    }
  }

  void _testFatalCrash() {
    // Это вызовет реальный краш приложения!
    throw Exception('Тестовый краш для Crashlytics!');
  }

  void _logCustomMessage() {
    // Добавляем лог-сообщения для контекста краша
    crashlytics.log('Пользователь нажал кнопку логирования');
    crashlytics.setCustomKey('last_action', 'log_button');
    crashlytics.setCustomKey('tasks_count', 42);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Лог записан в Crashlytics!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(user?.email ?? 'Задачи'),
        actions: [
          // Меню для тестирования Crashlytics
          PopupMenuButton<String>(
            icon: const Icon(Icons.bug_report, color: Colors.red),
            tooltip: 'Тест Crashlytics',
            onSelected: (value) {
              switch (value) {
                case 'log':
                  _logCustomMessage();
                  break;
                case 'non_fatal':
                  _testNonFatalError();
                  break;
                case 'crash':
                  _testFatalCrash();
                  break;
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'log', child: Text('📝 Записать лог')),
              const PopupMenuItem(value: 'non_fatal', child: Text('⚠️ Non-fatal ошибка')),
              const PopupMenuItem(value: 'crash', child: Text('💥 Краш приложения')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              analytics.logEvent(name: 'logout');
              FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Новая задача...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _addTask, icon: const Icon(Icons.add)),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _tasksRef.orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.task_alt, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Нет задач', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }
                
                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final completed = data['completed'] ?? false;
                    final priority = data['priority'] ?? 'normal';
                    
                    return Dismissible(
                      key: Key(doc.id),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => _deleteTask(doc.id),
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: ListTile(
                        leading: Checkbox(
                          value: completed,
                          onChanged: (_) => _toggleTask(doc.id, completed),
                        ),
                        title: Text(
                          data['title'] ?? '',
                          style: TextStyle(
                            decoration: completed ? TextDecoration.lineThrough : null,
                            color: completed ? Colors.grey : null,
                          ),
                        ),
                        trailing: PopupMenuButton<String>(
                          icon: Icon(Icons.flag, color: _priorityColor(priority)),
                          onSelected: (v) => _setPriority(doc.id, v),
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'high', child: Text('🔴 Высокий')),
                            const PopupMenuItem(value: 'normal', child: Text('🟠 Обычный')),
                            const PopupMenuItem(value: 'low', child: Text('⚪ Низкий')),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
