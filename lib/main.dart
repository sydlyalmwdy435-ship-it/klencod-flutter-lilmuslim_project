import 'dart:math' as math;
import 'package:adhan/adhan.dart' as adhan;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';

void main() => runApp(const MuslimApp());

const navy = Color(0xFF081A30);
const navyCard = Color(0xFF122B49);
const gold = Color(0xFFD8B56A);
const ivory = Color(0xFFF5F0E5);

class MuslimApp extends StatelessWidget {
  const MuslimApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'للمسلم',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: navy,
          colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
          fontFamily: 'NotoNaskhArabic',
        ),
        home: const MainShell(),
      );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final pages = const [HomePage(), QuranPage(), AdhkarPage(), QiblaPage(), InfoPage()];
  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: SafeArea(child: pages[index]),
          bottomNavigationBar: NavigationBar(
            backgroundColor: const Color(0xFF0D223C),
            indicatorColor: gold.withOpacity(.18),
            selectedIndex: index,
            onDestinationSelected: (v) => setState(() => index = v),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: gold), label: 'الرئيسية'),
              NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book, color: gold), label: 'القرآن'),
              NavigationDestination(icon: Icon(Icons.volunteer_activism_outlined), selectedIcon: Icon(Icons.volunteer_activism, color: gold), label: 'الأذكار'),
              NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore, color: gold), label: 'القبلة'),
              NavigationDestination(icon: Icon(Icons.grid_view_rounded), selectedIcon: Icon(Icons.grid_view, color: gold), label: 'المزيد'),
            ],
          ),
        ),
      );
}

class PrayerData {
  final Map<String, DateTime> times;
  final String city;
  const PrayerData(this.times, this.city);
}

class PrayerService {
  static Future<PrayerData> today() async {
    double lat = 15.3694, lon = 44.1910;
    String city = 'صنعاء';
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (enabled) {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
          final p = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 8));
          lat = p.latitude; lon = p.longitude; city = 'موقعك الحالي';
        }
      }
    } catch (_) {}
    final coords = adhan.Coordinates(lat, lon);
    final params = adhan.CalculationMethod.ummAlQura.getParameters()..madhab = adhan.Madhab.shafi;
    final p = adhan.PrayerTimes(coords, adhan.DateComponents.from(DateTime.now()), params);
    return PrayerData({
      'الفجر': p.fajr, 'الشروق': p.sunrise, 'الظهر': p.dhuhr,
      'العصر': p.asr, 'المغرب': p.maghrib, 'العشاء': p.isha,
    }, city);
  }
}

String clock(DateTime? d) {
  if (d == null) return '--:--';
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '${h.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'ص' : 'م'}';
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<PrayerData> future;
  @override
  void initState() { super.initState(); future = PrayerService.today(); }
  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: () async => setState(() => future = PrayerService.today()),
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 28), children: [
          Row(children: [
            Container(width: 46, height: 46, decoration: BoxDecoration(color: gold.withOpacity(.15), borderRadius: BorderRadius.circular(15), border: Border.all(color: gold.withOpacity(.5))), child: const Icon(Icons.mosque, color: gold, size: 27)),
            const SizedBox(width: 12), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('السَّلَامُ عَلَيْك', style: TextStyle(color: ivory, fontSize: 13)), Text('للمسلم', style: TextStyle(color: gold, fontSize: 23, fontWeight: FontWeight.bold))]),),
            IconButton(onPressed: () => setState(() => future = PrayerService.today()), icon: const Icon(Icons.refresh, color: gold)),
          ]),
          const SizedBox(height: 22),
          Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF193858), Color(0xFF0D223C)], begin: Alignment.topRight, end: Alignment.bottomLeft), borderRadius: BorderRadius.circular(24), border: Border.all(color: gold.withOpacity(.35))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('﴿ وَاذْكُرُوا اللَّهَ كَثِيرًا ﴾', style: TextStyle(color: ivory, fontSize: 21, height: 1.8)),
            const SizedBox(height: 8), Text(DateTime.now().toLocal().toString().substring(0, 10), style: const TextStyle(color: gold, fontSize: 13)),
            const SizedBox(height: 16), const Text('مواقيت الصلاة', style: TextStyle(color: ivory, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            FutureBuilder<PrayerData>(future: future, builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator(color: gold)));
              if (!snap.hasData) return const Text('تعذر تحميل المواقيت. اسحب للأسفل للمحاولة مجددًا.');
              final data = snap.data!;
              return Column(children: [Row(children: [const Icon(Icons.location_on_outlined, color: gold, size: 17), const SizedBox(width: 5), Text(data.city, style: const TextStyle(color: ivory70))]), const SizedBox(height: 12), ...data.times.entries.map((e) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [Expanded(child: Text(e.key, style: const TextStyle(color: ivory, fontSize: 16))), Text(clock(e.value), style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16))]))) ]);
            }),
          ])),
          const SizedBox(height: 22), const Text('رفيق يومك', style: TextStyle(color: ivory, fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.65, children: const [
            QuickTile(icon: Icons.menu_book, title: 'القرآن الكريم', subtitle: 'آيات من كتاب الله'),
            QuickTile(icon: Icons.favorite, title: 'الأذكار والأدعية', subtitle: 'حصّن يومك بالذكر'),
            QuickTile(icon: Icons.explore, title: 'اتجاه القبلة', subtitle: 'اعرف اتجاه الكعبة'),
            QuickTile(icon: Icons.calendar_month, title: 'التقويم', subtitle: 'التاريخ الهجري والميلادي'),
          ]),
          const SizedBox(height: 18),
          const Center(child: Text('اللهم صل وسلم على نبينا محمد ﷺ', style: TextStyle(color: gold, fontSize: 17, fontWeight: FontWeight.w600))),
        ]),
      );
}

const ivory70 = Color(0xFFCFC8B9);

class QuickTile extends StatelessWidget {
  final IconData icon; final String title; final String subtitle;
  const QuickTile({super.key, required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: navyCard, borderRadius: BorderRadius.circular(18), border: Border.all(color: gold.withOpacity(.16))), child: Row(children: [Icon(icon, color: gold, size: 27), const SizedBox(width: 10), Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: ivory, fontWeight: FontWeight.bold, fontSize: 13)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: ivory70, fontSize: 10))]))]));
}

class QuranPage extends StatelessWidget {
  const QuranPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const PageHeading(title: 'القرآن الكريم', subtitle: 'آياتٌ تضيء القلب'),
    const SizedBox(height: 18),
    const SurahCard(name: 'سورة الفاتحة', number: '١', verses: ['بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ', 'الرَّحْمَٰنِ الرَّحِيمِ', 'مَالِكِ يَوْمِ الدِّينِ', 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ', 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ', 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ']),
    const SizedBox(height: 12),
    const SurahCard(name: 'آية الكرسي', number: 'البقرة - ٢٥٥', verses: ['اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ']),
    const SizedBox(height: 12),
    const Text('تنبيه: هذه بداية محتوى قرآني داخل النسخة الأولية، وليست مصحفًا كاملًا. لا تعتمد عليها بدل المصحف المعتمد.', style: TextStyle(color: gold, fontSize: 12, height: 1.7)),
  ]);
}

class SurahCard extends StatelessWidget {
  final String name, number; final List<String> verses;
  const SurahCard({super.key, required this.name, required this.number, required this.verses});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: navyCard, borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withOpacity(.2))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: Text(name, style: const TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.bold))), Text(number, style: const TextStyle(color: ivory70))]), const Divider(color: Color(0x334D6A83), height: 25), ...verses.map((v) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Text(v, textAlign: TextAlign.center, style: const TextStyle(color: ivory, fontSize: 20, height: 1.9))))]));
}

class AdhkarPage extends StatelessWidget {
  const AdhkarPage({super.key});
  static const items = [
    ('أذكار الصباح', 'أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له.'),
    ('ذكر عظيم', 'سبحان الله وبحمده، سبحان الله العظيم.'),
    ('الاستغفار', 'أستغفر الله العظيم وأتوب إليه.'),
    ('الصلاة على النبي ﷺ', 'اللهم صل وسلم على نبينا محمد.'),
    ('دعاء', 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ.'),
    ('دعاء', 'اللهم أعنّي على ذكرك وشكرك وحسن عبادتك.'),
  ];
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [const PageHeading(title: 'الأذكار والأدعية', subtitle: 'اجعل لسانك رطبًا بذكر الله'), const SizedBox(height: 18), ...items.map((e) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: navyCard, borderRadius: BorderRadius.circular(18), border: Border.all(color: gold.withOpacity(.15))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(e.$1, style: const TextStyle(color: gold, fontWeight: FontWeight.bold)), const SizedBox(height: 10), Text(e.$2, style: const TextStyle(color: ivory, fontSize: 19, height: 1.9))]))) ]);
}

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key});
  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  double bearing = 0;
  double? heading;
  @override
  void initState() { super.initState(); _loadBearing(); FlutterCompass.events?.listen((e) { if (mounted && e.heading != null) setState(() => heading = e.heading); }); }
  Future<void> _loadBearing() async {
    try { var p = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 8)); const kaabaLat = 21.4225, kaabaLon = 39.8262; final a = p.latitude * math.pi / 180, b = kaabaLat * math.pi / 180, dl = (kaabaLon - p.longitude) * math.pi / 180; final y = math.sin(dl), x = math.cos(a) * math.tan(b) - math.sin(a) * math.cos(dl); if (mounted) setState(() => bearing = (math.atan2(y, x) * 180 / math.pi + 360) % 360); } catch (_) { if (mounted) setState(() => bearing = 0); }
  }
  @override
  Widget build(BuildContext context) {
    final angle = (bearing - (heading ?? 0)) * math.pi / 180;
    return ListView(padding: const EdgeInsets.all(20), children: [const PageHeading(title: 'اتجاه القبلة', subtitle: 'اتجه نحو الكعبة المشرفة'), const SizedBox(height: 38), Center(child: Container(width: 260, height: 260, decoration: BoxDecoration(shape: BoxShape.circle, color: navyCard, border: Border.all(color: gold.withOpacity(.5), width: 2), boxShadow: [BoxShadow(color: gold.withOpacity(.08), blurRadius: 25)]), child: Stack(alignment: Alignment.center, children: [const Icon(Icons.explore_outlined, color: Color(0x557D94A8), size: 220), Transform.rotate(angle: angle, child: const Icon(Icons.navigation, color: gold, size: 105)), const Positioned(top: 15, child: Text('N', style: TextStyle(color: ivory70, fontWeight: FontWeight.bold)))]))), const SizedBox(height: 25), Center(child: Text('اتجاه القبلة: ${bearing.toStringAsFixed(0)}°', style: const TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold))), const SizedBox(height: 10), const Text('تأكد من معايرة بوصلة الهاتف وإبعاد الجهاز عن المعادن ومصادر التشويش. إذا لم تتوفر البوصلة فقد لا يتحرك المؤشر.', textAlign: TextAlign.center, style: TextStyle(color: ivory70, height: 1.8)), const SizedBox(height: 15), OutlinedButton.icon(onPressed: _loadBearing, icon: const Icon(Icons.my_location), label: const Text('تحديث الموقع'))]);
  }
}

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [const PageHeading(title: 'المزيد', subtitle: 'معلومات وخدمات إسلامية'), const SizedBox(height: 18), const InfoTile(icon: Icons.calendar_month, title: 'التاريخ اليوم', detail: 'ميلادي: ${''}يعرض تاريخ الجهاز الحالي'), const InfoTile(icon: Icons.notifications_active_outlined, title: 'التنبيهات', detail: 'إعداد تنبيهات الأذكار والأوقات سيضاف في التحديث التالي'), const InfoTile(icon: Icons.menu_book_outlined, title: 'مصادر المحتوى', detail: 'تحقق من النصوص الشرعية بالرجوع إلى المصحف والمصادر المعتمدة.'), const SizedBox(height: 20), const Center(child: Text('للمسلم • الإصدار 1.0.0', style: TextStyle(color: gold))) ]);
}

class InfoTile extends StatelessWidget {
  final IconData icon; final String title, detail;
  const InfoTile({super.key, required this.icon, required this.title, required this.detail});
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: navyCard, borderRadius: BorderRadius.circular(17)), child: Row(children: [Icon(icon, color: gold, size: 27), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: ivory, fontWeight: FontWeight.bold)), const SizedBox(height: 5), Text(detail, style: const TextStyle(color: ivory70, height: 1.6))]))]));
}

class PageHeading extends StatelessWidget {
  final String title, subtitle;
  const PageHeading({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: gold, fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: ivory70, fontSize: 14))]);
}