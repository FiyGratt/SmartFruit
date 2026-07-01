enum UserRole {
  consumer('consumer', 'Consumer'),
  researcher('researcher', 'Researcher'),
  labAssistant('lab_assistant', 'Lab assistant'),
  inspector('inspector', 'Inspector'),
  admin('admin', 'Admin');

  const UserRole(this.value, this.label);

  final String value;
  final String label;

  static UserRole fromValue(String? value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.consumer,
    );
  }
}
