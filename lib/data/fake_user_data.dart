import '../models/user_model.dart';

class FakeUserData {
  static final List<User> users = [
    User(
      email: 'user1@example.com',
      password: '1234',
      name: 'User One',
    ),
    User(
      email: 'user2@example.com',
      password: '1234',
      name: 'User Two',
    ),
  ];

  static User? login(String email, String password) {
    try {
      return users.firstWhere((User u) {
        return u.email == email && u.password == password;
      });
    } catch (e) {
      return null;
    }
  }
}
