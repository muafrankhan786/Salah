import 'package:adhan/adhan.dart';
import 'package:timezone/timezone.dart' as tz;

class City {
  final String name, country, iana; // iana e.g. "Asia/Kolkata"
  final double lat, lng;
  const City(this.name, this.country, this.iana, this.lat, this.lng);
}

/// Computes the five prayers for a city using its IANA zone (DST handled by the tz database).
Map<String, tz.TZDateTime> computePrayers(City c, DateTime day,
    {CalculationMethod method = CalculationMethod.muslim_world_league, bool hanafi = false}) {
  final loc = tz.getLocation(c.iana);
  final params = method.getParameters()..madhab = hanafi ? Madhab.hanafi : Madhab.shafi;
  final offset = tz.TZDateTime(loc, day.year, day.month, day.day, 12).timeZoneOffset;
  final p = PrayerTimes(Coordinates(c.lat, c.lng), DateComponents(day.year, day.month, day.day),
      params, utcOffset: offset);
  tz.TZDateTime z(DateTime t) => tz.TZDateTime.from(t, loc);
  return {'Fajr': z(p.fajr), 'Dhuhr': z(p.dhuhr), 'Asr': z(p.asr), 'Maghrib': z(p.maghrib), 'Isha': z(p.isha)};
}

MapEntry<String, tz.TZDateTime>? nextPrayer(City c, {CalculationMethod? method, bool hanafi = false}) {
  final loc = tz.getLocation(c.iana);
  final now = tz.TZDateTime.now(loc);
  for (final d in [now, now.add(const Duration(days: 1))]) {
    final m = computePrayers(c, d, method: method ?? CalculationMethod.muslim_world_league, hanafi: hanafi);
    for (final e in m.entries) { if (e.value.isAfter(now)) return e; }
  }
  return null;
}
