class OneDriveAuthConfig {
  const OneDriveAuthConfig._();

  static const clientId = '87b7211c-df86-437c-8e99-392840e50ee3';
  static const tenant = 'common';
  static const redirectUri = 'orderflow://onedrive-auth';
  static const backupFileName = 'orderflow-latest.db';

  static bool get isConfigured =>
      clientId.isNotEmpty && clientId != 'YOUR_MICROSOFT_ENTRA_CLIENT_ID';
}
