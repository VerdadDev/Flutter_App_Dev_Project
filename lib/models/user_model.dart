/// Lightweight value object for displaying user information in the UI.
///
/// Auth state is managed by [AuthProvider] which wraps [FirebaseAuth]. This
/// model is used only where a plain data transfer object is more convenient
/// than passing the full provider (e.g. passing user info into a stateless
/// widget that doesn't need to observe changes).
class UserModel {
  final String name;
  final String email;

  UserModel({required this.name, required this.email});
}
