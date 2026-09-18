import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/people/domain/people_repository.dart' show ConcurrentModificationConflict;

String userFacingError(Object error) {
  if (error is FormatException) return error.message;
  if (error is ConcurrentModificationConflict) return error.message;
  if (error is AuthException) return error.message;
  if (error is PostgrestException) {
    if (error.code == '42501') return 'ليس لديك صلاحية لتنفيذ هذه العملية';
    return error.message;
  }
  return 'تعذر تحميل البيانات أو حفظها، حاول مرة أخرى';
}
