/// App-level user representation, independent of Firebase so the UI can treat
/// guest (local-only) and cloud-authenticated users uniformly.
class AppUser {
  const AppUser({
    required this.uid,
    this.email,
    this.displayName,
    this.isAnonymous = true,
    this.isLocal = false,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final bool isAnonymous;

  /// True when this user only exists on-device (Firebase not configured).
  final bool isLocal;

  String get label => displayName?.isNotEmpty == true
      ? displayName!
      : (email ?? (isLocal ? 'Local hero' : 'Guest hero'));
}
