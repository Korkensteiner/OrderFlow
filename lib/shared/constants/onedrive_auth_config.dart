class OneDriveAuthConfig {
  const OneDriveAuthConfig._();

  static const clientId = 'b65b406f-d0c8-4ad7-ab8b-9a74c68b342f';
  static const tenant = 'common';
  static const redirectUri = 'orderflow://onedrive-auth';
  static const backupFileName = 'orderflow-latest.db';

  static bool get isConfigured =>
      clientId.isNotEmpty && clientId != 'YOUR_MICROSOFT_ENTRA_CLIENT_ID';
}
