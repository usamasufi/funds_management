import 'package:material_ui/material_ui.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../backup/drive_backup.dart';

class DriveBackupScreen extends StatelessWidget {
  const DriveBackupScreen({super.key});

  String _date(DateTime? value) => value == null
      ? 'Date unavailable'
      : DateFormat.yMMMd().add_jm().format(value.toLocal());

  Future<void> _restore(
    BuildContext context,
    DriveBackup backup,
    drive.File file,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore this backup?'),
        content: Text(
          'Replace the transactions, donation purposes and expense categories on this phone with the backup from ${_date(file.modifiedTime)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirm == true) await backup.restore(file);
  }

  @override
  Widget build(BuildContext context) {
    final backup = context.watch<DriveBackup>();
    return Scaffold(
      appBar: AppBar(title: const Text('Google Drive backup')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (backup.busy) const LinearProgressIndicator(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.cloud_outlined),
            title: Text(backup.email ?? 'Connect your Google account'),
            subtitle: Text(
              backup.connected && backup.enabled
                  ? 'Changes are backed up automatically while the app is running.'
                  : 'Back up your transactions, donation purposes and expense categories to your own Google Drive.',
            ),
          ),
          if (backup.status != null) Text(backup.status!),
          if (!backup.connected)
            FilledButton(
              onPressed: backup.busy ? null : backup.connect,
              child: Text(
                backup.email == null
                    ? 'Connect Google Drive'
                    : 'Reconnect Google Drive',
              ),
            ),
          if (backup.connected) ...[
            if (!backup.enabled)
              const Text(
                'A previous backup is available below. Restore it, or start a separate backup with the records on this phone.',
              ),
            if (backup.lastBackup != null)
              Text('Last backup: ${_date(backup.lastBackup)}'),
            FilledButton(
              onPressed: backup.busy ? null : backup.backupNow,
              child: Text(
                backup.enabled ? 'Back up now' : 'Back up this phone',
              ),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Available backups'),
              trailing: IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh backups',
                onPressed: backup.busy ? null : backup.refresh,
              ),
            ),
            for (final file in backup.backups)
              ListTile(
                title: Text(_date(file.modifiedTime)),
                subtitle: Text(file.description ?? 'Funds backup'),
                trailing: const Icon(Icons.restore),
                enabled: !backup.busy,
                onTap: () => _restore(context, backup, file),
              ),
          ],
          if (backup.email != null)
            TextButton(
              onPressed: backup.busy ? null : backup.disconnect,
              child: const Text('Disconnect account'),
            ),
        ],
      ),
    );
  }
}
