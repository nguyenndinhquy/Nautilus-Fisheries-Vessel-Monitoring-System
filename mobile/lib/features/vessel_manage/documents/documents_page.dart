import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/document_repository.dart';
import '../presentation/cubit/document_cubit.dart';
import '../presentation/cubit/document_state.dart';
import '../data/models/document_model.dart';
import 'widgets/add_document_dialog.dart';

import '../../../core/config/app_config.dart';
import '../../../core/services/token_service.dart';

class VesselDocumentsPage extends StatelessWidget {
  final String vesselId;

  const VesselDocumentsPage({super.key, required this.vesselId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DocumentCubit(
        repository: DocumentRepository(
          baseUrl: AppConfig.baseUrl,
          tokenService: TokenService(),
        ),
      )..loadDocuments(vesselId),
      child: _VesselDocumentsView(vesselId: vesselId),
    );
  }
}

class _VesselDocumentsView extends StatelessWidget {
  final String vesselId;

  const _VesselDocumentsView({required this.vesselId});

  Color _getStatusColor(DocumentModel doc) {
    if (doc.isPending) return const Color(0xFFF59E0B);
    if (doc.isRejected) return const Color(0xFFEF4444);
    if (doc.isExpired) return const Color(0xFFEF4444);
    if (doc.isExpiringSoon) return const Color(0xFFF59E0B);
    return const Color(0xFF10B981);
  }

  String _getStatusText(DocumentModel doc) {
    if (doc.isPending) return 'Chờ duyệt';
    if (doc.isRejected) return 'Từ chối';
    return doc.expiryStatusText;
  }

  void _showAddDocumentDialog(BuildContext context) async {
    final result = await showDialog(
      context: context,
      builder: (dialogContext) => const AddDocumentDialog(),
    );

    if (result != null && context.mounted) {
      context.read<DocumentCubit>().addDocument(
        vesselId,
        result['document'],
        result['file'],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Giấy phép',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocConsumer<DocumentCubit, DocumentState>(
        listener: (context, state) {
          if (state is DocumentAdded) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Đã gửi giấy phép, đang chờ duyệt'),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          } else if (state is DocumentError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is DocumentLoading || state is DocumentAdding) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF5A8DEE),
                strokeWidth: 2.5,
              ),
            );
          }

          if (state is DocumentError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF718096),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () {
                        context.read<DocumentCubit>().loadDocuments(vesselId);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF5A8DEE),
                        side: const BorderSide(color: Color(0xFF5A8DEE)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            );
          }

          final documents = state is DocumentLoaded
              ? state.documents
              : (state is DocumentAdded ? state.documents : <DocumentModel>[]);

          if (documents.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 64,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có giấy phép',
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade400),
                  ),
                ],
              ),
            );
          }

          // Separate pending and approved documents
          final pendingDocs = documents.where((d) => d.isPending).toList();
          final otherDocs = documents.where((d) => !d.isPending).toList();

          return ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              // Pending Section
              if (pendingDocs.isNotEmpty) ...[
                const Text(
                  'Chờ duyệt',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF718096),
                  ),
                ),
                const SizedBox(height: 12),
                ...pendingDocs.map(
                  (doc) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildDocumentCard(doc),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Approved/Other Section
              if (otherDocs.isNotEmpty) ...[
                if (pendingDocs.isNotEmpty)
                  const Text(
                    'Đã phê duyệt',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF718096),
                    ),
                  ),
                if (pendingDocs.isNotEmpty) const SizedBox(height: 12),
                ...otherDocs.map(
                  (doc) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildDocumentCard(doc),
                  ),
                ),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDocumentDialog(context),
        backgroundColor: const Color(0xFF5A8DEE),
        elevation: 2,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildDocumentCard(DocumentModel doc) {
    final statusColor = _getStatusColor(doc);
    final statusText = _getStatusText(doc);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: doc.isPending
              ? const Color(0xFFFEF3C7)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: doc.isPending ? Colors.white : const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.description_outlined,
              color: statusColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        doc.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                    ),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  doc.type,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF718096),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: Color(0xFF718096),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Hết hạn: ${doc.expiryDate.day}/${doc.expiryDate.month}/${doc.expiryDate.year}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF718096),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                if (doc.fileUrl != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        doc.fileType == 'pdf'
                            ? Icons.picture_as_pdf_outlined
                            : Icons.image_outlined,
                        size: 14,
                        color: const Color(0xFF5A8DEE),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        doc.fileType == 'pdf' ? 'PDF đính kèm' : 'Ảnh đính kèm',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF5A8DEE),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
