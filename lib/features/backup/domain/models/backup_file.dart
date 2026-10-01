import 'package:equatable/equatable.dart';

/// Sauvegarde automatique présente sur le disque.
class BackupFile extends Equatable {
  const BackupFile({required this.path, required this.createdAt, required this.sizeBytes});

  final String path;
  final DateTime createdAt;
  final int sizeBytes;

  @override
  List<Object?> get props => [path, createdAt, sizeBytes];
}
