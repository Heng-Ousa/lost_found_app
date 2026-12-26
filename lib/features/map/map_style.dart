/// Hides points of interest and transit so report markers stand out.
const String kMapStyle =
    '[{"featureType":"poi","stylers":[{"visibility":"off"}]},'
    '{"featureType":"transit","stylers":[{"visibility":"off"}]}]';

/// Used when there is no user position and no report yet (Phnom Penh).
const double kDefaultLat = 11.5564;
const double kDefaultLng = 104.9282;
