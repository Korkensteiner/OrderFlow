import '../../../shared/models/revenue_summary.dart';

class ExcelExportService {
  const ExcelExportService();

  Future<String> buildCsv(RevenueSummary summary) async {
    return 'orders,gross_cents,tip_cents\n'
        '${summary.orderCount},${summary.grossCents},${summary.tipCents}\n';
  }
}
