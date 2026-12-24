import "data/country_points.dart";

/// The `(lat, lng)` label point of a country, or null when [code] is unknown.
///
/// [code] is an ISO 3166-1 alpha-2 code in any case, such as `NP` or `us`.
(double, double)? countryLocation(String code) =>
    countryPoints[code.toUpperCase()];
