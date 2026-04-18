import 'package:equatable/equatable.dart';
import '../../domain/entities/notebook_entity.dart';
import 'notebook_event.dart';

abstract class NotebookState extends Equatable {
  const NotebookState();
  @override
  List<Object?> get props => [];
}

class NotebookInitial extends NotebookState {
  const NotebookInitial();
}

class NotebookLoading extends NotebookState {
  const NotebookLoading();
}

class NotebooksLoaded extends NotebookState {
  final List<NotebookEntity> allNotebooks;
  final NotebookSubject? activeFilter;
  final NotebookSort activeSort;
  final NotebookEntity? selectedNotebook;

  const NotebooksLoaded({
    required this.allNotebooks,
    this.activeFilter,
    this.activeSort = NotebookSort.newest,
    this.selectedNotebook,
  });

  List<NotebookEntity> get filteredNotebooks {
    var list = activeFilter == null
        ? allNotebooks
        : allNotebooks.where((n) => n.subject == activeFilter).toList();

    switch (activeSort) {
      case NotebookSort.newest:
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case NotebookSort.oldest:
        list.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
        break;
      case NotebookSort.alphabetical:
        list.sort((a, b) => a.title.compareTo(b.title));
        break;
    }
    return list;
  }

  int get anatomyCount =>
      allNotebooks.where((n) => n.subject == NotebookSubject.anatomy).length;
  int get physiologyCount =>
      allNotebooks.where((n) => n.subject == NotebookSubject.physiology).length;
  int get microbiologyCount =>
      allNotebooks.where((n) => n.subject == NotebookSubject.microbiology).length;
  int get draftCount =>
      allNotebooks.where((n) => n.status == NotebookStatus.draft).length;
  int get submittedCount =>
      allNotebooks.where((n) => n.status == NotebookStatus.submitted).length;
  int get gradedCount =>
      allNotebooks.where((n) => n.status == NotebookStatus.graded).length;

  NotebooksLoaded copyWith({
    List<NotebookEntity>? allNotebooks,
    NotebookSubject? activeFilter,
    bool clearFilter = false,
    NotebookSort? activeSort,
    NotebookEntity? selectedNotebook,
  }) {
    return NotebooksLoaded(
      allNotebooks: allNotebooks ?? this.allNotebooks,
      activeFilter: clearFilter ? null : (activeFilter ?? this.activeFilter),
      activeSort: activeSort ?? this.activeSort,
      selectedNotebook: selectedNotebook ?? this.selectedNotebook,
    );
  }

  @override
  List<Object?> get props =>
      [allNotebooks, activeFilter, activeSort, selectedNotebook];
}

class NotebookCreating extends NotebookState {
  const NotebookCreating();
}

class NotebookError extends NotebookState {
  final String message;
  const NotebookError(this.message);
  @override
  List<Object?> get props => [message];
}
