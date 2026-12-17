/// កំហុសពី API ជាមួយព័ត៌មានគ្រប់គ្រាន់ដើម្បីឲ្យ UI សម្រេចបានត្រឹមត្រូវ។
///
/// មិនផ្ទុកអត្ថបទសម្រាប់អ្នកប្រើទេ (ព្រោះ app មាន ២ ភាសា)។
/// UI ត្រូវ map តាម getter ទាំងនេះទៅ AppStrings។
class ApiException implements Exception {
  /// សារពី backend (field `error`) ឬសារ network។
  final String message;

  /// HTTP status code; `null` បើគ្មាន response (network error)។
  final int? statusCode;

  /// ពិតបើមិនអាចទាក់ទង server បាន (DNS/TLS/timeout/offline)។
  final bool isNetworkError;

  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isValidationError => statusCode == 400;
  bool get isConflict => statusCode == 409;

  /// 503 = MongoDB មិនភ្ជាប់ (backend ត្រឡប់ `Database not connected`)។
  bool get isDbDown => statusCode == 503;

  /// ពិតបើការព្យាយាមម្តងទៀតអាចជួយបាន។
  bool get canRetry => isNetworkError || isDbDown || ((statusCode ?? 0) >= 500);

  @override
  String toString() => message;
}
