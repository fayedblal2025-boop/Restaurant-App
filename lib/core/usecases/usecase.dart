import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// الفئة الأساسية لحالات الاستخدام
/// تأخذ [Params] كمعاملات وترجع [Type] ملفوف في Either
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// لحالات الاستخدام التي لا تحتاج معاملات
class NoParams {
  const NoParams();
}
