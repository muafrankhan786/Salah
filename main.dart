import 'dart:ui' show FontFeature;
import 'dart:async';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'l10n.dart';
import 'prayer_service.dart';

const emerald = Color(0xFF053B2C), emeraldLight = Color(0xFF0B5A44), gold = Color(0xFFD4AF37);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();
  final prefs = await SharedPreferences.getInstance();
  runApp(App(prefs));
}

class App extends StatefulWidget {
  final SharedPreferences prefs;
  const App(this.prefs, {super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late String lang = widget.prefs.getString('lang') ??
      (langNames.containsKey(WidgetsBinding.instance.platformDispatcher.locale.languageCode)
          ? WidgetsBinding.instance.platformDispatcher.locale.languageCode : 'en');
  City city = const City('Ajmer', 'India', 'Asia/Kolkata', 26.4499, 74.6399);
  bool prayerMode = false, hanafi = false, h24 = false, chime = true;
  CalculationMethod method = CalculationMethod.muslim_world_league;

  void setLang(String l) { setState(() => lang = l); widget.prefs.setString('lang', l); }

  Future<void> detect() async {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;
    final pos = await Geolocator.getCurrentPosition();
    final zone = await FlutterTimezone.getLocalTimezone(); // IANA id
    setState(() => city = City('GPS', '', zone, pos.latitude, pos.longitude));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Salah Connect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: emerald,
          colorScheme: const ColorScheme.dark(primary: gold, surface: emeraldLight)),
      builder: (c, child) => Directionality(
          textDirection: rtlLangs.contains(lang) ? TextDirection.rtl : TextDirection.ltr, child: child!),
      home: Home(app: this),
    );
  }
}

class Home extends StatefulWidget {
  final _AppState app;
  const Home({super.key, required this.app});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Timer? t;
  @override
  void initState() { super.initState(); t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {})); }
  @override
  void dispose() { t?.cancel(); super.dispose(); }

  String fmt(tz.TZDateTime d) {
    final a = widget.app;
    final h = a.h24 ? d.hour : (d.hour % 12 == 0 ? 12 : d.hour % 12);
    final m = d.minute.toString().padLeft(2, '0');
    return a.h24 ? '${h.toString().padLeft(2, '0')}:$m' : '$h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.app;
    String T(String k) => tr(a.lang, k);
    final loc = tz.getLocation(a.city.iana);
    final now = tz.TZDateTime.now(loc);
    final prayers = computePrayers(a.city, now, method: a.method, hanafi: a.hanafi);
    final next = nextPrayer(a.city, method: a.method, hanafi: a.hanafi);
    final left = next?.value.difference(now) ?? Duration.zero;
    String two(int n) => n.toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        title: Text(T('app'), style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.settings, color: gold),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsPage(app: a))).then((_) => setState(() {})))],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [emeraldLight, emerald]),
              borderRadius: BorderRadius.circular(24), border: Border.all(color: gold, width: 1)),
          child: Column(children: [
            Text('${a.city.name} · ${a.city.iana}', style: const TextStyle(color: Colors.white70)),
            Text('${fmt(now)}  (UTC${now.timeZoneOffset.isNegative ? '-' : '+'}${two(now.timeZoneOffset.inHours.abs())}:${two(now.timeZoneOffset.inMinutes.abs() % 60)})',
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            Text(T('next'), style: const TextStyle(color: gold)),
            Text(next == null ? '-' : T(next.key), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
            Text('${two(left.inHours)}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}',
                style: const TextStyle(fontSize: 28, color: gold, fontFeatures: [FontFeature.tabularFigures()])),
          ]),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: Text(T('prayerMode')), value: a.prayerMode, activeColor: gold,
          onChanged: (v) { a.setState(() => a.prayerMode = v); setState(() {}); },
        ),
        if (a.prayerMode)
          Card(color: gold.withOpacity(.15), child: Padding(padding: const EdgeInsets.all(14),
              child: Row(children: [const Icon(Icons.mosque, color: gold), const SizedBox(width: 12),
                Expanded(child: Text(T('prayerModeOn')))]))),
        const SizedBox(height: 8),
        for (final e in prayers.entries)
          Card(color: emeraldLight, child: ListTile(
            leading: Icon(Icons.access_time, color: next?.key == e.key ? gold : Colors.white54),
            title: Text(T(e.key)), trailing: Text(fmt(e.value), style: const TextStyle(color: gold, fontSize: 18)),
          )),
      ]),
    );
  }
}

class SettingsPage extends StatefulWidget {
  final _AppState app;
  const SettingsPage({super.key, required this.app});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final a = widget.app;
    String T(String k) => tr(a.lang, k);
    return Directionality(
      textDirection: rtlLangs.contains(a.lang) ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(T('settings')), backgroundColor: Colors.transparent),
        body: ListView(children: [
          ListTile(title: Text(T('language')), trailing: DropdownButton<String>(
            value: a.lang,
            items: [for (final e in langNames.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: (v) { a.setLang(v!); setState(() {}); },
          )),
          ListTile(title: Text(T('method')), trailing: DropdownButton<CalculationMethod>(
            value: a.method,
            items: [for (final m in CalculationMethod.values.where((m) => m != CalculationMethod.other))
              DropdownMenuItem(value: m, child: Text(m.name))],
            onChanged: (v) { a.setState(() => a.method = v!); setState(() {}); },
          )),
          SwitchListTile(title: Text('${T('asr')}: Hanafi'), value: a.hanafi, activeColor: gold,
              onChanged: (v) { a.setState(() => a.hanafi = v); setState(() {}); }),
          SwitchListTile(title: Text(T('clock24')), value: a.h24, activeColor: gold,
              onChanged: (v) { a.setState(() => a.h24 = v); setState(() {}); }),
          SwitchListTile(title: Text(T('chime')), value: a.chime, activeColor: gold,
              onChanged: (v) { a.setState(() => a.chime = v); setState(() {}); }),
          ListTile(leading: const Icon(Icons.my_location, color: gold), title: Text(T('detect')),
              onTap: () async { await a.detect(); setState(() {}); }),
        ]),
      ),
    );
  }
}
