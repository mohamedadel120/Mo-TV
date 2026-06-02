abstract class GFailure {
  final String message;
  const GFailure(this.message);
}

class ServerFailure extends GFailure {
  const ServerFailure(super.message);
}

class NetworkFailure extends GFailure {
  const NetworkFailure(super.message);
}
