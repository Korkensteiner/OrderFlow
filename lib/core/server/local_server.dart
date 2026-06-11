class LocalServer {
  bool _running = false;

  bool get isRunning => _running;

  Future<void> start({int port = 8080}) async {
    _running = true;
  }

  Future<void> stop() async {
    _running = false;
  }
}
