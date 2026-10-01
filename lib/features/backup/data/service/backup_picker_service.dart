import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:path/path.dart';

/// Sélecteurs de fichiers Windows pour la sauvegarde et la restauration.
class BackupPickerService {
  const BackupPickerService();

  /// Emplacement de la sauvegarde manuelle, ou null si annulé.
  Future<String?> pickSaveLocation() async {
    final path = await FilePicker.platform.saveFile(
      dialogTitle: AppTexts.backupSaveDialogTitle,
      fileName: 'mepov_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.db',
      type: FileType.custom,
      allowedExtensions: ['db'],
    );
    if (path == null || extension(path).toLowerCase() == '.db') return path;
    return '$path.db';
  }

  /// Fichier à restaurer, ou null si annulé.
  Future<String?> pickBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: AppTexts.backupPickDialogTitle,
      type: FileType.custom,
      allowedExtensions: ['db', 'bak'],
    );
    return result?.files.single.path;
  }
}
