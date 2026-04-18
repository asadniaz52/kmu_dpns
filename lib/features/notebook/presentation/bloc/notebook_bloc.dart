import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/notebook_entity.dart';
import '../../domain/repositories/notebook_repository.dart';
import 'notebook_event.dart';
import 'notebook_state.dart';

class NotebookBloc extends Bloc<NotebookEvent, NotebookState> {
  final _uuid = const Uuid();
  final NotebookRepository repository;

  NotebookBloc({required this.repository}) : super(const NotebookInitial()) {
    on<NotebooksLoadRequested>(_onLoad);
    on<NotebookCreateRequested>(_onCreate);
    on<NotebookUpdateRequested>(_onUpdate);
    on<NotebookDeleteRequested>(_onDelete);
    on<NotebookSelected>(_onSelected);
    on<NotebookFilterChanged>(_onFilterChanged);
    on<NotebookSortChanged>(_onSortChanged);
  }

  void _onLoad(NotebooksLoadRequested event, Emitter<NotebookState> emit) async {
    emit(const NotebookLoading());
    try {
      final notebooks = await repository.getNotebooks(event.userId);
      emit(NotebooksLoaded(allNotebooks: notebooks));
    } catch (_) {
      emit(const NotebookError('Failed to load notebooks.'));
    }
  }

  void _onCreate(NotebookCreateRequested event, Emitter<NotebookState> emit) async {
    final current = state is NotebooksLoaded ? (state as NotebooksLoaded) : null;
    emit(const NotebookCreating());

    final newNotebook = NotebookEntity(
      id: _uuid.v4(),
      ownerId: event.ownerId,
      title: event.title,
      subject: event.subject,
      description: event.description,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      await repository.saveNotebook(newNotebook);
      final updatedList = [newNotebook, ...(current?.allNotebooks ?? <NotebookEntity>[])];
      emit(NotebooksLoaded(
        allNotebooks: updatedList,
        activeFilter: current?.activeFilter,
        activeSort: current?.activeSort ?? NotebookSort.newest,
        selectedNotebook: newNotebook,
      ));
    } catch (_) {
      emit(const NotebookError('Failed to create notebook.'));
    }
  }

  void _onUpdate(NotebookUpdateRequested event, Emitter<NotebookState> emit) async {
    if (state is! NotebooksLoaded) return;
    final current = state as NotebooksLoaded;
    final notebook = current.allNotebooks.firstWhere((n) => n.id == event.notebookId);
    
    final updatedNotebook = notebook.copyWith(
      title: event.title ?? notebook.title,
      description: event.description ?? notebook.description,
      updatedAt: DateTime.now(),
    );

    try {
      await repository.saveNotebook(updatedNotebook);
      final updatedList = current.allNotebooks.map((n) {
        return n.id == event.notebookId ? updatedNotebook : n;
      }).toList();
      emit(current.copyWith(allNotebooks: updatedList));
    } catch (_) {
      // Handle error gracefully
    }
  }

  void _onDelete(NotebookDeleteRequested event, Emitter<NotebookState> emit) async {
    // Delete from repository if implemented, otherwise just locally for now
    if (state is! NotebooksLoaded) return;
    final current = state as NotebooksLoaded;
    final updatedList = current.allNotebooks.where((n) => n.id != event.notebookId).toList();
    emit(current.copyWith(allNotebooks: updatedList));
  }

  void _onSelected(NotebookSelected event, Emitter<NotebookState> emit) {
    if (state is! NotebooksLoaded) return;
    final current = state as NotebooksLoaded;
    emit(current.copyWith(selectedNotebook: event.notebook));
  }

  void _onFilterChanged(NotebookFilterChanged event, Emitter<NotebookState> emit) {
    if (state is! NotebooksLoaded) return;
    final current = state as NotebooksLoaded;
    emit(event.subject == null
        ? current.copyWith(clearFilter: true)
        : current.copyWith(activeFilter: event.subject));
  }

  void _onSortChanged(NotebookSortChanged event, Emitter<NotebookState> emit) {
    if (state is! NotebooksLoaded) return;
    final current = state as NotebooksLoaded;
    emit(current.copyWith(activeSort: event.sort));
  }
}
