import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/todo.dart';
import '../todo_repository.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  TodoBloc(this._repo) : super(const TodoState()) {
    on<LoadTodos>(_onLoad);
    on<AddTodo>(_onAdd);
    on<ToggleTodo>(_onToggle);
    on<RemoveTodo>(_onRemove);
  }

  final TodoRepository _repo;

  Future<void> _onLoad(LoadTodos event, Emitter<TodoState> emit) async {
    emit(state.copyWith(loading: true));
    try {
      final todos = await _repo.fetchTodos();
      emit(TodoState(todos: todos));
    } catch (_) {
      emit(state.copyWith(loading: false));
    }
  }

  void _onAdd(AddTodo event, Emitter<TodoState> emit) {
    var nextId = 1;
    for (final t in state.todos) {
      if (t.id >= nextId) {
        nextId = t.id + 1;
      }
    }
    final todo = Todo(
      userId: 1,
      id: nextId,
      title: event.title,
      completed: false,
    );
    emit(state.copyWith(todos: [...state.todos, todo]));
  }

  void _onToggle(ToggleTodo event, Emitter<TodoState> emit) {
    emit(
      state.copyWith(
        todos: state.todos
            .map(
              (t) => t.id == event.id ? t.copyWith(completed: !t.completed) : t,
            )
            .toList(),
      ),
    );
  }

  void _onRemove(RemoveTodo event, Emitter<TodoState> emit) {
    emit(
      state.copyWith(todos: state.todos.where((t) => t.id != event.id).toList()),
    );
  }
}