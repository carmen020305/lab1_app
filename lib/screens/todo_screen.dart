import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/todo.dart';
import '../todos/bloc/todo_bloc.dart';
import '../todos/bloc/todo_event.dart';
import '../todos/bloc/todo_state.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class TodoTile extends StatelessWidget {
  final Todo todo;
  final ValueChanged<bool?> onChanged;

  const TodoTile({super.key, required this.todo, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: CheckboxListTile(
        title: Text(todo.title),
        value: todo.completed,
        onChanged: onChanged,
      ),
    );
  }
}

class _TodoScreenState extends State<TodoScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        final done = state.todos.where((t) => t.completed).length;

        return Scaffold(
          appBar: AppBar(
            title: Text('Todos ($done done)'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => context.read<TodoBloc>().add(LoadTodos()),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(controller: _input),
              ),
              Expanded(
                child: state.loading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: state.todos.length,
                        itemBuilder: (context, index) {
                          final todo = state.todos[index];
                          return Dismissible(
                            key: ValueKey(todo.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) {
                              context.read<TodoBloc>().add(RemoveTodo(todo.id));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Todo "${todo.title}" deleted'),
                                ),
                              );
                            },
                            background: Container(color: Colors.red),
                            child: TodoTile(
                              todo: todo,
                              onChanged: (_) => context.read<TodoBloc>().add(
                                ToggleTodo(todo.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              if (_input.text.trim().isEmpty) {
                return;
              }
              context.read<TodoBloc>().add(AddTodo(_input.text));
              _input.clear();
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}