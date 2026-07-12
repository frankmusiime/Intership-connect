import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);
  @override
  List<Object?> get props => [message];
}

class AuthFailure extends Failure { const AuthFailure(super.m); }
class ServerFailure extends Failure { const ServerFailure(super.m); }
class NetworkFailure extends Failure { const NetworkFailure(super.m); }
class CacheFailure extends Failure { const CacheFailure(super.m); }
class ValidationFailure extends Failure { const ValidationFailure(super.m); }
class PermissionFailure extends Failure { const PermissionFailure(super.m); }
