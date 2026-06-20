/// A typed parser contract used by the core JSON config system.
///
/// Implementations receive a decoded JSON value (`Map`, `List`, scalar)
/// and must return a strongly-typed domain object.
abstract interface class ConfigParser<T> {
  T parse(Object? raw);
}

/// A parser function shortcut for one-off parser registrations.
typedef ConfigParserFn<T> = T Function(Object? raw);

/// Lightweight adapter for function-based parsers.
class FunctionConfigParser<T> implements ConfigParser<T> {
  const FunctionConfigParser(this._fn);

  final ConfigParserFn<T> _fn;

  @override
  T parse(Object? raw) => _fn(raw);
}
