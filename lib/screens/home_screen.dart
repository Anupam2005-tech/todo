import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/todo_provider.dart';
import '../providers/theme_provider.dart';
import '../models/todo.dart';
import 'add_edit_todo_screen.dart';
import '../widgets/todo_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/theme_toggle.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch todos on first frame after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TodoProvider>().fetchTodos();
      }
    });
  }

  void _navigateToAdd() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AddEditTodoScreen()));
  }

  void _navigateToEdit(Todo todo) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => AddEditTodoScreen(todo: todo)));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks').animate().fadeIn(duration: 500.ms).slideX(begin: -0.2, end: 0, duration: 500.ms, curve: Curves.easeOutQuart),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ThemeToggle(
              onTap: () => context.read<ThemeProvider>().toggleTheme(),
              currentMode: context.watch<ThemeProvider>().themeMode,
            ).animate().scale(delay: 200.ms, duration: 400.ms, curve: Curves.easeOutBack),
          ),
        ],
      ),
      body: Consumer<TodoProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.todos.isEmpty) {
            return const EmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 100),
            itemCount: provider.todos.length,
            itemBuilder: (context, index) {
              final todo = provider.todos[index];
              return Dismissible(
                key: ValueKey(todo.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) {
                  provider.deleteTodo(todo.id!);
                  _showUndoSnackBar(context, provider);
                },
                background: _buildDismissBackground(isDark),
                child: TodoTile(
                  todo: todo,
                  onToggle: () => provider.toggleTodo(todo),
                  onEdit: () => _navigateToEdit(todo),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAdd,
        child: const Icon(Icons.add_rounded, size: 28),
      ).animate().scale(delay: 400.ms, duration: 500.ms, curve: Curves.elasticOut),
    );
  }

  // Red gradient delete background on swipe
  Widget _buildDismissBackground(bool isDark) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.delete_outline_rounded,
        color: Color(0xFFEF4444),
        size: 24,
      ),
    );
  }

  void _showUndoSnackBar(BuildContext context, TodoProvider provider) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Todo deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => provider.undoDelete(),
        ),
        duration: const Duration(seconds: 3),
      ),
    );

    // Forcibly clear the snackbar after 3 seconds to prevent it getting stuck
    Future.delayed(const Duration(seconds: 3), () {
      try {
        messenger.hideCurrentSnackBar();
      } catch (_) {}
    });
  }
}
