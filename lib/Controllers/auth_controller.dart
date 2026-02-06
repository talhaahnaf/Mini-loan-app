import '../models/user_model.dart';
import '../data/fake_user_data.dart';
import '../data/current_user.dart';

class AuthController {
  User? login(String email, String password) {
    final user = FakeUserData.login(email, password);

    if (user != null) {
      CurrentUser.email = user.email; // ✅ start session
    }

    return user;
  }

  void logout() {
    CurrentUser.email = null; // ✅ end session ONLY
  }
}
