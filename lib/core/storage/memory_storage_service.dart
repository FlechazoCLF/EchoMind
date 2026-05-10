import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class MemoryStorageService {
  static final MemoryStorageService _instance = MemoryStorageService._internal();
  factory MemoryStorageService() => _instance;
  MemoryStorageService._internal();

  Future<Directory> getRootDirectory() async {
    final dir = await getApplicationDocumentsDirectory();

    final root = Directory('${dir.path}/echomind');

    if (!await root.exists()) {
      await root.create(recursive: true);
    }

    return root;
  }

  Future<File> getIndexFile() async {
    final root = await getRootDirectory();

    final file = File('${root.path}/memory_index.json');

    if (!await file.exists()) {
      await file.writeAsString('[]');
    }

    return file;
  }

  Future<void> saveIndex(List<Map<String, dynamic>> data) async {
    final file = await getIndexFile();

    await file.writeAsString(
      jsonEncode(data),
    );
  }

  Future<List<dynamic>> loadIndex() async {
    final file = await getIndexFile();

    final text = await file.readAsString();

    return jsonDecode(text);
  }

  Future<String> saveMarkdown(String fileName, String content) async {
    final root = await getRootDirectory();
    final memoriesDir = Directory('${root.path}/memories');
    
    if (!await memoriesDir.exists()) {
      await memoriesDir.create(recursive: true);
    }

    final file = File('${memoriesDir.path}/$fileName');

    await file.writeAsString(content);

    return file.path;
  }

  Future<String> readMarkdown(String fileName) async {
    final root = await getRootDirectory();
    final file = File('${root.path}/memories/$fileName');

    if (await file.exists()) {
      return await file.readAsString();
    } else {
      return '';
    }
  }
}