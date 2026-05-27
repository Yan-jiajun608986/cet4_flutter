import 'auth_screen.dart';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, required this.username});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  static const _tabs = [
    {'icon': Icons.menu_book_rounded, 'label': '学习'},
    {'icon': Icons.list_alt_rounded, 'label': '词库'},
    {'icon': Icons.bar_chart_rounded, 'label': '统计'},
    {'icon': Icons.person_rounded, 'label': '我的'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('📖 四级背单词', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1)), centerTitle: true, backgroundColor: const Color(0xFF4f46e5), foregroundColor: Colors.white),
      body: IndexedStack(
        index: _tab,
        children: [
          StudyTab(username: widget.username, key: const ValueKey('study')),
          WordBankTab(username: widget.username, key: const ValueKey('wordbank')),
          StatsTab(username: widget.username, key: const ValueKey('stats')),
          ProfileTab(username: widget.username, onLogout: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen())), key: const ValueKey('profile')),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4f46e5),
        unselectedItemColor: Colors.grey,
        items: _tabs.map((t) => BottomNavigationBarItem(
          icon: Icon(t['icon'] as IconData),
          label: t['label'] as String,
        )).toList(),
      ),
    );
  }
}

// ========== STUDY TAB ==========
class StudyTab extends StatefulWidget {
  final String username;
  const StudyTab({super.key, required this.username});
  @override
  State<StudyTab> createState() => _StudyTabState();
}

class _StudyTabState extends State<StudyTab> {
  List<Map<String, dynamic>> _words = [];
  int _idx = 0;
  bool _flipped = false;
  bool _done = false;
  final _db = DatabaseHelper();

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final w = await _db.getUnlearnedWords(widget.username);
    setState(() { _words = w; _idx = 0; _flipped = false; _done = w.isEmpty; });
  }

  void _answer(String result) async {
    if (_words.isEmpty) return;
    final w = _words[_idx];
    await _db.updateWordStatus(widget.username, w['english'] as String, result);
    final today = DateTime.now();
    final key = '${today.year}-${today.month.toString().padLeft(2,'0')}-${today.day.toString().padLeft(2,'0')}';
    await _db.updateDailyRecord(widget.username, key, 1, 1);
    if (_idx + 1 >= _words.length) {
      setState(() => _done = true);
    } else {
      setState(() { _idx++; _flipped = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('🎉', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 16),
        Text(_words.isEmpty ? '全部掌握！' : '本轮完成！', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.grey)),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _load, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4f46e5), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), child: const Text('继续学习', style: TextStyle(fontSize: 16))),
      ]),
    );

    if (_words.isEmpty) return const Center(child: Text('🎉 全部掌握！去词库添加新单词吧', style: TextStyle(fontSize: 16, color: Colors.grey)));

    final w = _words[_idx];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Text('第 ${_idx + 1} / ${_words.length} 个', style: const TextStyle(fontSize: 13, color: Colors.grey)),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: _idx / _words.length, backgroundColor: const Color(0xFFe5e7eb), color: const Color(0xFF4f46e5)),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () { if (!_flipped) setState(() => _flipped = true); },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            width: double.infinity,
            height: 360,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(colors: _flipped ? [const Color(0xFFf093fb), const Color(0xFFf5576c)] : [const Color(0xFF667eea), const Color(0xFF764ba2)]),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 4))],
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _flipped ? _buildBack(w) : _buildFront(w),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _actionBtn('🔄 再来一次', const Color(0xFFf59e0b), const Color(0xFFfff7ed), () => _answer('learning'))),
          const SizedBox(width: 12),
          Expanded(child: _actionBtn('✅ 我会了', const Color(0xFF10b981), const Color(0xFFecfdf5), () => _answer('mastered'))),
        ]),
      ]),
    );
  }

  Widget _buildFront(Map<String, dynamic> w) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(w['english'] as String, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white)),
      if (w['phonetic'] != null && (w['phonetic'] as String).isNotEmpty)
        Text(w['phonetic'] as String, style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.8))),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)), child: const Text('👇 点击翻转', style: TextStyle(fontSize: 13, color: Colors.white))),
    ]);
  }

  Widget _buildBack(Map<String, dynamic> w) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(w['chinese'] as String, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
      if (w['phonetic'] != null && (w['phonetic'] as String).isNotEmpty)
        Text(w['phonetic'] as String, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.8))),
      if (w['quote'] != null && (w['quote'] as String).isNotEmpty) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('💬 "${w['quote']}"', style: const TextStyle(fontSize: 13, color: Colors.white, fontStyle: FontStyle.italic, height: 1.6)),
            if (w['quoteSource'] != null && (w['quoteSource'] as String).isNotEmpty)
              Text('🏷️ ${w['quoteSource']}', style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.7))),
          ]),
        ),
      ],
    ]);
  }

  Widget _actionBtn(String text, Color color, Color bg, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withValues(alpha: 0.3))),
        child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
      ),
    );
  }
}

// ========== WORD BANK TAB ==========
class WordBankTab extends StatefulWidget {
  final String username;
  const WordBankTab({super.key, required this.username});
  @override
  State<WordBankTab> createState() => _WordBankTabState();
}

class _WordBankTabState extends State<WordBankTab> {
  final _db = DatabaseHelper();
  List<Map<String, dynamic>> _all = [];
  List<Map<String, dynamic>> _filtered = [];
  final _searchCtrl = TextEditingController();

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final words = await _db.getUserWords(widget.username);
    setState(() { _all = words; _filter(); });
  }

  void _filter() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() { _filtered = q.isEmpty ? _all : _all.where((w) => '${w['english']}'.toLowerCase().contains(q) || '${w['chinese']}'.contains(q)).toList(); });
  }

  String _statusLabel(String s) => s == 'mastered' ? '✅ 已掌握' : s == 'learning' ? '📖 学习中' : '🔒 未学';
  Color _statusColor(String s) => s == 'mastered' ? const Color(0xFFd1fae5) : s == 'learning' ? const Color(0xFFfef3c7) : const Color(0xFFf3f4f6);
  Color _statusText(String s) => s == 'mastered' ? Colors.green : s == 'learning' ? Colors.orange : Colors.grey;

  Future<void> _addWord() async {
    final englishCtrl = TextEditingController();
    final chineseCtrl = TextEditingController();
    final phoneticCtrl = TextEditingController();
    final quoteCtrl = TextEditingController();
    final sourceCtrl = TextEditingController();
    final quoteCnCtrl = TextEditingController();

    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('➕ 添加新单词'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        _dialogField('英文', englishCtrl),
        _dialogField('中文', chineseCtrl),
        _dialogField('音标（可选）', phoneticCtrl),
        _dialogField('名言/台词（可选）', quoteCtrl),
        _dialogField('出处（可选）', sourceCtrl),
        _dialogField('名言翻译（可选）', quoteCnCtrl),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
        ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('添加')),
      ],
    ));
    if (ok == true) {
      final e = englishCtrl.text.trim();
      final c = chineseCtrl.text.trim();
      if (e.isNotEmpty && c.isNotEmpty) {
        await _db.addWord(widget.username, e, c, phoneticCtrl.text.trim(), quoteCtrl.text.trim(), sourceCtrl.text.trim(), quoteCnCtrl.text.trim());
        _load();
      }
    }
  }

  Widget _dialogField(String label, TextEditingController ctrl) {
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: TextField(controller: ctrl, decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))));
  }

  @override
  Widget build(BuildContext context) {
    final mastered = _all.where((w) => w['status'] == 'mastered').length;
    final learning = _all.where((w) => w['status'] == 'learning').length;
    return Stack(
      children: [
        Column(children: [
          Padding(padding: const EdgeInsets.all(12), child: TextField(controller: _searchCtrl, onChanged: (_) => _filter(), decoration: InputDecoration(hintText: '🔍 搜索单词...', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFe5e7eb))), contentPadding: const EdgeInsets.symmetric(vertical: 12)))),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [
            _chip('全部 ${_all.length}'), const SizedBox(width: 6),
            _chip('✅ $mastered 已掌握'), const SizedBox(width: 6),
            _chip('📖 $learning 学习中'), const SizedBox(width: 6),
            _chip('🔒 ${_all.length - mastered - learning} 未学'),
          ])),
          Expanded(child: _filtered.isEmpty ? const Center(child: Text('没有匹配的单词', style: TextStyle(color: Colors.grey))) : ListView.builder(padding: const EdgeInsets.all(12), itemCount: _filtered.length, itemBuilder: (_, i) {
            final w = _filtered[i];
            final s = w['status'] as String;
            return Card(
              child: ListTile(
                title: RichText(text: TextSpan(children: [TextSpan(text: w['english'] as String, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.black)), TextSpan(text: ' ${w['phonetic'] ?? ''}', style: const TextStyle(fontSize: 12, color: Colors.grey))])),
                subtitle: Text(w['chinese'] as String, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: _statusColor(s), borderRadius: BorderRadius.circular(12)), child: Text(_statusLabel(s), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _statusText(s)))),
              ),
            );
          })),
        ]),
        Positioned(bottom: 80, right: 20, child: FloatingActionButton(onPressed: _addWord, backgroundColor: const Color(0xFF4f46e5), child: const Icon(Icons.add, size: 28))),
      ],
    );
  }

  Widget _chip(String text) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFe5e7eb))), child: Text(text, style: const TextStyle(fontSize: 11)));
}

// ========== STATS TAB ==========
class StatsTab extends StatefulWidget {
  final String username;
  const StatsTab({super.key, required this.username});
  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  final _db = DatabaseHelper();
  Map<String, dynamic>? _stats;
  List<Map<String, dynamic>> _words = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = await _db.getUserStats(widget.username);
    final w = await _db.getUserWords(widget.username);
    setState(() { _stats = s; _words = w; });
  }

  @override
  Widget build(BuildContext context) {
    if (_stats == null) return const SizedBox();
    final today = DateTime.now();
    final key = '${today.year}-${today.month.toString().padLeft(2,'0')}-${today.day.toString().padLeft(2,'0')}';
    Map<String, dynamic> records = {};
    try { records = Map<String, dynamic>.from(_stats!['dailyRecords'] is Map ? _stats!['dailyRecords'] : {}); } catch (_) {}
    final todayRec = records[key] ?? {'count': 0, 'duration': 0};
    final mastered = _words.where((w) => w['status'] == 'mastered').length;
    final unlearned = _words.where((w) => w['status'] != 'mastered').length;
    final streak = _stats!['streak'] ?? 0;

    return SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
      GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.5, crossAxisSpacing: 12, mainAxisSpacing: 12, children: [
        _statCard('今日已学', '${todayRec['count'] ?? 0}', '个单词', const [Color(0xFF667eea), Color(0xFF764ba2)]),
        _statCard('累计掌握', '$mastered', '个单词', const [Color(0xFFf093fb), Color(0xFFf5576c)]),
        _statCard('学习时长', '${todayRec['duration'] ?? 0}', '分钟', const [Color(0xFF4facfe), Color(0xFF00f2fe)]),
        _statCard('剩余未学', '$unlearned', '个单词', const [Color(0xFF43e97b), Color(0xFF38f9d7)]),
      ]),
      const SizedBox(height: 20),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('📅 打卡热力图', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        _buildHeatmap(records),
        const SizedBox(height: 8),
        Text('🔥 连续打卡 $streak 天', textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      ]))),
    ]));
  }

  Widget _buildHeatmap(Map<String, dynamic> records) {
    final now = DateTime.now();
    final dayWidgets = <Widget>[];
    final weekDays = ['一','二','三','四','五','六','日'];
    final startDow = now.subtract(const Duration(days: 27)).weekday;

    for (int i = 0; i < startDow - 1; i++) {
      dayWidgets.add(const SizedBox());
    }

    for (int i = 27; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      final k = '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
      int count = 0;
      try { count = records[k]?['count'] ?? 0; } catch (_) {}
      Color color;
      if (count == 0) { color = const Color(0xFFebedf0); }
      else if (count < 10) { color = const Color(0xFFc6e48b); }
      else if (count < 20) { color = const Color(0xFF7bc96f); }
      else if (count < 40) { color = const Color(0xFF239a3b); }
      else { color = const Color(0xFF196127); }
      dayWidgets.add(Container(
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        alignment: Alignment.center,
        child: Text('${d.day}', style: TextStyle(fontSize: 9, color: count >= 20 ? Colors.white : Colors.grey)),
      ));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: weekDays.map((d) => SizedBox(width: 20, child: Text(d, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.grey)))).toList()),
      const SizedBox(height: 4),
      Wrap(spacing: 3, runSpacing: 3, children: dayWidgets.map((w) => SizedBox(width: 24, height: 24, child: w)).toList()),
    ]);
  }

  Widget _statCard(String label, String value, String unit, List<Color> colors) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: LinearGradient(colors: colors)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85))),
        Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
        Text(unit, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.75))),
      ]),
    );
  }
}

// ========== PROFILE TAB ==========
class ProfileTab extends StatefulWidget {
  final String username;
  final VoidCallback onLogout;
  const ProfileTab({super.key, required this.username, required this.onLogout});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _db = DatabaseHelper();
  int _streak = 0;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = await _db.getUserStats(widget.username);
    setState(() => _streak = s['streak'] ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      Container(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)])),
        child: Column(children: [
          Container(width: 64, height: 64, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), shape: BoxShape.circle), child: const Center(child: Text('😊', style: TextStyle(fontSize: 32)))),
          const SizedBox(height: 10),
          Text(widget.username, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          Text('已坚持学习 $_streak 天', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.8))),
        ]),
      ),
      _menuItem(Icons.upload_file, '导出数据备份', () async {
        final words = await _db.getUserWords(widget.username);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('数据导出为 JSON 文件')));
      }),
      _menuItem(Icons.download, '导入数据恢复', () {}),
      _menuItem(Icons.flag, '每日目标设置', () async {
        final ctrl = TextEditingController(text: '20');
        final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('每日背词目标'), content: TextField(controller: ctrl, keyboardType: TextInputType.number), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')), ElevatedButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('确定'))]));
        if (value != null) { await _db.updateDailyGoal(widget.username, int.tryParse(value) ?? 20); }
      }),
      _menuItem(Icons.refresh, '重置学习进度', () async {
        final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('确认'), content: const Text('确定重置所有单词进度？'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('确定'))]));
        if (ok == true) { await _db.resetUserWords(widget.username); }
      }),
      _menuItem(Icons.logout, '退出登录', widget.onLogout, red: true),
    ]);
  }

  Widget _menuItem(IconData icon, String label, VoidCallback onTap, {bool red = false}) {
    return ListTile(leading: Icon(icon, color: red ? Colors.red : null), title: Text(label, style: TextStyle(color: red ? Colors.red : null)), onTap: onTap);
  }
}

