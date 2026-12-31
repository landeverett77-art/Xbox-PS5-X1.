import 'package:flutter_test/flutter_test.dart';
import 'package:xbox_ps5_x1/library/steam_vdf_parser.dart';

void main() {
  group('SteamVdfParser.parseLibraryFolders', () {
    test('parses modern library entries and app ids', () {
      const vdf = '''
      "libraryfolders"
      {
        "0"
        {
          "path" "C:\\\\Program Files (x86)\\\\Steam"
          "apps" { "570" "1234" "730" "5678" }
        }
        "1"
        {
          "path" "D:\\\\SteamLibrary"
          "apps" { "440" "999" }
        }
      }
      ''';
      final libraries = SteamVdfParser.parseLibraryFolders(vdf);
      expect(libraries, hasLength(2));
      expect(libraries[0].path, r'C:\Program Files (x86)\Steam');
      expect(libraries[0].appIds, containsAll(<int>[570, 730]));
      expect(libraries[1].appIds, <int>[440]);
    });

    test('supports legacy string-valued entries', () {
      const vdf = '"libraryfolders" { "0" "C:\\\\Steam" }';
      final libraries = SteamVdfParser.parseLibraryFolders(vdf);
      expect(libraries.single.path, r'C:\Steam');
    });


    test('parses installed app manifests', () {
      const acf = '''
      "AppState"
      {
        "appid" "570"
        "name" "Dota 2"
        "installdir" "Dota 2"
        "buildid" "123456"
        "SizeOnDisk" "987654321"
      }
      ''';
      final app = SteamVdfParser.parseAppManifest(acf);
      expect(app, isNotNull);
      expect(app!.appId, 570);
      expect(app.name, 'Dota 2');
      expect(app.installDirectory, 'Dota 2');
      expect(app.buildId, '123456');
      expect(app.sizeOnDisk, 987654321);
    });

    test('returns null for incomplete app manifests', () {
      expect(SteamVdfParser.parseAppManifest('"AppState" { "name" "Missing ID" }'), isNull);
    });

    test('rejects malformed unclosed objects', () {
      expect(
        () => SteamVdfParser.parseLibraryFolders('"libraryfolders" { "0" {'),
        throwsFormatException,
      );
    });
  });
}
