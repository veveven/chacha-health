import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

const habits = [
  '寝る直前の食事を控えた',
  'お酒を飲まなかった',
  '食事のバランスを意識した',
  'こまめに水分をとった',
  '体を動かした',
  '睡眠時間を確保した',
];
const labels = ['ホーム', '習慣', '記録', '冒険', '設定'];
const icons = [
  Icons.home_outlined,
  Icons.task_alt,
  Icons.bar_chart,
  Icons.landscape_outlined,
  Icons.tune,
];
String date(DateTime d) => d.toIso8601String().substring(0, 10);
int points(Map data) => data.entries
    .where((e) => e.key != 'profile')
    .fold<int>(
      0,
      (s, e) => s + (e.value as Map).values.where((v) => v == true).length,
    );
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final db = await openDatabase(
      'health.db',
      version: 1,
      onCreate: (db, v) => db.execute(
        'CREATE TABLE journal(day TEXT PRIMARY KEY, body TEXT NOT NULL)',
      ),
    );
    final data = {
      for (final row in await db.query('journal'))
        row['day'] as String:
            jsonDecode(row['body'] as String) as Map<String, dynamic>,
    };
    runApp(
      Health(data, (day, row) async {
        await db.insert('journal', {
          'day': day,
          'body': jsonEncode(row),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }),
    );
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('記録を開けません。空き容量を確認してください。'))),
      ),
    );
  }
}

typedef RowData = Map<String, dynamic>;

class Health extends StatefulWidget {
  final Map<String, RowData> data;
  final Future<void> Function(String, RowData) write;
  const Health(this.data, this.write, {super.key});
  @override
  State<Health> createState() => _Health();
}

class _Health extends State<Health> {
  final nav = GlobalKey<NavigatorState>();
  final messenger = GlobalKey<ScaffoldMessengerState>();
  int tab = 0;
  bool busy = false;
  String day = date(DateTime.now());
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 5), (_) {
      final d = date(DateTime.now());
      if (d != day) setState(() => day = d);
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  Future<void> save(String key, RowData row) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.write(key, row);
      if (mounted) setState(() => widget.data[key] = row);
    } catch (_) {
      if (mounted)
        messenger.currentState?.showSnackBar(
          const SnackBar(content: Text('保存できませんでした。再度お試しください。')),
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> input(
    String key,
    String field,
    String title,
    String unit,
    num limit,
  ) async {
    String val = widget.data[key]?[field]?.toString() ?? '';
    String? error;
    final result = await showDialog<String>(
      context: nav.currentContext!,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text(title),
          content: TextFormField(
            initialValue: val,
            autofocus: true,
            onChanged: (s) => val = s.trim(),
            keyboardType: TextInputType.numberWithOptions(
              decimal: field != 'steps',
            ),
            decoration: InputDecoration(suffixText: unit, errorText: error),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('戻る'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, ''),
              child: const Text('消去'),
            ),
            FilledButton(
              onPressed: () {
                final x = num.tryParse(val);
                if (x == null ||
                    !x.isFinite ||
                    x < 0 ||
                    x > limit ||
                    (field == 'steps' && x is! int) ||
                    (x == 0 && field != 'steps' && field != 'sleep')) {
                  refresh(() => error = '入力値を確認してください');
                  return;
                }
                Navigator.pop(ctx, val);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    if (result == null || !mounted) return;
    final row = <String, dynamic>{...?widget.data[key]};
    if (result.isEmpty) {
      row.remove(field);
    } else {
      row[field] = num.parse(result);
    }
    await save(key, row);
  }

  Widget metric(
    String key,
    String field,
    String title,
    String unit,
    num limit,
  ) {
    final x = widget.data[key]?[field];
    return ListTile(
      title: Text(title),
      trailing: Text(
        x == null ? '＋ 入力' : '$x $unit',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xff17624b),
          fontSize: 17,
        ),
      ),
      onTap: busy ? null : () => input(key, field, title, unit, limit),
    );
  }

  Widget panel(List<Widget> children) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 14),
    child: Column(children: children),
  );
  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final row = data[day] ?? <String, dynamic>{};
    final done = habits.where((h) => row[h] == true).length;
    final total = points(data);
    final goal = data['profile']?['goal'];
    final weight = row['weight'];
    final now = DateTime.parse(day);
    final week = List.generate(
      7,
      (i) => date(DateTime(now.year, now.month, now.day - i)),
    );
    final checks = panel([
      for (final h in habits)
        CheckboxListTile(
          title: Text(h),
          value: row[h] == true,
          onChanged: busy ? null : (v) => save(day, {...row, h: v}),
        ),
    ]);
    final metrics = panel([
      metric(day, 'weight', '体重', 'kg', 999),
      metric(day, 'sleep', '睡眠', '時間', 24),
      metric(day, 'steps', '歩数', '歩', 999999),
    ]);
    final header = Container(
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xff155c49),
        borderRadius: BorderRadius.circular(24),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: Colors.white, fontSize: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$day   今日の習慣'),
            Text(
              '$done / ${habits.length}',
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
            LinearProgressIndicator(
              value: done / habits.length,
              color: const Color(0xffffc973),
              backgroundColor: Colors.white24,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 12),
            Text(
              goal == null
                  ? '設定から目標体重を登録できます'
                  : '目標 $goal kg  ${weight == null ? "" : "目標との差 ${(weight - goal).abs().toStringAsFixed(1)} kg"}',
            ),
          ],
        ),
      ),
    );
    final buddy = panel([
      ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: SizedBox.square(
          dimension: 56,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              maxWidth: 168,
              maxHeight: 168,
              child: Image.asset('assets/chacha.webp', width: 168, height: 168),
            ),
          ),
        ),
        title: const Text('茶々からひとこと'),
        subtitle: Text(done == 0 ? 'できたことから記録しよう。' : '今日は$done個できたね。おつかれさま！'),
      ),
    ]);
    final pages = <List<Widget>>[
      [header, metrics, buddy, checks],
      [header, checks],
      [
        const Text('直近7日間  ・  習慣と体重'),
        const SizedBox(height: 12),
        panel([
          for (final d in week)
            Builder(
              builder: (_) {
                final r = data[d] ?? {};
                final n = habits.where((h) => r[h] == true).length;
                return ListTile(
                  title: Text('${d.substring(5)}    $n / ${habits.length}'),
                  subtitle: LinearProgressIndicator(value: n / habits.length),
                  trailing: Text(
                    r['weight'] == null ? '未記録' : "${r['weight']} kg",
                  ),
                );
              },
            ),
        ]),
      ],
      [
        buddy,
        Text('習慣スタンプ  $total 個'),
        const SizedBox(height: 14),
        panel([
          for (final m in {
            0: '森の入口',
            5: '湖畔のキャンプ',
            15: '星空の高原',
            30: '雪山のロッジ',
          }.entries)
            ListTile(
              leading: Icon(
                total >= m.key ? Icons.landscape : Icons.lock_outline,
              ),
              title: Text(m.value),
              subtitle: Text(total >= m.key ? '到着！' : 'あと ${m.key - total} 個'),
            ),
        ]),
        const Text('どの習慣も1日1個。チェックを外すとスタンプも戻ります。'),
      ],
      [
        panel([metric('profile', 'goal', '目標体重', 'kg', 999)]),
        const Text(
          '歩数と睡眠は手入力です。睡眠は7時間30分なら7.5と入力してください。記録は端末内に保存され、アンインストールすると消えます。',
        ),
      ],
    ];
    return MaterialApp(
      navigatorKey: nav,
      scaffoldMessengerKey: messenger,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff17624b)),
        scaffoldBackgroundColor: const Color(0xfff6f6ef),
      ),
      home: Builder(
        builder: (ctx) => Scaffold(
          appBar: AppBar(title: Text(tab == 0 ? 'Chacha Health' : labels[tab])),
          body: ListView(
            key: ValueKey(tab),
            padding: const EdgeInsets.all(16),
            children: pages[tab],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: [
              for (int i = 0; i < 5; i++)
                NavigationDestination(icon: Icon(icons[i]), label: labels[i]),
            ],
          ),
        ),
      ),
    );
  }
}
