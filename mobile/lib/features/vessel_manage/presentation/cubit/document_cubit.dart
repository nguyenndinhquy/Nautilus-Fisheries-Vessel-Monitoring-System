import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/document_repository.dart';
import '../../data/models/document_model.dart';
import 'document_state.dart';

class DocumentCubit extends Cubit<DocumentState> {
  final DocumentRepository repository;
  List<DocumentModel> _currentDocuments = [];

  DocumentCubit({required this.repository}) : super(DocumentInitial());

  Future<void> loadDocuments(String vesselId, {bool useMock = false}) async {
    emit(DocumentLoading());
    try {
      final documents = useMock
          ? await repository.getMockDocuments(vesselId)
          : await repository.getDocuments(vesselId);
      _currentDocuments = documents;
      emit(DocumentLoaded(documents: documents));
    } catch (e) {
      emit(DocumentError(message: e.toString()));
    }
  }

  Future<void> addDocument(
    String vesselId,
    DocumentModel document,
    File? file, {
    bool useMock = false,
  }) async {
    emit(DocumentAdding());
    try {
      final newDocument = useMock
          ? await repository.addMockDocument(vesselId, document, file)
          : await repository.addDocument(vesselId, document, file);
      
      // Add to current list
      _currentDocuments = [newDocument, ..._currentDocuments];
      emit(DocumentAdded(
        document: newDocument,
        documents: _currentDocuments,
      ));
    } catch (e) {
      emit(DocumentError(message: e.toString()));
    }
  }
}
