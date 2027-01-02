import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'app_exception.dart';
import '../network/api_exception.dart';

class ApiErrorHandler {
  const ApiErrorHandler._();

  static AppException handle(Object error) {
    if (error is AppException) {
      return error;
    }

    if (error is ApiException) {
      final message = error.message.trim();

      return AppException(
        message: message.isNotEmpty
            ? message
            : _messageFromStatusCode(error.statusCode),
        statusCode: error.statusCode,
        errors: error.errors,
      );
    }

    if (error is HandshakeException) {
      return const AppException(message: 'تعذر إنشاء اتصال آمن بالخادم.');
    }

    if (error is SocketException || error is http.ClientException) {
      return const AppException(
        message: 'تعذر الاتصال بالإنترنت. تحقق من اتصالك وحاول مجدداً.',
      );
    }

    if (error is TimeoutException) {
      return const AppException(message: 'انتهت مهلة الاتصال. حاول مرة أخرى.');
    }

    if (error is FormatException) {
      return const AppException(
        message: 'تعذر قراءة البيانات القادمة من الخادم.',
      );
    }

    return const AppException(
      message: 'حدث خطأ غير متوقع. يرجى المحاولة مجدداً.',
    );
  }

  static String _messageFromStatusCode(int? statusCode) {
    switch (statusCode) {
      case 401:
        return 'يرجى تسجيل الدخول للمتابعة.';

      case 403:
        return 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';

      case 404:
        return 'البيانات المطلوبة غير موجودة.';

      case 422:
        return 'يرجى التأكد من البيانات المدخلة.';

      case 429:
        return 'عدد الطلبات كبير. حاول بعد قليل.';

      case 500:
      case 502:
      case 503:
      case 504:
        return 'حدث خطأ في الخادم. حاول لاحقاً.';

      default:
        return 'تعذر تنفيذ الطلب. يرجى المحاولة مجدداً.';
    }
  }
}
