/// Extensions the operating system would *run* (or hand to an interpreter) when
/// opened.
const Set<String> dfRunnableExtensions = {
  'exe', 'msi', 'bat', 'cmd', 'com', 'scr', 'pif', 'ps1', 'psm1', 'vbs', 'vbe', 'js', 'jse', 'wsf', 'wsh',
  'hta', 'cpl', 'lnk', 'reg', 'jar', 'sh', 'bash', 'command', 'desktop', 'app', 'apk', 'dmg', 'pkg',
  'appimage', 'run', 'bin', 'docm', 'xlsm', 'pptm', 'iso', 'url', 'scpt', 'workflow', 'py',
};

/// A file name that is safe to create on disk: no directories, no control or
/// reserved characters, no leading dots, bounded length. Attachment names come
/// from the sender, so `../../.bashrc` and `CON` are expected inputs.
String safeFileName(String? name, {String fallback = 'attachment'}) {
  var s = (name ?? '').replaceAll('\\', '/').split('/').last;
  s = s.replaceAll(RegExp(r'[\x00-\x1f\x7f<>:"|?*]'), '_').trim();
  s = s.replaceFirst(RegExp(r'^\.+'), '').replaceFirst(RegExp(r'[. ]+$'), '');
  if (RegExp(r'^(con|prn|aux|nul|com\d|lpt\d)(\..*)?$', caseSensitive: false).hasMatch(s)) s = '_$s';
  if (s.isEmpty) return fallback;
  if (s.length > 120) {
    final dot = s.lastIndexOf('.');
    final ext = dot != -1 ? s.substring(dot) : '';
    final keep = ext.length <= 12 ? ext : '';
    s = s.substring(0, 120 - keep.length) + keep;
  }
  return s;
}

/// True when opening [fileName] could execute code. The reader or caller then
/// offers "Save as…" instead of opening it.
bool isRunnableFileName(String fileName) {
  final lastSlash = fileName.lastIndexOf(RegExp(r'[/\\]'));
  final baseName = lastSlash != -1 ? fileName.substring(lastSlash + 1) : fileName;
  final dot = baseName.lastIndexOf('.');
  if (dot == -1 || dot == baseName.length - 1) return false;
  final ext = baseName.substring(dot + 1).toLowerCase();
  return dfRunnableExtensions.contains(ext);
}
