/// A collection of common validator functions.

/// Checks if the given string is a valid variable name according to the
/// rules of the math expression parser.
///
/// A valid name must start with a letter (a-z, A-Z) or an underscore (_)
/// and can only be followed by letters, numbers, or underscores.
bool isValidVariableName(String name) {
  if (name.trim().isEmpty) {
    return false;
  }
  final validNameRegex = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$');
  return validNameRegex.hasMatch(name);
}
