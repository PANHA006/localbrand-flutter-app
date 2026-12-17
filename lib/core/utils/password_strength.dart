/// គណនាកម្រិតសុវត្ថិភាពពាក្យសម្ងាត់ពី 0 ដល់ 4។
int calculatePasswordStrength(String password, {int minLength = 6}) {
  if (password.isEmpty) return 0;
  var score = 0;
  if (password.length >= minLength) score++;
  if (password.length >= 8 && RegExp(r'[A-Z]').hasMatch(password)) score++;
  if (RegExp(r'[0-9]').hasMatch(password)) score++;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
  return score.clamp(1, 4);
}
