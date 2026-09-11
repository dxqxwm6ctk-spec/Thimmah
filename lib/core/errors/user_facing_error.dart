import 'package:firebase_core/firebase_core.dart';

String userFacingError(Object error) {
  if (error is FormatException) return error.message;
  if (error is FirebaseException) {
    return switch (error.code) {
      'permission-denied' => 'ليس لديك صلاحية لتنفيذ هذه العملية',
      'unavailable' || 'network-request-failed' => 'تعذر الاتصال بالخدمة، تحقق من الإنترنت وحاول مرة أخرى',
      'deadline-exceeded' => 'استغرقت العملية وقتاً أطول من المتوقع، حاول مرة أخرى',
      'failed-precondition' => 'تعذر تنفيذ العملية حالياً',
      _ => 'تعذر تحميل البيانات أو حفظها، حاول مرة أخرى',
    };
  }
  return 'تعذر تحميل البيانات أو حفظها، حاول مرة أخرى';
}