import 'database_quarantine_io.dart'
    if (dart.library.js_interop) 'database_quarantine_web.dart'
    as platform;

/// Gets the saved database [name], which cannot be read (damaged, or its
/// key is lost), out of the way so a new one can be opened in its place.
///
/// Native platforms move the file aside, next to where it was, with
/// `.unreadable-<time>` added to its name: nothing reads or overwrites it
/// again, and it can still be recovered by hand. On the web, where
/// IndexedDB entries cannot be renamed, it is deleted. Either way local
/// data comes back from the cloud through sync.
///
/// just_database 2 refuses to open an unreadable file (it no longer starts
/// empty over it) but has no call to set one aside, so the app does it.
Future<void> quarantineDatabase(String name) =>
    platform.quarantineDatabase(name);
