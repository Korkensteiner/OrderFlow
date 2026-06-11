class ApiClient {
  const ApiClient({required this.baseUrl});

  final String baseUrl;

  Future<Map<String, Object?>> get(String path) async {
    return {'url': '$baseUrl$path'};
  }
}
