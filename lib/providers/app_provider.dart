import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/branch.dart';
import '../models/user_role.dart';
import '../models/leave_request.dart';
import '../models/exit_permit_request.dart';
import '../models/company_settings.dart';

class AppProvider with ChangeNotifier {
  final _auth = auth.FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  List<User> _users = [];
  List<Branch> _branches = [];
  List<LeaveRequest> _leaveRequests = [];
  List<ExitPermitRequest> _exitPermitRequests = [];
  User? _currentUser;
  CompanySettings? _companySettings;

  List<User> get users => _users;
  List<Branch> get branches => _branches;
  List<LeaveRequest> get leaveRequests => _leaveRequests;
  List<ExitPermitRequest> get exitPermitRequests => _exitPermitRequests;
  User? get currentUser => _currentUser;
  CompanySettings? get companySettings => _companySettings;

  AppProvider() {
    _init();
  }

  Future<void> _init() async {
    _auth.authStateChanges().listen((auth.User? firebaseUser) async {
      try {
        if (firebaseUser != null) {
          print("User logged in: ${firebaseUser.uid}");
          final userDoc = await _db
              .collection('users')
              .doc(firebaseUser.uid)
              .get();
          if (userDoc.exists) {
            _currentUser = User.fromFirestore(userDoc.data()!, userDoc.id);
            print("User profile found: ${_currentUser?.name}");
          } else {
            print(
              "User profile NOT found in Firestore for UID: ${firebaseUser.uid}",
            );
            _currentUser = null;
          }
        } else {
          _currentUser = null;
        }
      } catch (e) {
        print("Error loading user profile: $e");
        _currentUser = null;
      }
      notifyListeners();
    });

    _db.collection('branches').snapshots().listen((snapshot) {
      _branches = snapshot.docs
          .map((doc) => Branch.fromFirestore(doc.data(), doc.id))
          .toList();
      notifyListeners();
    });

    _db.collection('users').snapshots().listen((snapshot) {
      _users = snapshot.docs
          .map((doc) => User.fromFirestore(doc.data(), doc.id))
          .toList();
      notifyListeners();
    });

    _db.collection('leaveRequests').snapshots().listen((snapshot) {
      _leaveRequests = snapshot.docs
          .map((doc) => LeaveRequest.fromFirestore(doc.data(), doc.id))
          .toList();
      notifyListeners();
    });

    _db.collection('exitPermitRequests').snapshots().listen((snapshot) {
      _exitPermitRequests = snapshot.docs
          .map((doc) => ExitPermitRequest.fromFirestore(doc.data(), doc.id))
          .toList();
      notifyListeners();
    });

    _db.collection('settings').doc('company').snapshots().listen((snapshot) {
      if (snapshot.exists) {
        _companySettings = CompanySettings.fromJson(snapshot.data()!);
        notifyListeners();
      }
    });
  }

  Future<bool> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  // Request Management
  Future<void> addLeaveRequest(LeaveRequest request) async {
    await _db.collection('leaveRequests').add(request.toJson());
  }

  Future<void> addExitPermitRequest(ExitPermitRequest request) async {
    await _db.collection('exitPermitRequests').add(request.toJson());
  }

  Future<void> updateLeaveStatus(
    String requestId,
    RequestStatus status, {
    String? comment,
    String? signature,
  }) async {
    final Map<String, dynamic> data = {'status': status.index};
    if (_currentUser?.role == UserRole.supervisor) {
      data['supervisorComment'] = comment ?? '';
      if (signature != null) data['supervisorSignature'] = signature;
    } else if (_currentUser?.role == UserRole.admin) {
      data['managerComment'] = comment ?? '';
      if (signature != null) data['managerSignature'] = signature;
    }
    await _db.collection('leaveRequests').doc(requestId).update(data);
  }

  Future<void> updateExitStatus(
    String requestId,
    RequestStatus status, {
    String? comment,
    String? signature,
  }) async {
    final Map<String, dynamic> data = {'status': status.index};
    if (_currentUser?.role == UserRole.supervisor) {
      data['supervisorComment'] = comment ?? '';
      if (signature != null) data['supervisorSignature'] = signature;
    } else if (_currentUser?.role == UserRole.admin) {
      data['managerComment'] = comment ?? '';
      if (signature != null) data['managerSignature'] = signature;
    }
    await _db.collection('exitPermitRequests').doc(requestId).update(data);
  }

  // User & Branch Management
  Future<void> addUser(User user, String password) async {
    await _db.collection('users').doc(user.id).set(user.toJson());
  }

  Future<void> updateUser(User user) async {
    await _db.collection('users').doc(user.id).update(user.toJson());
  }

  Future<void> addBranch(Branch branch) async {
    await _db.collection('branches').add(branch.toJson());
  }

  Future<void> updateBranch(Branch branch) async {
    await _db.collection('branches').doc(branch.id).update(branch.toJson());
  }

  Future<void> updateCompanySettings(CompanySettings settings) async {
    await _db.collection('settings').doc('company').set(settings.toJson());
  }

  Future<void> updateEmployeeSignature(
    String requestId,
    bool isLeave,
    String signature,
  ) async {
    final collection = isLeave ? 'leaveRequests' : 'exitPermitRequests';
    await _db.collection(collection).doc(requestId).update({
      'employeeSignature': signature,
    });
  }

  List<LeaveRequest> getFilteredLeaves() {
    if (_currentUser == null) return [];
    if (_currentUser!.role == UserRole.admin) return _leaveRequests;
    if (_currentUser!.role == UserRole.supervisor) {
      return _leaveRequests
          .where((r) => r.branchId == _currentUser!.branchId)
          .toList();
    }
    return _leaveRequests
        .where((r) => r.employeeId == _currentUser!.id)
        .toList();
  }

  List<ExitPermitRequest> getFilteredExits() {
    if (_currentUser == null) return [];
    if (_currentUser!.role == UserRole.admin) return _exitPermitRequests;
    if (_currentUser!.role == UserRole.supervisor) {
      return _exitPermitRequests
          .where((r) => r.branchId == _currentUser!.branchId)
          .toList();
    }
    return _exitPermitRequests
        .where((r) => r.employeeId == _currentUser!.id)
        .toList();
  }
}
