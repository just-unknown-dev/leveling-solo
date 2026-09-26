import '../../app/router/routes.dart';

/// Where to go after signing in: the `from` query parameter of `/auth`
/// (see [Routes.authFrom]) when it is a location inside the app, else null.
///
/// Accepts the value decoded (as `GoRouterState.uri.queryParameters` gives
/// it) or still percent-encoded (`%2Fhabits%3Ftab%3D2`). Rejects anything
/// that could leave the app or loop: absolute and protocol-relative URLs
/// (`https://x`, `//x`, `/\x`), and `/auth` itself.
String? authReturnLocation(String? from) {
  var value = from?.trim();
  if (value == null || value.isEmpty) return null;
  if (!value.startsWith('/')) {
    try {
      value = Uri.decodeComponent(value);
    } on Object {
      return null;
    }
  }
  if (!value.startsWith('/') ||
      value.startsWith('//') ||
      value.contains(r'\') ||
      value.codeUnits.any((c) => c < 0x20 || c == 0x7F)) {
    return null;
  }
  final uri = Uri.tryParse(value);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  if (uri.path == Routes.auth || uri.path.startsWith('${Routes.auth}/')) {
    return null;
  }
  return value;
}
