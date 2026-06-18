import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;

import '../../features/settings/providers/settings_provider.dart';
import '../../shared/constants/onedrive_auth_config.dart';

class OneDriveBackupService {
  OneDriveBackupService({http.Client? client}) : _client = client ?? http.Client();

  static const _graphBaseUrl = 'https://graph.microsoft.com/v1.0';
  final http.Client _client;

  Future<void> signIn(SettingsProvider settings) async {
    if (!OneDriveAuthConfig.isConfigured) {
      throw StateError(
        'OneDrive ist noch nicht konfiguriert. Bitte Client ID in OneDriveAuthConfig setzen.',
      );
    }

    final verifier = _randomString(64);
    final challenge = _buildCodeChallenge(verifier);
    final state = _randomString(24);
    final authorizeUrl = Uri.https(
      'login.microsoftonline.com',
      '/${OneDriveAuthConfig.tenant}/oauth2/v2.0/authorize',
      {
        'client_id': OneDriveAuthConfig.clientId,
        'response_type': 'code',
        'redirect_uri': OneDriveAuthConfig.redirectUri,
        'response_mode': 'query',
        'scope': 'offline_access Files.ReadWrite.AppFolder',
        'code_challenge': challenge,
        'code_challenge_method': 'S256',
        'state': state,
      },
    ).toString();

    final callback = await FlutterWebAuth2.authenticate(
      url: authorizeUrl,
      callbackUrlScheme: Uri.parse(OneDriveAuthConfig.redirectUri).scheme,
    );
    final uri = Uri.parse(callback);
    if (uri.queryParameters['state'] != state) {
      throw StateError('OneDrive-Login konnte nicht validiert werden.');
    }
    final code = uri.queryParameters['code'];
    if (code == null || code.isEmpty) {
      throw StateError('OneDrive-Login wurde ohne Autorisierungscode beendet.');
    }

    final tokenResponse = await _client.post(
      Uri.https(
        'login.microsoftonline.com',
        '/${OneDriveAuthConfig.tenant}/oauth2/v2.0/token',
      ),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'client_id': OneDriveAuthConfig.clientId,
        'grant_type': 'authorization_code',
        'code': code,
        'redirect_uri': OneDriveAuthConfig.redirectUri,
        'code_verifier': verifier,
      },
    );
    if (tokenResponse.statusCode < 200 || tokenResponse.statusCode >= 300) {
      throw StateError('OneDrive-Token konnte nicht geladen werden.');
    }
    final json = Map<String, Object?>.from(
      jsonDecode(tokenResponse.body) as Map,
    );
    await _storeTokenResponse(settings, json);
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

  Future<void> uploadBackup(File localDatabaseFile, SettingsProvider settings) async {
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

  Future<void> downloadBackupTo(String targetPath, SettingsProvider settings) async {
    final token = await _ensureAccessToken(settings);
    final response = await _client.get(
      Uri.parse(
        '$_graphBaseUrl/me/drive/special/approot:/${OneDriveAuthConfig.backupFileName}:/content',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('OneDrive-Backup konnte nicht heruntergeladen werden.');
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
    final tokenResponse = await _client.post(
      Uri.https(
        'login.microsoftonline.com',
        '/${OneDriveAuthConfig.tenant}/oauth2/v2.0/token',
      ),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'client_id': OneDriveAuthConfig.clientId,
        'grant_type': 'refresh_token',
        'refresh_token': refreshToken,
        'redirect_uri': OneDriveAuthConfig.redirectUri,
        'scope': 'offline_access Files.ReadWrite.AppFolder',
      },
    );
    if (tokenResponse.statusCode < 200 || tokenResponse.statusCode >= 300) {
      throw StateError('OneDrive-Token konnte nicht erneuert werden.');
    }
    final json = Map<String, Object?>.from(
      jsonDecode(tokenResponse.body) as Map,
    );
    await _storeTokenResponse(settings, json);
    final renewedToken = settings.oneDriveAccessToken;
    if (renewedToken == null || renewedToken.isEmpty) {
      throw StateError('OneDrive-Access-Token fehlt.');
    }
    return renewedToken;
  }

  Future<void> _storeTokenResponse(
    SettingsProvider settings,
    Map<String, Object?> json,
  ) async {
    final accessToken = json['access_token'] as String?;
    final refreshToken = json['refresh_token'] as String?;
    final expiresIn = int.tryParse('${json['expires_in'] ?? 0}') ?? 0;
    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      throw StateError('OneDrive-Tokenantwort ist unvollstaendig.');
    }
    await settings.updateOneDriveSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
    );
  }

  String _buildCodeChallenge(String verifier) {
    final digest = sha256.convert(utf8.encode(verifier));
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }

  String _randomString(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)])
        .join();
  }
}
