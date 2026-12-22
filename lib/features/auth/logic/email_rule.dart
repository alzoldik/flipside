final _address = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s.]{2,}$');

/// What is wrong with [email], or null when it can be used.
String? emailError(String email) {
  if (email.isEmpty) return 'Enter your email';
  if (!_address.hasMatch(email)) {
    return 'Enter a full email, like you@example.com';
  }
  return null;
}
