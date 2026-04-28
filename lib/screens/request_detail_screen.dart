import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/leave_request.dart';
import '../models/exit_permit_request.dart';
import '../models/user.dart';
import '../models/user_role.dart';
import 'package:intl/intl.dart' as intl;
import '../utils/pdf_service.dart';
import '../utils/signature_dialog.dart';

class RequestDetailScreen extends StatelessWidget {
  final LeaveRequest? leaveRequest;
  final ExitPermitRequest? exitRequest;

  const RequestDetailScreen({super.key, this.leaveRequest, this.exitRequest});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser!;
    final settings = provider.companySettings;
    final isLeave = leaveRequest != null;
    final status = isLeave ? leaveRequest!.status : exitRequest!.status;
    final canApprove = _canUserApprove(user, status);
    final hasSigned = isLeave
        ? leaveRequest!.employeeSignature != null
        : exitRequest!.employeeSignature != null;
    final isOwner = isLeave
        ? leaveRequest!.employeeId == user.id
        : exitRequest!.employeeId == user.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(isLeave ? 'تفاصيل طلب الإجازة' : 'تفاصيل إذن الخروج'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () {
              if (isLeave) {
                PdfService.generateLeaveRequestPdf(leaveRequest!, settings);
              } else {
                PdfService.generateExitPermitPdf(exitRequest!, settings);
              }
            },
            tooltip: 'طباعة الطلب',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(context, provider, isOwner, hasSigned),
            const SizedBox(height: 24),
            const Text(
              'الحالة الحالية',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            _buildStatusTimeline(context),
            const SizedBox(height: 32),
            if (canApprove) _buildApprovalActions(context, user),
          ],
        ),
      ),
    );
  }

  bool _canUserApprove(User user, RequestStatus status) {
    if (user.role == UserRole.supervisor && status == RequestStatus.pending) {
      return true;
    }
    if (user.role == UserRole.admin &&
        status == RequestStatus.approvedBySupervisor) {
      return true;
    }
    return false;
  }

  Widget _buildInfoCard(
    BuildContext context,
    AppProvider provider,
    bool isOwner,
    bool hasSigned,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow(
              'الموظف',
              isLeave ? leaveRequest!.employeeName : exitRequest!.employeeName,
            ),
            const Divider(),
            if (isLeave) ...[
              _infoRow('النوع', leaveRequest!.type),
              _infoRow(
                'من',
                intl.DateFormat('yyyy-MM-dd').format(leaveRequest!.startDate),
              ),
              _infoRow(
                'إلى',
                intl.DateFormat('yyyy-MM-dd').format(leaveRequest!.endDate),
              ),
            ] else ...[
              _infoRow(
                'التاريخ',
                intl.DateFormat('yyyy-MM-dd').format(exitRequest!.date),
              ),
              _infoRow(
                'الوقت',
                '${exitRequest!.startTime} - ${exitRequest!.endTime}',
              ),
            ],
            const Divider(),
            const Text(
              'السبب:',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              isLeave ? leaveRequest!.reason : exitRequest!.reason,
              style: const TextStyle(fontSize: 16),
            ),
            if (isOwner && !hasSigned) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final signature = await showDialog<String>(
                      context: context,
                      builder: (context) => const SignatureDialog(),
                    );
                    if (signature != null) {
                      await provider.updateEmployeeSignature(
                        isLeave ? leaveRequest!.id : exitRequest!.id,
                        isLeave,
                        signature,
                      );
                    }
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('إضافة توقيعك'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStatusTimeline(BuildContext context) {
    final status = isLeave ? leaveRequest!.status : exitRequest!.status;
    final supComment = isLeave
        ? leaveRequest!.supervisorComment
        : exitRequest!.supervisorComment;
    final manComment = isLeave
        ? leaveRequest!.managerComment
        : exitRequest!.managerComment;

    return Column(
      children: [
        _statusStep(
          'تقديم الطلب',
          true,
          'تم التقديم في ${intl.DateFormat('yyyy-MM-dd HH:mm').format(isLeave ? leaveRequest!.createdAt : exitRequest!.createdAt)}',
        ),
        _statusStep(
          'موافقة المشرف',
          status == RequestStatus.approvedBySupervisor ||
              status == RequestStatus.approvedByManager,
          supComment ??
              (status == RequestStatus.rejected ? 'تم الرفض' : 'قيد المراجعة'),
        ),
        _statusStep(
          'الاعتماد النهائي',
          status == RequestStatus.approvedByManager,
          manComment ??
              (status == RequestStatus.approvedBySupervisor
                  ? 'بانتظار المدير'
                  : ''),
        ),
      ],
    );
  }

  Widget _statusStep(String title, bool isDone, String subtitle) {
    return Row(
      children: [
        Column(
          children: [
            Icon(
              isDone ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isDone ? Colors.green : Colors.grey,
            ),
            Container(width: 2, height: 30, color: Colors.grey.shade300),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDone ? Colors.black : Colors.grey,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildApprovalActions(BuildContext context, User user) {
    final commentController = TextEditingController();

    return Column(
      children: [
        TextField(
          controller: commentController,
          decoration: const InputDecoration(
            hintText: 'أضف ملاحظاتك هنا (اختياري)',
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () async {
                  final signature = await showDialog<String>(
                    context: context,
                    builder: (context) => const SignatureDialog(),
                  );
                  if (signature != null && context.mounted) {
                    _handleAction(
                      context,
                      true,
                      commentController.text,
                      signature: signature,
                    );
                  }
                },
                child: const Text('موافقة وتوقيع'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () =>
                    _handleAction(context, false, commentController.text),
                child: const Text('رفض'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _handleAction(
    BuildContext context,
    bool approved,
    String comment, {
    String? signature,
  }) async {
    final provider = context.read<AppProvider>();
    final user = provider.currentUser!;

    RequestStatus nextStatus;
    if (approved) {
      nextStatus = user.role == UserRole.supervisor
          ? RequestStatus.approvedBySupervisor
          : RequestStatus.approvedByManager;
    } else {
      nextStatus = RequestStatus.rejected;
    }

    if (isLeave) {
      await provider.updateLeaveStatus(
        leaveRequest!.id,
        nextStatus,
        comment: comment,
        signature: signature,
      );
    } else {
      await provider.updateExitStatus(
        exitRequest!.id,
        nextStatus,
        comment: comment,
        signature: signature,
      );
    }

    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(approved ? 'تمت الموافقة' : 'تم الرفض')),
      );
    }
  }

  bool get isLeave => leaveRequest != null;
}
