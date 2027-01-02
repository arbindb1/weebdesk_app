import 'package:dio/dio.dart';

/// Turns a failed request into a sentence that can be shown to the user.
String apiErrorMessage(Object error) {
  if (error is! DioException) return 'Something went wrong.';

  final response = error.response;
  if (response == null) {
    return "Can't reach the server. Check your connection.";
  }
  final data = response.data;
  final message = data is Map && data['message'] is String
      ? data['message'] as String
      : '';
  switch (response.statusCode) {
    case 401:
      return 'Your session ended. Sign in again.';
    // Game rules answer with a sentence of their own ("This room is full.").
    // Laravel's stock policy text has none worth showing.
    case 403:
      return message.isEmpty || message == 'This action is unauthorized.'
          ? "You can't change someone else's content."
          : message;
    case 409 when message.isNotEmpty:
      return message;
    case 404:
      return 'That no longer exists.';
    case 429:
      return 'Too many requests. Wait a moment.';
  }

  // Laravel validation errors: {message, errors: {field: [..]}}.
  if (response.statusCode == 422 && message.isNotEmpty) return message;
  return 'Something went wrong.';
}
