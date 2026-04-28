enum UserRole { admin, supervisor, employee }

extension UserRoleExtension on UserRole {
  String get nameArabic {
    switch (this) {
      case UserRole.admin:
        return 'مدير';
      case UserRole.supervisor:
        return 'مشرف';
      case UserRole.employee:
        return 'موظف';
    }
  }
}
