import 'lake.dart';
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
  int range = 7;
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
    final style = (data['profile']?['tag'] as int?) ?? 0;
    final dates = List.generate(
      range,
      (i) => date(DateTime(now.year, now.month, now.day - range + 1 + i)),
    );
    final vals = dates
        .map((d) => (data[d]?['weight'] as num?)?.toDouble())
        .toList();
    final chart = panel([
      ListTile(
        title: const Text(
          '体重の推移',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: DropdownButton<int>(
          value: range,
          underline: const SizedBox(),
          items: [
            for (final n in [7, 30])
              DropdownMenuItem(value: n, child: Text('過去$n日間')),
          ],
          onChanged: (v) => setState(() => range = v!),
        ),
      ),
      if (vals.every((v) => v == null))
        const Padding(
          padding: EdgeInsets.only(bottom: 20),
          child: Text('体重を記録するとここに表示されます'),
        )
      else
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 16, 12),
          child: Column(
            children: [
              SizedBox(
                height: 84,
                width: double.infinity,
                child: CustomPaint(painter: Trend(vals)),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 34),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final i in [0, range ~/ 2, range - 1])
                      Text(dates[i].substring(5).replaceAll('-', '/')),
                  ],
                ),
              ),
            ],
          ),
        ),
    ]);
    final checks = panel([
      ListTile(
        leading: SizedBox.square(
          dimension: 32,
          child: CircularProgressIndicator(
            value: done / habits.length,
            color: green,
            backgroundColor: const Color(0xffdeefe1),
          ),
        ),
        title: Text(
          '今日の習慣  $done / 6',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: tab == 0
            ? TextButton(
                onPressed: () => setState(() => tab = 1),
                child: const Text('すべて見る'),
              )
            : null,
      ),
      for (final h in habits.take(tab == 0 ? 3 : 6))
        CheckboxListTile(
          secondary: Icon(
            [
              Icons.bedtime_outlined,
              Icons.local_bar_outlined,
              Icons.restaurant,
              Icons.water_drop_outlined,
              Icons.directions_walk,
              Icons.hotel,
            ][habits.indexOf(h)],
            color: green,
          ),
          title: Text(h, style: const TextStyle(fontSize: 14)),
          checkboxShape: const CircleBorder(),
          value: row[h] == true,
          onChanged: busy ? null : (v) => save(day, {...row, h: v}),
        ),
    ]);
    final lake = Lake(
      style: style,
      done: done,
      stats: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '今日の体重',
            style: TextStyle(
              color: green,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          FittedBox(
            child: Text(
              weight == null ? '― kg' : '$weight kg',
              style: const TextStyle(
                fontSize: 36,
                color: green,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          InkWell(
            onTap: () => input('profile', 'goal', '目標体重', 'kg', 999),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Text(goal == null ? '＋ 目標を設定' : '目標 $goal kg'),
            ),
          ),
          if (goal != null && weight != null)
            Text('差 ${(weight - goal).abs().toStringAsFixed(1)} kg'),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: green,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onPressed: busy
                ? null
                : () => input(day, 'weight', '体重', 'kg', 999),
            child: Text(weight == null ? '＋ 記録する' : '記録を編集'),
          ),
        ],
      ),
    );
    Widget tile(
      String field,
      String label,
      String unit,
      num limit,
      IconData icon,
      Color color,
    ) {
      final x = row[field];
      final mins = x == null ? 0 : (x * 60).round();
      return Expanded(
        child: panel([
          InkWell(
            onTap: busy ? null : () => input(day, field, label, unit, limit),
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label),
                        FittedBox(
                          child: Text(
                            x == null
                                ? '＋ 入力'
                                : field == 'sleep'
                                ? '${mins ~/ 60}時間${mins % 60}分'
                                : '$x 歩',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ]),
      );
    }

    final metrics = Row(
      children: [
        tile(
          'sleep',
          '睡眠',
          '時間',
          24,
          Icons.nightlight_round,
          const Color(0xff8485dc),
        ),
        const SizedBox(width: 10),
        tile(
          'steps',
          '歩数',
          '歩',
          999999,
          Icons.directions_walk,
          const Color(0xffe88840),
        ),
      ],
    );
    final pages = <List<Widget>>[
      [lake, const SizedBox(height: 12), metrics, chart, checks],
      [checks, Lake(style: style, done: done)],
      [
        chart,
        const Text('直近7日間 ・ 日付を選んで修正'),
        panel([
          for (final d in week)
            Builder(
              builder: (_) {
                final r = data[d] ?? {};
                final n = habits.where((h) => r[h] == true).length;
                return ExpansionTile(
                  title: Text('${d.substring(5)}   習慣 $n / 6'),
                  subtitle: Text(
                    r['weight'] == null ? '体重未記録' : "${r['weight']} kg",
                  ),
                  children: [
                    metric(d, 'weight', '体重', 'kg', 999),
                    metric(d, 'sleep', '睡眠', '時間', 24),
                    metric(d, 'steps', '歩数', '歩', 999999),
                  ],
                );
              },
            ),
        ]),
      ],
      [
        Lake(style: style, done: done),
        const SizedBox(height: 12),
        const Text('茶々をタップしてお手。連続で触ると…？\n長押しでお昼寝、横に払うとボール遊び。'),
        const SizedBox(height: 12),
        const Text('首輪の飾り  ・  無料'),
        Wrap(
          spacing: 6,
          children: [
            for (int i = 0; i < 3; i++)
              ChoiceChip(
                label: Text(['なし', 'お花', '星'][i]),
                selected: style == i,
                onSelected: busy
                    ? null
                    : (_) => save('profile', {...?data['profile'], 'tag': i}),
              ),
          ],
        ),
        const SizedBox(height: 12),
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
          appBar: AppBar(
            title: FittedBox(
              child: Text(
                tab == 0 ? 'Chacha Health' : labels[tab],
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${now.month}月${now.day}日（${'月火水木金土日'[now.weekday - 1]}）',
                ),
              ),
            ],
          ),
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
