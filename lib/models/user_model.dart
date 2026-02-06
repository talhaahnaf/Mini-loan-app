class User {
  final String email;
  final String password;
  final String name; // optional, for display in Home screen

  User({
    required this.email,
    required this.password,
    required this.name,
  });
}
