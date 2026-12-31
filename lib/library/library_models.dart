enum GameStorefront { steam, xbox, epic, gog, battleNet, other }

class GameLibraryEntry {
  const GameLibraryEntry({
    required this.id,
    required this.title,
    required this.storefront,
    this.installPath,
    this.isInstalled = false,
    this.appId,
  });

  final String id;
  final String title;
  final GameStorefront storefront;
  final String? installPath;
  final bool isInstalled;
  final int? appId;
}

class SteamLibraryLocation {
  const SteamLibraryLocation({
    required this.path,
    required this.libraryId,
    this.appIds = const <int>[],
  });

  final String path;
  final String libraryId;
  final List<int> appIds;
}
