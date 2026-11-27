import 'package:flutter_bloc/flutter_bloc.dart';

import '../../api/todo_api.dart';
import '../../models/todo.dart';
import 'todo_state.dart';

class TodoCubit extends Cubit<TodoState> {
  TodoCubit() : super(const TodoState());

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    try {
      final todos = await fetchTodos();
      emit(TodoState(todos: todos));
    } catch (_) {
      emit(state.copyWith(loading: false));
    }
  }

  void add(String title) {
    var nextId = 1;
    for (final t in state.todos) {
      if (t.id >= nextId) {
        nextId = t.id + 1;
      }
    }
    final todo = Todo(userId: 1, id: nextId, title: title, completed: false);
    emit(state.copyWith(todos: [...state.todos, todo]));
  }

  void toggle(int id) {
    emit(
      state.copyWith(
        todos: state.todos
            .map((t) => t.id == id ? t.copyWith(completed: !t.completed) : t)
            .toList(),
      ),
    );
  }

  void remove(int id) {
    emit(state.copyWith(todos: state.todos.where((t) => t.id != id).toList()));
  }
}