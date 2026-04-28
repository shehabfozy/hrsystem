enum RequestStatus {
  pending,
  approvedBySupervisor,
  approvedByManager,
  rejected,
}

extension RequestStatusExtension on RequestStatus {
  String get nameArabic {
    switch (this) {
      case RequestStatus.pending:
        return 'قيد الانتظار';
      case RequestStatus.approvedBySupervisor:
        return 'موافق عليه من المشرف';
      case RequestStatus.approvedByManager:
        return 'مقبول نهائياً';
      case RequestStatus.rejected:
        return 'مرفوض';
    }
  }
}

class LeaveRequest {
  final String id;
  final String employeeId;
  final String employeeName;
  final String branchId;
  final DateTime startDate;
  final DateTime endDate;
  final String type; // e.g., Annual, Sick, Emergency
  final String reason;
  RequestStatus status;
  String? supervisorComment;
  String? managerComment;
  String? employeeSignature; // Base64
  String? supervisorSignature; // Base64
  String? managerSignature; // Base64
  final DateTime createdAt;

  LeaveRequest({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.branchId,
    required this.startDate,
    required this.endDate,
    required this.type,
    required this.reason,
    this.status = RequestStatus.pending,
    this.supervisorComment,
    this.managerComment,
    this.employeeSignature,
    this.supervisorSignature,
    this.managerSignature,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'employeeId': employeeId,
    'employeeName': employeeName,
    'branchId': branchId,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'type': type,
    'reason': reason,
    'status': status.index,
    'supervisorComment': supervisorComment,
    'managerComment': managerComment,
    'employeeSignature': employeeSignature,
    'supervisorSignature': supervisorSignature,
    'managerSignature': managerSignature,
    'createdAt': createdAt.toIso8601String(),
  };

  factory LeaveRequest.fromJson(Map<String, dynamic> json) => LeaveRequest(
    id: json['id'],
    employeeId: json['employeeId'],
    employeeName: json['employeeName'],
    branchId: json['branchId'],
    startDate: DateTime.parse(json['startDate']),
    endDate: DateTime.parse(json['endDate']),
    type: json['type'],
    reason: json['reason'],
    status: RequestStatus.values[json['status']],
    supervisorComment: json['supervisorComment'],
    managerComment: json['managerComment'],
    employeeSignature: json['employeeSignature'],
    supervisorSignature: json['supervisorSignature'],
    managerSignature: json['managerSignature'],
    createdAt: DateTime.parse(json['createdAt']),
  );

  factory LeaveRequest.fromFirestore(Map<String, dynamic> json, String id) =>
      LeaveRequest(
        id: id,
        employeeId: json['employeeId'],
        employeeName: json['employeeName'],
        branchId: json['branchId'],
        startDate: DateTime.parse(json['startDate']),
        endDate: DateTime.parse(json['endDate']),
        type: json['type'],
        reason: json['reason'],
        status: RequestStatus.values[json['status']],
        supervisorComment: json['supervisorComment'],
        managerComment: json['managerComment'],
        employeeSignature: json['employeeSignature'],
        supervisorSignature: json['supervisorSignature'],
        managerSignature: json['managerSignature'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}
