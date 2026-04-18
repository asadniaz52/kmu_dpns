import 'package:equatable/equatable.dart';
import '../../domain/entities/notebook_entity.dart';

abstract class NotebookEvent extends Equatable {
  const NotebookEvent();
  @override
  List<Object?> get props => [];
}

/// Load all notebooks for the current user
class NotebooksLoadRequested extends NotebookEvent {
  final String userId;
  const NotebooksLoadRequested(this.userId);
  @override
  List<Object?> get props => [userId];
}

/// Create a new notebook
class NotebookCreateRequested extends NotebookEvent {
  final String ownerId;
  final String title;
  final NotebookSubject subject;
  final String? description;
  const NotebookCreateRequested({
    required this.ownerId,
    required this.title,
    required this.subject,
    this.description,
  });
  @override
  List<Object?> get props => [ownerId, title, subject, description];
}

/// Update notebook title/description
class NotebookUpdateRequested extends NotebookEvent {
  final String notebookId;
  final String? title;
  final String? description;
  const NotebookUpdateRequested({
    required this.notebookId,
    this.title,
    this.description,
  });
  @override
  List<Object?> get props => [notebookId, title, description];
}

/// Delete a notebook
class NotebookDeleteRequested extends NotebookEvent {
  final String notebookId;
  const NotebookDeleteRequested(this.notebookId);
  @override
  List<Object?> get props => [notebookId];
}

/// Select a notebook to open
class NotebookSelected extends NotebookEvent {
  final NotebookEntity notebook;
  const NotebookSelected(this.notebook);
  @override
  List<Object?> get props => [notebook];
}

/// Filter notebooks by subject
class NotebookFilterChanged extends NotebookEvent {
  final NotebookSubject? subject; // null = all
  const NotebookFilterChanged(this.subject);
  @override
  List<Object?> get props => [subject];
}

/// Sort notebooks
class NotebookSortChanged extends NotebookEvent {
  final NotebookSort sort;
  const NotebookSortChanged(this.sort);
  @override
  List<Object?> get props => [sort];
}

enum NotebookSort { newest, oldest, alphabetical }
