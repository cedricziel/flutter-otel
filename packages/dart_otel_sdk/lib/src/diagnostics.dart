/// Reports an internal SDK failure in a way that also works on Flutter web,
/// where `stderr` throws [UnsupportedError].
void reportDiagnostic(String message) {
  // ignore: avoid_print
  print(message);
}
