import 'dart:convert';
import 'dart:io';

import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:http/http.dart' as http;

import '../../features/settings/providers/settings_provider.dart';
import '../../shared/constants/onedrive_auth_config.dart';

class OneDriveBackupService {
  OneDriveBackupService({http.Client? client})
    : _client = client ?? http.Client();

  static const _graphBaseUrl = 'https://graph.microsoft.com/v1.0';
  static const _issuer =
      'https://login.microsoftonline.com/${OneDriveAuthConfig.tenant}/v2.0';
  static const _scopes = [
    'openid',
    'profile',
    'offline_access',
    'Files.ReadWrite.AppFolder',
  ];
  static final _appAuth = FlutterAppAuth();
  final http.Client _client;

  Future<void> signIn(SettingsProvider settings) async {
    if (!OneDriveAuthConfig.isConfigured) {
      throw StateError(
        'OneDrive ist noch nicht konfiguriert. Bitte Client ID in OneDriveAuthConfig setzen.',
      );
    }

    final response = await _appAuth.authorizeAndExchangeCode(
      AuthorizationTokenRequest(
        OneDriveAuthConfig.clientId,
        OneDriveAuthConfig.redirectUri,
        issuer: _issuer,
        scopes: _scopes,
      ),
    );
    if (response == null) {
      throw StateError('OneDrive-Login wurde abgebrochen.');
    }
    await _storeTokenValues(
      settings,
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
      expiresAt: response.accessTokenExpirationDateTime,
    );
  }

  Future<DateTime?> remoteBackupModifiedAt(SettingsProvider settings) async {
    final token = await _ensureAccessToken(settings);
    final response = await _client.get(
      Uri.parse(
        '$_graphBaseUrl/me/drive/special/approot:/${OneDriveAuthConfig.backupFileName}',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 404) {
      return null;
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('OneDrive-Metadaten konnten nicht geladen werden.');
    }
    final json = Map<String, Object?>.from(jsonDecode(response.body) as Map);
    final value = json['lastModifiedDateTime'] as String?;
    return value == null ? null : DateTime.parse(value).toLocal();
  }

  Future<void> uploadBackup(
    File localDatabaseFile,
    SettingsProvider settings,
  ) async {
    final token = await _ensureAccessToken(settings);
    final bytes = await localDatabaseFile.readAsBytes();
    final response = await _client.put(
      Uri.parse(
        '$_graphBaseUrl/me/drive/special/approot:/${OneDriveAuthConfig.backupFileName}:/content',
      ),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/octet-stream',
      },
      body: bytes,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('OneDrive-Backup konnte nicht hochgeladen werden.');
    }
  }

  Future<void> downloadBackupTo(
    String targetPath,
    SettingsProvider settings,
  ) async {
    final token = await _ensureAccessToken(settings);
    final response = await _client.get(
      Uri.parse(
        '$_graphBaseUrl/me/drive/special/approot:/${OneDriveAuthConfig.backupFileName}:/content',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'OneDrive-Backup konnte nicht heruntergeladen werden.',
      );
    }
    final file = File(targetPath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(response.bodyBytes, flush: true);
  }

  Future<void> disconnect(SettingsProvider settings) {
    return settings.clearOneDriveSession();
  }

  Future<String> _ensureAccessToken(SettingsProvider settings) async {
    if (!settings.hasOneDriveSession) {
      throw StateError('OneDrive ist nicht verbunden.');
    }
    final expiresAt = settings.oneDriveAccessTokenExpiresAt;
    final accessToken = settings.oneDriveAccessToken;
    if (accessToken != null &&
        expiresAt != null &&
        expiresAt.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
      return accessToken;
    }

    final refreshToken = settings.oneDriveRefreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      throw StateError('OneDrive-Refresh-Token fehlt.');
    }
    final tokenResponse = await _appAuth.token(
      TokenRequest(
        OneDriveAuthConfig.clientId,
        OneDriveAuthConfig.redirectUri,
        issuer: _issuer,
        refreshToken: refreshToken,
        scopes: _scopes,
      ),
    );
    if (tokenResponse == null) {
      throw StateError('OneDrive-Token konnte nicht erneuert werden.');
    }
    await _storeTokenValues(
      settings,
      accessToken: tokenResponse.accessToken,
      refreshToken: tokenResponse.refreshToken ?? refreshToken,
      expiresAt: tokenResponse.accessTokenExpirationDateTime,
    );
    final renewedToken = settings.oneDriveAccessToken;
    if (renewedToken == null || renewedToken.isEmpty) {
      throw StateError('OneDrive-Access-Token fehlt.');
    }
    return renewedToken;
  }

  Future<void> _storeTokenValues(
    SettingsProvider settings, {
    required String? accessToken,
    required String? refreshToken,
    required DateTime? expiresAt,
  }) async {
    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty ||
        expiresAt == null) {
      throw StateError('OneDrive-Tokenantwort ist unvollstaendig.');
    }
    await settings.updateOneDriveSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
    );
  }
}
