import 'package:dio/dio.dart';

class ApiErrorHandler {
  static String handle(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'انتهت مهلة الاتصال بالسيرفر. يرجى التحقق من الاتصال بالإنترنت أو المحاولة مجدداً.';
        case DioExceptionType.sendTimeout:
          return 'انتهت مهلة إرسال البيانات إلى السيرفر.';
        case DioExceptionType.receiveTimeout:
          return 'انتهت مهلة استقبال البيانات من السيرفر.';
        case DioExceptionType.badResponse:
          return _parseProblemDetails(error.response);
        case DioExceptionType.cancel:
          return 'تم إلغاء الطلب.';
        case DioExceptionType.connectionError:
          return 'تعذر الاتصال بالسيرفر. يرجى التأكد من تشغيل الإنترنت أو صحة الرابط.';
        default:
          return 'حدث خطأ غير متوقع في الاتصال بالشبكة.';
      }
    }
    return error.toString();
  }

  static String _parseProblemDetails(Response? response) {
    if (response == null) {
      return 'حدث خطأ غير معروف من السيرفر.';
    }

    final statusCode = response.statusCode;
    final data = response.data;

    if (data == null) {
      return _fallbackForStatusCode(statusCode);
    }

    try {
      if (data is Map<String, dynamic>) {
        // Handle ASP.NET Core / FastAPI ProblemDetails & HTTPValidationError
        if (data.containsKey('detail') && data['detail'] != null) {
          final detail = data['detail'];
          if (detail is List) {
            final messages = detail
                .map(_formatValidationItem)
                .where((m) => m.isNotEmpty)
                .toList();
            if (messages.isNotEmpty) {
              return messages.join('\n');
            }
          } else {
            return _localizeDetail(detail.toString(), statusCode);
          }
        }
        if (data.containsKey('title') && data['title'] != null) {
          return _localizeDetail(data['title'].toString(), statusCode);
        }
        if (data.containsKey('message') && data['message'] != null) {
          return _localizeDetail(data['message'].toString(), statusCode);
        }
        if (data.containsKey('errors') && data['errors'] is Map) {
          final errors = data['errors'] as Map<String, dynamic>;
          final messages = <String>[];
          errors.forEach((key, value) {
            if (value is List) {
              messages.addAll(value.map((e) => e.toString()));
            } else {
              messages.add(value.toString());
            }
          });
          if (messages.isNotEmpty) {
            return messages.join('\n');
          }
        }
      } else if (data is String) {
        final trimmed = data.trim();
        final lower = trimmed.toLowerCase();
        // Avoid showing raw HTML error pages (e.g., Render / Cloudflare 502/503)
        if (trimmed.isEmpty ||
            lower.startsWith('<!doctype') ||
            lower.startsWith('<html') ||
            lower.contains('<body')) {
          return _fallbackForStatusCode(statusCode);
        }
        return _localizeDetail(trimmed, statusCode);
      }
    } catch (_) {}

    return _fallbackForStatusCode(statusCode);
  }

  static String _formatValidationItem(dynamic item) {
    if (item is Map) {
      final loc = item['loc'];
      final rawMsg = item['msg']?.toString() ?? '';
      final field = (loc is List && loc.isNotEmpty) ? loc.last.toString() : '';
      final localizedField = _translateFieldName(field);
      final localizedMsg = _translateValidationMsg(rawMsg);

      if (localizedField.isNotEmpty && localizedMsg.isNotEmpty) {
        return '$localizedField: $localizedMsg';
      }
      if (localizedMsg.isNotEmpty) {
        return localizedMsg;
      }
    }
    return item.toString();
  }

  static String _translateFieldName(String field) {
    switch (field) {
      case 'username':
        return 'اسم المستخدم';
      case 'email':
        return 'البريد الإلكتروني';
      case 'password':
        return 'كلمة المرور';
      case 'title':
        return 'العنوان';
      case 'price':
        return 'السعر';
      case 'description':
        return 'الوصف';
      default:
        return field;
    }
  }

  static String _translateValidationMsg(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('field required')) {
      return 'هذا الحقل مطلوب';
    }
    if (lower.contains('not a valid email')) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    if (lower.contains('valid number') || lower.contains('float')) {
      return 'يرجى إدخال رقم صحيح';
    }
    if (lower.contains('at least')) {
      return 'القيمة أقصر من الحد المسموح ($msg)';
    }
    return msg;
  }

  static String _localizeDetail(String raw, int? statusCode) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid credentials') ||
        lower.contains('incorrect username or password')) {
      return 'اسم المستخدم أو كلمة المرور غير صحيحة.';
    }
    if (lower.contains('username already') ||
        lower.contains('user already exists')) {
      return 'اسم المستخدم مسجل مسبقاً، يرجى اختيار اسم آخر.';
    }
    if (lower.contains('email already')) {
      return 'البريد الإلكتروني مسجل مسبقاً.';
    }
    if (lower.contains('not authenticated') ||
        lower.contains('could not validate credentials') ||
        lower.contains('token has expired')) {
      return 'انتهت صلاحية الجلسة أو رمز الدخول غير صالح. يرجى تسجيل الدخول مجدداً.';
    }
    if (lower.contains('not enough permissions') ||
        lower.contains('permission') ||
        lower.contains('not authorized')) {
      return 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';
    }
    if (lower == 'not found' || lower.contains('product not found')) {
      return 'العنصر أو المسار المطلوب غير موجود.';
    }
    if (raw.trim().isEmpty) {
      return _fallbackForStatusCode(statusCode);
    }
    return raw;
  }

  static String _fallbackForStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'البيانات المرسلة غير صالحة. يرجى التحقق والمحاولة مرة أخرى.';
      case 401:
        return 'غير مصرح. يرجى التحقق من بيانات الدخول أو تسجيل الدخول مجدداً.';
      case 403:
        return 'ليس لديك صلاحية للوصول أو تنفيذ هذا الإجراء.';
      case 404:
        return 'المورد أو المسار المطلوب غير موجود على السيرفر.';
      case 409:
        return 'يوجد تعارض في البيانات (قد يكون الحساب أو العنصر مسجلاً مسبقاً).';
      case 422:
        return 'البيانات المدخلة غير مكتملة أو بصيغة غير صحيحة.';
      case 500:
        return 'حدث خطأ داخلي في السيرفر. يرجى المحاولة لاحقاً.';
      case 502:
      case 503:
      case 504:
        return 'السيرفر غير متاح حالياً أو قيد الاستيقاظ. يرجى المحاولة بعد قليل.';
      default:
        return statusCode != null
            ? 'حدث خطأ في السيرفر (رمز الحالة: $statusCode).'
            : 'حدث خطأ غير معروف من السيرفر.';
    }
  }
}
