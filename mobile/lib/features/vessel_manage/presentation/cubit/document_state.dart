import 'package:equatable/equatable.dart';
import '../../data/models/document_model.dart';

abstract class DocumentState extends Equatable {
  const DocumentState();

  @override
  List<Object?> get props => [];
}

class DocumentInitial extends DocumentState {}

class DocumentLoading extends DocumentState {}

class DocumentLoaded extends DocumentState {
  final List<DocumentModel> documents;

  const DocumentLoaded({required this.documents});

  @override
  List<Object?> get props => [documents];
}

class DocumentAdding extends DocumentState {}

class DocumentAdded extends DocumentState {
  final DocumentModel document;
  final List<DocumentModel> documents;

  const DocumentAdded({
    required this.document,
    required this.documents,
  });

  @override
  List<Object?> get props => [document, documents];
}

class DocumentError extends DocumentState {
  final String message;

  const DocumentError({required this.message});

  @override
  List<Object?> get props => [message];
}
