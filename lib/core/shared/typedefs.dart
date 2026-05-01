import 'package:fpdart/fpdart.dart';
import 'package:tea_garden_project/core/shared/widgets/failure.dart';

typedef FutureEither<T> = Future<Either<Failure, T>>;
