class FileService {
  const FileService();

  Future<String> buildExportFileName(String prefix) async {
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    return '${prefix}_$stamp.csv';
  }
}
