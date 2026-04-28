import 'leave_request.dart';

class ExitPermitRequest {
  final String id;
  final String employeeId;
  final String employeeName;
  final String branchId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String reason;
  RequestStatus status;
  String? supervisorComment;
  String? managerComment;
  String? employeeSignature; // Base64
  String? supervisorSignature; // Base64
  String? managerSignature; // Base64
  final DateTime createdAt;

  ExitPermitRequest({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.branchId,
    required this.date,
    required this.startTime,
    required this.endTime,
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
    'date': date.toIso8601String(),
    'startTime': startTime,
    'endTime': endTime,
    'reason': reason,
    'status': status.index,
    'supervisorComment': supervisorComment,
    'managerComment': managerComment,
    'employeeSignature': employeeSignature,
    'supervisorSignature': supervisorSignature,
    'managerSignature': managerSignature,
    'createdAt': createdAt.toIso8601String(),
  };

  factory ExitPermitRequest.fromJson(Map<String, dynamic> json) =>
      ExitPermitRequest(
        id: json['id'],
        employeeId: json['employeeId'],
        employeeName: json['employeeName'],
        branchId: json['branchId'],
        date: DateTime.parse(json['date']),
        startTime: json['startTime'],
        endTime: json['endTime'],
        reason: json['reason'],
        status: RequestStatus.values[json['status']],
        supervisorComment: json['supervisorComment'],
        managerComment: json['managerComment'],
        employeeSignature: json['employeeSignature'],
        supervisorSignature: json['supervisorSignature'],
        managerSignature: json['managerSignature'],
        createdAt: DateTime.parse(json['createdAt']),
      );

  factory ExitPermitRequest.fromFirestore(
    Map<String, dynamic> json,
    String id,
  ) => ExitPermitRequest(
    id: id,
    employeeId: json['employeeId'],
    employeeName: json['employeeName'],
    branchId: json['branchId'],
    date: DateTime.parse(json['date']),
    startTime: json['startTime'],
    endTime: json['endTime'],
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
