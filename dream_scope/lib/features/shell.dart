import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../core/surfaces.dart';
import '../core/landscape.dart';
import '../data/store.dart';
import '../domain/dream.dart';
import 'editor.dart';
import 'detail.dart';
import 'universe.dart';

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override ConsumerState<Shell> createState() => _ShellState();
}
class _ShellState extends ConsumerState<Shell> {
  int tab = 0;
  String query = '', filter = 'All';
  bool lucidOnly = false, oldestFirst = false;
  final search = TextEditingController();
  @override void dispose() { search.dispose(); super.dispose(); }
  void capture() => Navigator.push(context, MaterialPageRoute(builder: (_) => const DreamEditor()));
  void open(Dream d) => Navigator.push(context, MaterialPageRoute(builder: (_) => DreamDetail(id: d.id)));
  void select(int i) => setState(() => tab = i);
  @override Widget build(BuildContext context) {
    final dreams = ref.watch(dreamsProvider);
    const destinations = [NavigationDestination(icon: Icon(Icons.nightlight_outlined), selectedIcon: Icon(Icons.nightlight_round), label: 'Today'), NavigationDestination(icon: Icon(Icons.public), label: 'Universe'), NavigationDestination(icon: Icon(Icons.book_outlined), selectedIcon: Icon(Icons.book), label: 'Journal'), NavigationDestination(icon: Icon(Icons.insights), label: 'Insights')];
    return Scaffold(
      appBar: AppBar(title: const Row(children: [Icon(Icons.blur_circular, color: aurora, size: 30), SizedBox(width: 10), Text('DreamScape', style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: -.5))]),
        actions: [IconButton(tooltip: 'About and privacy', onPressed: () => showAboutDialog(context: context, applicationName: 'DreamScape', applicationVersion: '1.1.0', children: const [Text('Dreams are stored on this device. No account or network is required. Local storage is not encrypted by this app. Insights describe your entries, not psychological diagnoses.')]), icon: const Icon(Icons.info_outline))]),
      body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: IndexedStack(index: tab, children: [TickerMode(enabled: tab == 0, child: home(dreams)), TickerMode(enabled: tab == 1, child: Universe(dreams: dreams)), journal(dreams), insights(dreams)])))),
      floatingActionButton: tab == 2 ? FloatingActionButton.extended(onPressed: capture, icon: const Icon(Icons.add), label: const Text('New dream')) : null,
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: select, destinations: destinations),
    );
  }
  Widget home(List<Dream> dreams) => ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 30), children: [
    const Text('THE UNIVERSE WITHIN', style: TextStyle(color: aurora, letterSpacing: 3, fontSize: 11, fontWeight: FontWeight.w600)),
    const SizedBox(height: 12), const SectionHeading(title: 'Every dream is a\nworld of its own.', subtitle: 'A private space for the extraordinary.'), const SizedBox(height: 24),
    ClipRRect(borderRadius: BorderRadius.circular(28), child: SizedBox(height: 290, child: Stack(fit: StackFit.expand, children: [const Landscape(), const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xf0090b16)]))), Positioned(left: 22, right: 22, bottom: 22, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('01  /  DREAM CAPTURE', style: TextStyle(color: aurora, fontSize: 11, letterSpacing: 2)), const SizedBox(height: 8), const Text('What did you dream?', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600)), const SizedBox(height: 6), const Text('Give a fleeting memory a place to live.'), const SizedBox(height: 16), FilledButton.icon(onPressed: capture, icon: const Icon(Icons.add), label: const Text('Capture a dream'))]))]))),
    const SizedBox(height: 18), Row(children: [Expanded(child: metric('Dreams', '${dreams.length}', Icons.auto_awesome)), const SizedBox(width: 8), Expanded(child: metric('Portals', '${dreams.fold<int>(0, (n,d) => n+d.portals.length) ~/ 2}', Icons.link)), const SizedBox(width: 8), Expanded(child: metric('Symbols', '${recurringTags(dreams).length}', Icons.bubble_chart))]),
    const SizedBox(height: 18), DreamPanel(child: Row(children: [const Icon(Icons.public, color: lavender, size: 36), const SizedBox(width: 14), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Your personal cosmos', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)), Text('Explore memories and connections', style: TextStyle(color: muted, fontSize: 12))])), IconButton(tooltip: 'Explore universe', onPressed: () => select(1), icon: const Icon(Icons.arrow_forward))])),
    const SizedBox(height: 26), Row(children: [Expanded(child: Text('Recent memories', style: Theme.of(context).textTheme.titleLarge)), TextButton(onPressed: () => select(2), child: const Text('View all'))]),
    if (dreams.isEmpty) empty('Your story starts here', 'Capture your first dream to begin building your universe.', Icons.nights_stay_outlined),
    for (final d in dreams.take(3)) dreamTile(d),
  ]);
  Widget metric(String label, String value, IconData icon) => DreamPanel(padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6), child: Column(children: [Icon(icon, color: aurora, size: 21), const SizedBox(height: 8), Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)), Text(label, style: const TextStyle(fontSize: 11, color: muted), maxLines: 1)]));
  Widget empty(String title, String message, IconData icon) => DreamPanel(child: Column(children: [Icon(icon, color: lavender, size: 36), const SizedBox(height: 12), Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 6), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: muted))]));
  Widget dreamTile(Dream d) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Material(color: panel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: outline)), clipBehavior: Clip.antiAlias, child: InkWell(onTap: () => open(d), child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [Container(width: 54, height: 64, decoration: BoxDecoration(gradient: LinearGradient(colors: [realmColor(d.realm).withValues(alpha: .26), ink]), borderRadius: BorderRadius.circular(14)), child: Icon(realmIcon(d.realm), color: realmColor(d.realm))), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(d.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)), const SizedBox(height: 3), Text(d.story, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted)), const SizedBox(height: 5), Text('${d.mood} · ${d.date.toLocal().toString().split(' ').first}${d.lucid ? ' · Lucid' : ''}', style: TextStyle(fontSize: 11, color: realmColor(d.realm)))])), const Icon(Icons.chevron_right, color: muted)])))));
  Widget journal(List<Dream> dreams) {
    final visible = dreams.where((d) => (filter == 'All' || d.mood == filter) && (!lucidOnly || d.lucid) && '${d.title} ${d.story} ${d.tags.join(' ')}'.toLowerCase().contains(query.toLowerCase())).toList()..sort((a,b) => oldestFirst ? a.date.compareTo(b.date) : b.date.compareTo(a.date));
    return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 110), children: [const SectionHeading(title: 'Dream journal', subtitle: 'Fragments of your sleeping world.'), const SizedBox(height: 20), TextField(controller: search, onChanged: (v) => setState(() => query = v), decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search dreams or symbols', suffixIcon: query.isEmpty ? null : IconButton(tooltip: 'Clear search', onPressed: () {search.clear(); setState(() => query = '');}, icon: const Icon(Icons.close)))), const SizedBox(height: 14), Wrap(spacing: 8, runSpacing: 4, children: [for (final mood in ['All', ...moods]) ChoiceChip(label: Text(mood), selected: filter == mood, onSelected: (_) => setState(() => filter = mood)), FilterChip(label: const Text('Lucid only'), selected: lucidOnly, onSelected: (v) => setState(() => lucidOnly = v))]), const SizedBox(height: 12), Row(children: [Expanded(child: Text('${visible.length} memories', style: const TextStyle(color: muted))), TextButton.icon(onPressed: () => setState(() => oldestFirst = !oldestFirst), icon: const Icon(Icons.sort), label: Text(oldestFirst ? 'Oldest first' : 'Newest first'))]), if (visible.isEmpty) empty('No memories found', 'Try a different filter or capture a new dream.', Icons.search_off), for (final d in visible) dreamTile(d)]);
  }
  Widget insights(List<Dream> dreams) {
    final tags = recurringTags(dreams).entries.toList()..sort((a,b) => b.value.compareTo(a.value));
    final count = dreams.length, lucid = dreams.where((d) => d.lucid).length;
    final now = DateTime.now();
    final days = List.generate(7, (i) => DateTime(now.year, now.month, now.day - 6 + i));
    final activity = days.map((day) => dreams.where((d) {final date = d.date.toLocal(); return date.year == day.year && date.month == day.month && date.day == day.day;}).length).toList();
    final peak = activity.fold<int>(1, (a,b) => a > b ? a : b);
    return ListView(padding: const EdgeInsets.fromLTRB(20,12,20,30), children: [const SectionHeading(title: 'Patterns & echoes', subtitle: 'Discover trends in your recorded memories.'), const SizedBox(height: 20), Row(children: [Expanded(child: metric('Lucid dreams', '$lucid', Icons.visibility_outlined)), const SizedBox(width: 10), Expanded(child: metric('Avg. clarity', count == 0 ? '—' : (dreams.fold<int>(0,(n,d) => n+d.clarity)/count).toStringAsFixed(1), Icons.stars_outlined))]), const SizedBox(height: 16), DreamPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Last 7 days', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 6), Text('${activity.fold<int>(0,(a,b)=>a+b)} recorded dreams', style: const TextStyle(color: muted)), const SizedBox(height: 18), Row(crossAxisAlignment: CrossAxisAlignment.end, children: [for (var i=0;i<7;i++) Expanded(child: Column(children: [Text('${activity[i]}', style: const TextStyle(fontSize: 11)), const SizedBox(height: 5), Container(height: 80, width: 22, alignment: Alignment.bottomCenter, decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(8)), child: Container(height: activity[i] == 0 ? 3 : 80 * activity[i]/peak, decoration: BoxDecoration(color: activity[i] == 0 ? outline : aurora, borderRadius: BorderRadius.circular(8)))), const SizedBox(height: 7), Text('${days[i].day}', style: const TextStyle(color: muted, fontSize: 11))]))])])), const SizedBox(height: 16), DreamPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Emotional spectrum', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 16), for (final mood in moods) bar(mood, dreams.where((d)=>d.mood==mood).length, count)])), const SizedBox(height: 16), DreamPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Recurring symbols', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 12), if (!tags.any((t)=>t.value>1)) const Text('Record a symbol in multiple dreams to reveal a pattern.', style: TextStyle(color: muted)), for (final t in tags.where((t)=>t.value>1)) bar(t.key,t.value,count)])), const SizedBox(height: 14), const Text('Insights are descriptive, not predictions or psychological diagnoses.', style: TextStyle(color: muted, fontSize: 12))]);
  }
  Widget bar(String label,int n,int total) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(children: [Row(children: [Expanded(child: Text(label)), Text('$n', style: const TextStyle(color: muted))]), const SizedBox(height: 7), ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: total==0 ? 0 : (n/total).clamp(0.0,1.0).toDouble(), minHeight: 8, backgroundColor: ink, color: aurora))]));
}
