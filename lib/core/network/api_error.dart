import 'package:dio/dio.dart';

/// Turns a failed request into a sentence that can be shown to the user.
String apiErrorMessage(Object error) {
  if (error is! DioException) return 'Something went wrong.';

  final response = error.response;
  if (response == null) {
    return "Can't reach the server. Check your connection.";
  }
  switch (response.statusCode) {
    case 401:
      return 'Your session ended. Sign in again.';
    case 403:
      return "You can't change someone else's content.";
    case 404:
      return 'That no longer exists.';
    case 429:
      return 'Too many requests. Wait a moment.';
  }

  // Laravel validation errors: {message, errors: {field: [..]}}.
  final data = response.data;
  if (response.statusCode == 422 && data is Map && data['message'] is String) {
    return data['message'] as String;
  }
  return 'Something went wrong.';
}
