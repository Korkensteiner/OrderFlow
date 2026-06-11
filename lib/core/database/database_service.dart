class DatabaseService {
  bool _isOpen = false;

  bool get isOpen => _isOpen;

  Future<void> open() async {
    _isOpen = true;
  }

  Future<void> close() async {
    _isOpen = false;
  }

  Future<List<Map<String, Object?>>> query(String table) async {
    if (!_isOpen) {
      await open();
    }
    return const [];
  }
}
