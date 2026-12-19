import 'dart:math';

bool needUpdate(String localVersion, String remoteVersion) {
  String clean(String raw) {
    final trimmed = raw.trim();
    final noPrefix =
        trimmed.startsWith('v') || trimmed.startsWith('V')
            ? trimmed.substring(1)
            : trimmed;
    return noPrefix.split('+').first.split('-').first;
  }

  final localVersionList = clean(localVersion).split('.');
  final remoteVersionList = clean(remoteVersion).split('.');
  final maxLength = max(localVersionList.length, remoteVersionList.length);
  for (var i = 0; i < maxLength; i++) {
    final localSegment =
        i < localVersionList.length ? (int.tryParse(localVersionList[i]) ?? 0) : 0;
    final remoteSegment =
        i < remoteVersionList.length ? (int.tryParse(remoteVersionList[i]) ?? 0) : 0;
    if (remoteSegment > localSegment) {
      return true;
    } else if (remoteSegment < localSegment) {
      return false;
    }
  }
  return false;
}
