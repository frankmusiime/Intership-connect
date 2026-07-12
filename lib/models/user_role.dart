enum UserRole { student, founder, admin;
  String get value => name;
  static UserRole fromString(String? s) =>
      UserRole.values.firstWhere((e) => e.value == s, orElse: () => UserRole.student);
}
