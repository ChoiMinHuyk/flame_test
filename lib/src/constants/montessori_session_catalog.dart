import 'package:flutter_package_montessori2/src/constants/montessori_asset_paths.dart';

/// 첫 화면 GridView에 올릴 차시 목록. JSON·pubspec 추가 시 여기만 늘리면 된다.
class MontessoriSessionCatalogEntry {
  const MontessoriSessionCatalogEntry({
    required this.id,
    required this.gridTitle,
    required this.packageAssetPath,
  });

  final String id;
  final String gridTitle;
  final String packageAssetPath;
}

abstract final class MontessoriSessionCatalog {
  static final List<MontessoriSessionCatalogEntry> entries =
      <MontessoriSessionCatalogEntry>[
    MontessoriSessionCatalogEntry(
      id: 'session-01',
      gridTitle: '1차시',
      packageAssetPath: MontessoriAssetPaths.jsonSession01(),
    ),
  ];
}
