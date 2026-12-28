import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';
import '../providers/app_state.dart';
import 'funds_snapshot.dart';

const _webClientId =
    '531857612137-p5aoqiefvvqfc2lnevkn94i21avqoo63.apps.googleusercontent.com';
const _scopes = [drive.DriveApi.driveAppdataScope];
const _filename = 'funds-management-v1.json';
const _settingsKey = 'funds.drive.backup.v1';

bool get supportsDriveBackup =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

class DriveBackup extends ChangeNotifier with WidgetsBindingObserver {
  DriveBackup(this._app) {
    _app.addListener(_schedule);
    WidgetsBinding.instance.addObserver(this);
  }

  final AppState _app;
  final _prefs = SharedPreferencesAsync();
  final _signIn = GoogleSignIn.instance;
  GoogleSignInAccount? _account;
  Timer? _timer;
  bool _changedWhileBusy = false;
  bool busy = false;
  String? status;
  String? email;
  String? _accountId;
  String? _fileId;
  String? _digest;
  DateTime? lastBackup;
  List<drive.File> backups = [];
  bool enabled = false;
  bool get connected => _account != null;
  Future<void>? _initialization;

  Future<void> _initGoogle() =>
      _initialization ??= _signIn.initialize(serverClientId: _webClientId);

  Future<void> start() => _run(() async {
    final saved = await _prefs.getString(_settingsKey);
    if (saved == null) return;
    final settings = jsonDecode(saved) as Map;
    _accountId = settings['account'];
    email = settings['email'];
    enabled = settings['enabled'] == true;
    _fileId = settings['fileId'];
    _digest = settings['digest'];
    lastBackup = DateTime.tryParse(settings['time'] ?? '');
    await _initGoogle();
    final user = await _signIn.attemptLightweightAuthentication();
    if (user == null || user.id != _accountId) {
      status = 'Reconnect the backup account to continue.';
      return;
    }
    _account = user;
    if (enabled) {
      await _upload();
    } else {
      await _listBackups();
    }
  });

  Future<void> _save() => _prefs.setString(
    _settingsKey,
    jsonEncode({
      'account': _accountId,
      'email': email,
      'enabled': enabled,
      'fileId': _fileId,
      'digest': _digest,
      'time': lastBackup?.toIso8601String(),
    }),
  );

  Future<T> _withDrive<T>(
    Future<T> Function(drive.DriveApi) action, {
    bool interactive = false,
  }) async {
    final auth = _account!.authorizationClient;
    var grant = await auth.authorizationForScopes(_scopes);
    if (grant == null && interactive) {
      grant = await auth.authorizeScopes(_scopes);
    }
    if (grant == null) throw const _ReconnectNeeded();
    final client = grant.authClient(scopes: _scopes);
    try {
      return await action(drive.DriveApi(client));
    } on drive.DetailedApiRequestError catch (error) {
      if (error.status == 401) {
        await auth.clearAuthorizationToken(accessToken: grant.accessToken);
        throw const _ReconnectNeeded();
      }
      rethrow;
    } finally {
      client.close();
    }
  }

  Future<void> connect() => _run(() async {
    await _initGoogle();
    final user = await _signIn.authenticate();
    if (_accountId != null && _accountId != user.id) {
      status = 'Select $email or disconnect it before changing accounts.';
      return;
    }
    _account = user;
    try {
      await _listBackups(interactive: true);
    } catch (_) {
      _account = null;
      rethrow;
    }
    _accountId = user.id;
    email = user.email;
    enabled = enabled || backups.isEmpty;
    await _save();
    if (enabled) await _upload();
  });

  Future<void> _listBackups({bool interactive = false}) async {
    backups = await _withDrive((api) async {
      final files = <drive.File>[];
      String? page;
      do {
        final response = await api.files.list(
          spaces: 'appDataFolder',
          q: "name = '$_filename' and trashed = false",
          orderBy: 'modifiedTime desc',
          pageToken: page,
          $fields: 'nextPageToken,files(id,modifiedTime,description)',
        );
        files.addAll(response.files ?? []);
        page = response.nextPageToken;
      } while (page != null);
      return files;
    }, interactive: interactive);
  }

  Future<void> refresh() => _run(_listBackups);

  Future<void> backupNow() => _run(() async {
    enabled = true;
    await _save();
    await _upload(force: true);
  });

  Future<void> _upload({bool force = false}) async {
    final db = await DatabaseHelper.instance.database;
    final snapshot = await exportFunds(db);
    final bytes = utf8.encode(snapshot);
    final digest = sha256.convert(bytes).toString();
    if (!force && digest == _digest) return;
    final saved = await _withDrive((api) async {
      drive.Media media() => drive.Media(
        Stream.value(bytes),
        bytes.length,
        contentType: 'application/json',
      );
      final meta = drive.File()
        ..description =
            '${(jsonDecode(snapshot)['transactions'] as List).length} transactions';
      const fields = 'id,modifiedTime,description';
      if (_fileId != null) {
        try {
          return await api.files.update(
            meta,
            _fileId!,
            uploadMedia: media(),
            $fields: fields,
          );
        } on drive.DetailedApiRequestError catch (error) {
          if (error.status != 404) rethrow;
        }
      }
      return api.files.create(
        meta
          ..name = _filename
          ..parents = ['appDataFolder'],
        uploadMedia: media(),
        $fields: fields,
      );
    });
    _fileId = saved.id!;
    _digest = digest;
    lastBackup = saved.modifiedTime ?? DateTime.now().toUtc();
    backups = [saved, ...backups.where((file) => file.id != saved.id)];
    await _save();
  }

  Future<void> restore(drive.File file) => _run(() async {
    final encoded = await _withDrive((api) async {
      final media =
          await api.files.get(
                file.id!,
                downloadOptions: drive.DownloadOptions.fullMedia,
              )
              as drive.Media;
      return utf8.decoder.bind(media.stream).join();
    });
    await importFunds(await DatabaseHelper.instance.database, encoded);
    await _app.loadData();
    enabled = true;
    await _save();
    await _upload();
  });

  Future<void> disconnect() => _run(() async {
    await _prefs.remove(_settingsKey);
    _timer?.cancel();
    _account = null;
    email = _accountId = _fileId = _digest = null;
    lastBackup = null;
    enabled = false;
    backups = [];
    await _initGoogle();
    await _signIn.signOut();
  });

  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    busy = true;
    status = null;
    notifyListeners();
    try {
      await action();
    } on _ReconnectNeeded {
      _account = null;
      status = 'Reconnect Google Drive to renew permission.';
    } on GoogleSignInException catch (e) {
      status = e.code == GoogleSignInExceptionCode.canceled
          ? 'Google sign-in was not completed.'
          : 'Google sign-in failed. Check your connection and try again.';
    } catch (_) {
      status = 'Drive operation failed. Check your internet and try again.';
    } finally {
      busy = false;
      notifyListeners();
      if (_changedWhileBusy) {
        _changedWhileBusy = false;
        _schedule();
      } else if (status != null && connected && enabled) {
        _schedule(delay: const Duration(minutes: 2));
      }
    }
  }

  void _schedule({Duration delay = const Duration(seconds: 2)}) {
    if (!connected || !enabled) return;
    if (busy) {
      _changedWhileBusy = true;
      return;
    }
    _timer?.cancel();
    _timer = Timer(delay, () => _run(_upload));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _schedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _app.removeListener(_schedule);
    _timer?.cancel();
    super.dispose();
  }
}

class _ReconnectNeeded implements Exception {
  const _ReconnectNeeded();
}
