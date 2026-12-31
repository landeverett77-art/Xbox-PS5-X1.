import 'library_models.dart';

/// Minimal, defensive parser for Steam's text KeyValues/VDF format.
/// It intentionally reads configuration only; it never writes Steam files.
class SteamVdfParser {
  static Map<String, Object?> parse(String source) {
    final tokens = _tokenize(source);
    var index = 0;

    Map<String, Object?> readObject({required bool nested}) {
      final result = <String, Object?>{};
      while (index < tokens.length) {
        final key = tokens[index++];
        if (key == '}') {
          if (!nested) throw const FormatException('Unexpected closing brace.');
          return result;
        }
        if (index >= tokens.length) {
          throw const FormatException('Missing value for VDF key.');
        }
        final value = tokens[index++];
        if (value == '{') {
          result[key] = readObject(nested: true);
        } else if (value == '}') {
          throw const FormatException('Missing value before closing brace.');
        } else {
          result[key] = value;
        }
      }
      if (nested) throw const FormatException('Unclosed VDF object.');
      return result;
    }

    return readObject(nested: false);
  }

  static List<SteamLibraryLocation> parseLibraryFolders(String source) {
    final root = parse(source);
    final folders = _asMap(root['libraryfolders']);
    if (folders == null) return const <SteamLibraryLocation>[];

    final libraries = <SteamLibraryLocation>[];
    for (final entry in folders.entries) {
      final value = entry.value;
      if (value is String) {
        // Older libraryfolders.vdf stores the path directly as the value.
        libraries.add(SteamLibraryLocation(path: value, libraryId: entry.key));
        continue;
      }
      final folder = _asMap(value);
      final path = folder?['path'];
      if (path is! String || path.trim().isEmpty) continue;
      final apps = _asMap(folder?['apps']);
      final appIds = <int>[];
      for (final id in apps?.keys ?? const <String>[]) {
        final parsed = int.tryParse(id);
        if (parsed != null) appIds.add(parsed);
      }
      libraries.add(SteamLibraryLocation(
        path: path,
        libraryId: entry.key,
        appIds: List<int>.unmodifiable(appIds),
      ));
    }
    return List<SteamLibraryLocation>.unmodifiable(libraries);
  }


  static SteamInstalledApp? parseAppManifest(String source) {
    final root = parse(source);
    final app = _asMap(root['AppState']);
    if (app == null) return null;
    final appId = int.tryParse('${app['appid'] ?? ''}');
    final name = app['name'];
    final installDir = app['installdir'];
    if (appId == null || name is! String || name.trim().isEmpty) return null;
    return SteamInstalledApp(
      appId: appId,
      name: name,
      installDirectory: installDir is String ? installDir : '',
      buildId: app['buildid'] is String ? app['buildid'] as String : null,
      sizeOnDisk: int.tryParse('${app['SizeOnDisk'] ?? ''}'),
    );
  }

  static Map<String, Object?>? _asMap(Object? value) =>
      value is Map<String, Object?> ? value : null;

  static List<String> _tokenize(String source) {
    final tokens = <String>[];
    var i = 0;
    while (i < source.length) {
      final char = source[i];
      if (char.trim().isEmpty) { i++; continue; }
      if (char == '/' && i + 1 < source.length && source[i + 1] == '/') {
        i += 2;
        while (i < source.length && source[i] != '\n') { i++; }
        continue;
      }
      if (char == '{' || char == '}') {
        tokens.add(char);
        i++;
        continue;
      }
      if (char == '"') {
        i++;
        final buffer = StringBuffer();
        var closed = false;
        while (i < source.length) {
          final current = source[i++];
          if (current == '"') { closed = true; break; }
          if (current == r'\\' && i < source.length) {
            final escaped = source[i++];
            buffer.write(escaped == 'n' ? '\n' : escaped);
          } else {
            buffer.write(current);
          }
        }
        if (!closed) throw const FormatException('Unterminated quoted VDF string.');
        tokens.add(buffer.toString());
        continue;
      }
      final start = i;
      while (i < source.length &&
          source[i].trim().isNotEmpty &&
          source[i] != '{' && source[i] != '}') {
        i++;
      }
      tokens.add(source.substring(start, i));
    }
    return tokens;
  }
}
