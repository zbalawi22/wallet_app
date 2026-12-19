import 'dart:convert';
import 'package:flutter/material.dart';
import 'local_store.dart';

const green = Color(0xFF1E7048);
const softGreen = Color(0xFFE8F4EB);
const red = Color(0xFFB34842);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WalletApp());
}

enum Kind { expense, income }

class Entry {
  Entry({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    required this.kind,
  });
  final String id, title, category;
  final double amount;
  final DateTime date;
  final Kind kind;
  Map<String, dynamic> json() => {
    'id': id,
    'title': title,
    'amount': amount,
    'date': date.toIso8601String(),
    'category': category,
    'kind': kind.name,
  };
  factory Entry.fromJson(Map<String, dynamic> x) => Entry(
    id: x['id'],
    title: x['title'],
    amount: (x['amount'] as num).toDouble(),
    date: DateTime.parse(x['date']),
    category: x['category'],
    kind: x['kind'] == 'income' ? Kind.income : Kind.expense,
  );
}

class Goal {
  Goal({
    required this.id,
    required this.name,
    required this.target,
    this.saved = 0,
  });
  final String id, name;
  final double target, saved;
  Map<String, dynamic> json() => {
    'id': id,
    'name': name,
    'target': target,
    'saved': saved,
  };
  factory Goal.fromJson(Map<String, dynamic> x) => Goal(
    id: x['id'],
    name: x['name'],
    target: (x['target'] as num).toDouble(),
    saved: (x['saved'] as num).toDouble(),
  );
}

class Wallet extends ChangeNotifier {
  double income = 0, savingsTarget = 0;
  List<Entry> entries = [];
  List<Goal> goals = [];
  bool ready = false;
  Future<void> load() async {
    income = double.tryParse((await LocalStore.read('income')) ?? '') ?? 0;
    savingsTarget =
        double.tryParse((await LocalStore.read('target')) ?? '') ?? 0;
    entries = ((jsonDecode((await LocalStore.read('entries')) ?? '[]')) as List)
        .map((x) => Entry.fromJson(x))
        .toList();
    goals = ((jsonDecode((await LocalStore.read('goals')) ?? '[]')) as List)
        .map((x) => Goal.fromJson(x))
        .toList();
    ready = true;
    notifyListeners();
  }

  Future<void> _save() async {
    await LocalStore.write('income', income.toString());
    await LocalStore.write('target', savingsTarget.toString());
    await LocalStore.write(
      'entries',
      jsonEncode(entries.map((x) => x.json()).toList()),
    );
    await LocalStore.write(
      'goals',
      jsonEncode(goals.map((x) => x.json()).toList()),
    );
  }

  List<Entry> get monthly {
    final n = DateTime.now();
    final x = entries
        .where((e) => e.date.year == n.year && e.date.month == n.month)
        .toList();
    x.sort((a, b) => b.date.compareTo(a.date));
    return x;
  }

  double get earned =>
      income +
      monthly
          .where((x) => x.kind == Kind.income)
          .fold(0.0, (a, b) => a + b.amount);
  double get spent => monthly
      .where((x) => x.kind == Kind.expense)
      .fold(0.0, (a, b) => a + b.amount);
  double get balance => earned - spent;
  Future<void> setup(double a, double b) async {
    income = a;
    savingsTarget = b;
    await _save();
    notifyListeners();
  }

  Future<void> add(Entry x) async {
    entries = [...entries, x];
    await _save();
    notifyListeners();
  }

  Future<void> remove(String id) async {
    entries = entries.where((x) => x.id != id).toList();
    await _save();
    notifyListeners();
  }

  Future<void> addGoal(Goal x) async {
    goals = [...goals, x];
    await _save();
    notifyListeners();
  }

  Future<void> fund(Goal g, double amount) async {
    goals = goals
        .map(
          (x) => x.id == g.id
              ? Goal(
                  id: x.id,
                  name: x.name,
                  target: x.target,
                  saved: (x.saved + amount).clamp(0, x.target).toDouble(),
                )
              : x,
        )
        .toList();
    await _save();
    notifyListeners();
  }
}

class Scope extends InheritedNotifier<Wallet> {
  const Scope({super.key, required Wallet wallet, required super.child})
    : super(notifier: wallet);
  static Wallet of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;
}

class WalletApp extends StatefulWidget {
  const WalletApp({super.key});
  @override
  State<WalletApp> createState() => _WalletAppState();
}

class _WalletAppState extends State<WalletApp> {
  final wallet = Wallet();
  @override
  void initState() {
    super.initState();
    wallet.load();
  }

  @override
  Widget build(BuildContext c) => AnimatedBuilder(
    animation: wallet,
    builder: (context, child) => Scope(
      wallet: wallet,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'محفظتي',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green),
          scaffoldBackgroundColor: const Color(0xFFF7FAF7),
        ),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: !wallet.ready
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : wallet.income == 0
            ? const SetupScreen()
            : const Shell(),
      ),
    ),
  );
}

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final income = TextEditingController(), target = TextEditingController();
  @override
  void dispose() {
    income.dispose();
    target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Container(
              height: 82,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 42,
              ),
            ),
            const SizedBox(height: 26),
            const Text(
              'لنبدأ بمحفظتك',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'أدخل دخلك وهدف ادخارك لنرتّب مصاريفك ونحسب المتبقي.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 28),
            MoneyInput(
              controller: income,
              label: 'الدخل الشهري',
              validator: true,
            ),
            const SizedBox(height: 14),
            MoneyInput(
              controller: target,
              label: 'هدف الادخار الشهري (اختياري)',
            ),
            const Spacer(),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: green,
                padding: const EdgeInsets.all(16),
              ),
              onPressed: () async {
                final a = double.tryParse(income.text) ?? 0;
                if (a <= 0) {
                  note(c, 'أدخل دخلك الشهري أولًا.');
                  return;
                }
                await Scope.of(c).setup(a, double.tryParse(target.text) ?? 0);
              },
              child: const Text('دخول إلى محفظتي'),
            ),
          ],
        ),
      ),
    ),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;
  final pages = const [
    HomeScreen(),
    EntriesScreen(),
    AnalysisScreen(),
    ProfileScreen(),
  ];
  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(child: pages[index]),
    floatingActionButton: index < 2
        ? FloatingActionButton.extended(
            backgroundColor: green,
            foregroundColor: Colors.white,
            onPressed: () => Navigator.push(
              c,
              MaterialPageRoute(builder: (_) => const AddScreen()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('إضافة عملية'),
          )
        : null,
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (x) => setState(() => index = x),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'الرئيسية',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'العمليات',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights),
          label: 'التحليل',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'حسابي',
        ),
      ],
    ),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext c) {
    final w = Scope.of(c);
    final rate = w.earned == 0
        ? 0.0
        : (w.balance / w.earned).clamp(0, 1).toDouble();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 100),
      children: [
        const Header(title: 'مرحبًا بك', subtitle: 'محفظتي'),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: green,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'المتبقي هذا الشهر',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 7),
              Text(
                money(w.balance),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'نسبة الادخار',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Text(
                    '${(rate * 100).round()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: rate,
                minHeight: 8,
                color: Colors.white,
                backgroundColor: Colors.white24,
                borderRadius: BorderRadius.circular(8),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Metric(
                label: 'الدخل',
                value: w.earned,
                color: green,
                icon: Icons.south_west,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Metric(
                label: 'المصروف',
                value: w.spent,
                color: red,
                icon: Icons.north_east,
              ),
            ),
          ],
        ),
        Section(
          title: 'هدف الادخار',
          action: 'الأهداف',
          onTap: () => Navigator.push(
            c,
            MaterialPageRoute(builder: (_) => const GoalsScreen()),
          ),
        ),
        SavingCard(wallet: w),
        Section(title: 'أحدث العمليات', action: '', onTap: () {}),
        if (w.monthly.isEmpty)
          const Empty(
            icon: Icons.receipt_long,
            text: 'لم تسجل أي عملية هذا الشهر.',
          )
        else
          ...w.monthly.take(4).map((x) => EntryTile(entry: x)),
      ],
    );
  }
}

class Metric extends StatelessWidget {
  const Metric({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });
  final String label;
  final double value;
  final Color color;
  final IconData icon;
  @override
  Widget build(BuildContext c) => Card(
    elevation: 0,
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          Text(
            money(value),
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  );
}

class SavingCard extends StatelessWidget {
  const SavingCard({super.key, required this.wallet});
  final Wallet wallet;
  @override
  Widget build(BuildContext c) {
    final target = wallet.savingsTarget;
    final p = target == 0
        ? 0.0
        : (wallet.balance / target).clamp(0, 1).toDouble();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: softGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                target == 0 ? 'لم تحدد هدفًا بعد' : 'هدفك: ${money(target)}',
              ),
              Text(
                '${(p * 100).round()}%',
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          LinearProgressIndicator(
            value: p,
            minHeight: 8,
            color: green,
            backgroundColor: const Color(0xFFC9E0D0),
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 7),
          Text(
            target == 0
                ? 'يمكنك تحديد هدف من حسابي.'
                : '${money(wallet.balance.clamp(0, target).toDouble())} من هدفك',
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class EntriesScreen extends StatelessWidget {
  const EntriesScreen({super.key});
  @override
  Widget build(BuildContext c) {
    final w = Scope.of(c);
    return Column(
      children: [
        const Header(title: 'العمليات', subtitle: 'كل حركاتك خلال الشهر'),
        Expanded(
          child: w.monthly.isEmpty
              ? const Empty(
                  icon: Icons.receipt_long,
                  text: 'لا توجد عمليات في هذا الشهر.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
                  itemCount: w.monthly.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (c, i) {
                    final x = w.monthly[i];
                    return Dismissible(
                      key: ValueKey(x.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: red,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                      ),
                      onDismissed: (_) => w.remove(x.id),
                      child: EntryTile(entry: x),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry});
  final Entry entry;
  @override
  Widget build(BuildContext c) {
    final expense = entry.kind == Kind.expense;
    final color = expense ? red : green;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 5),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: .12),
        foregroundColor: color,
        child: Icon(iconFor(entry.category)),
      ),
      title: Text(
        entry.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${entry.category} · ${date(entry.date)}'),
      trailing: Text(
        '${expense ? '−' : '+'} ${money(entry.amount)}',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});
  @override
  Widget build(BuildContext c) {
    final w = Scope.of(c);
    final totals = <String, double>{};
    for (final x in w.monthly.where((x) => x.kind == Kind.expense)) {
      totals[x.category] = (totals[x.category] ?? 0) + x.amount;
    }
    final rows = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
      children: [
        const Header(
          title: 'التحليل المالي',
          subtitle: 'ملخص مصاريفك هذا الشهر',
        ),
        if (rows.isEmpty)
          const Empty(
            icon: Icons.insights_outlined,
            text: 'أضف مصروفات لتظهر تحليلاتك هنا.',
          )
        else ...[
          Card(
            elevation: 0,
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'توزيع المصروفات',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ...rows.map(
                    (x) => Bar(label: x.key, amount: x.value, total: w.spent),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1DC),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline, color: Color(0xFF956200)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    rows.first.value / w.earned > .3
                        ? 'أنفقت ${((rows.first.value / w.earned) * 100).round()}% من دخلك على ${rows.first.key}. خفّض هذا البند قليلًا لتزيد ادخارك.'
                        : 'مصاريفك موزعة بشكل جيد. حافظ على هدف الادخار الشهري.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class Bar extends StatelessWidget {
  const Bar({
    super.key,
    required this.label,
    required this.amount,
    required this.total,
  });
  final String label;
  final double amount, total;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              money(amount),
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: total == 0 ? 0 : amount / total,
          minHeight: 9,
          color: green,
          backgroundColor: const Color(0xFFE2E9E3),
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    ),
  );
}

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});
  @override
  Widget build(BuildContext c) {
    final w = Scope.of(c);
    return Scaffold(
      appBar: AppBar(title: const Text('أهداف الادخار')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (w.goals.isEmpty)
            const Empty(
              icon: Icons.flag_outlined,
              text: 'أنشئ هدفك الأول لتتابع الادخار.',
            )
          else
            ...w.goals.map((x) => GoalTile(goal: x)),
          OutlinedButton.icon(
            onPressed: () => newGoal(c),
            icon: const Icon(Icons.add),
            label: const Text('إنشاء هدف جديد'),
          ),
        ],
      ),
    );
  }
}

class GoalTile extends StatelessWidget {
  const GoalTile({super.key, required this.goal});
  final Goal goal;
  @override
  Widget build(BuildContext c) {
    final p = (goal.saved / goal.target).clamp(0, 1).toDouble();
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: softGreen,
                  foregroundColor: green,
                  child: Icon(Icons.flag),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${money(goal.saved)} من ${money(goal.target)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Text('${(p * 100).round()}%'),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: p,
              color: green,
              backgroundColor: const Color(0xFFE2E9E3),
              borderRadius: BorderRadius.circular(8),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => fundGoal(c, goal),
                icon: const Icon(Icons.add, size: 17),
                label: const Text('إضافة ادخار'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext c) {
    final w = Scope.of(c);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Header(title: 'حسابي', subtitle: 'إعدادات المحفظة الخاصة بك'),
        Card(
          elevation: 0,
          color: Colors.white,
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: softGreen,
              foregroundColor: green,
              child: Icon(Icons.person),
            ),
            title: const Text('مستخدم محفظتي'),
            subtitle: const Text('جنيه مصري'),
          ),
        ),
        const SizedBox(height: 18),
        const Text('المحفظة', style: TextStyle(fontWeight: FontWeight.bold)),
        Card(
          elevation: 0,
          color: Colors.white,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.account_balance_outlined),
                title: const Text('الدخل الشهري'),
                subtitle: Text(money(w.income)),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => editSetup(c, w),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.savings_outlined),
                title: const Text('هدف الادخار الشهري'),
                subtitle: Text(
                  w.savingsTarget == 0 ? 'غير محدد' : money(w.savingsTarget),
                ),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => editSetup(c, w),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.category_outlined),
                title: Text('التصنيفات'),
                subtitle: Text('طعام، تنقل، فواتير، ترفيه وغيرها'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});
  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final form = GlobalKey<FormState>(),
      title = TextEditingController(),
      amount = TextEditingController();
  Kind kind = Kind.expense;
  String category = 'طعام';
  DateTime when = DateTime.now();
  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('إضافة عملية')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SegmentedButton<Kind>(
            segments: const [
              ButtonSegment(value: Kind.expense, label: Text('مصروف')),
              ButtonSegment(value: Kind.income, label: Text('دخل')),
            ],
            selected: {kind},
            onSelectionChanged: (x) => setState(() => kind = x.first),
          ),
          const SizedBox(height: 22),
          MoneyInput(controller: amount, label: 'المبلغ', validator: true),
          const SizedBox(height: 14),
          TextFormField(
            controller: title,
            decoration: const InputDecoration(
              labelText: 'الوصف',
              hintText: 'مثال: غداء مع الأصدقاء',
              border: OutlineInputBorder(),
            ),
            validator: (x) =>
                x == null || x.trim().isEmpty ? 'أدخل وصفًا للعملية' : null,
          ),
          const SizedBox(height: 20),
          const Text('التصنيف', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories
                .map(
                  (x) => ChoiceChip(
                    label: Text(x),
                    selected: category == x,
                    onSelected: (_) => setState(() => category = x),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('التاريخ'),
            subtitle: Text(date(when)),
            trailing: const Icon(Icons.chevron_left),
            onTap: () async {
              final x = await showDatePicker(
                context: c,
                initialDate: when,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (x != null) setState(() => when = x);
            },
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: green,
              padding: const EdgeInsets.all(16),
            ),
            onPressed: () async {
              if (!form.currentState!.validate()) return;
              await Scope.of(c).add(
                Entry(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  title: title.text.trim(),
                  amount: double.parse(amount.text),
                  date: when,
                  category: category,
                  kind: kind,
                ),
              );
              if (c.mounted) Navigator.pop(c);
            },
            child: Text(kind == Kind.expense ? 'حفظ المصروف' : 'حفظ الدخل'),
          ),
        ],
      ),
    ),
  );
}

class Header extends StatelessWidget {
  const Header({super.key, required this.title, required this.subtitle});
  final String title, subtitle;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: Colors.black54)),
      ],
    ),
  );
}

class Section extends StatelessWidget {
  const Section({
    super.key,
    required this.title,
    required this.action,
    required this.onTap,
  });
  final String title, action;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        if (action.isNotEmpty)
          TextButton(onPressed: onTap, child: Text(action)),
      ],
    ),
  );
}

class Empty extends StatelessWidget {
  const Empty({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.all(35),
    child: Column(
      children: [
        Icon(icon, size: 42, color: Colors.black38),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54),
        ),
      ],
    ),
  );
}

class MoneyInput extends StatelessWidget {
  const MoneyInput({
    super.key,
    required this.controller,
    required this.label,
    this.validator = false,
  });
  final TextEditingController controller;
  final String label;
  final bool validator;
  @override
  Widget build(BuildContext c) => TextFormField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    validator: validator
        ? ((x) => (double.tryParse(x ?? '') ?? 0) <= 0
              ? 'أدخل مبلغًا صحيحًا'
              : null)
        : null,
    decoration: InputDecoration(
      labelText: label,
      suffixText: 'ج.م',
      border: const OutlineInputBorder(),
    ),
  );
}

const categories = ['طعام', 'تنقل', 'فواتير', 'تسوق', 'ترفيه', 'صحة', 'أخرى'];
String money(double x) =>
    '${x.toStringAsFixed(x == x.roundToDouble() ? 0 : 2)} ج.م';
String date(DateTime x) => '${x.day}/${x.month}/${x.year}';
IconData iconFor(String x) => switch (x) {
  'طعام' => Icons.restaurant_outlined,
  'تنقل' => Icons.directions_car_outlined,
  'فواتير' => Icons.receipt_long_outlined,
  'تسوق' => Icons.shopping_bag_outlined,
  'ترفيه' => Icons.movie_outlined,
  'صحة' => Icons.favorite_border,
  _ => Icons.more_horiz,
};
void note(BuildContext c, String text) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(text)));

Future<void> newGoal(BuildContext c) async {
  final n = TextEditingController(), a = TextEditingController();
  await showModalBottomSheet(
    context: c,
    isScrollControlled: true,
    builder: (s) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        22,
        20,
        MediaQuery.of(s).viewInsets.bottom + 22,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'هدف ادخار جديد',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: n,
            decoration: const InputDecoration(
              labelText: 'اسم الهدف',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          MoneyInput(controller: a, label: 'المبلغ المطلوب'),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () async {
              final amount = double.tryParse(a.text) ?? 0;
              if (n.text.trim().isEmpty || amount <= 0) return;
              await Scope.of(c).addGoal(
                Goal(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: n.text.trim(),
                  target: amount,
                ),
              );
              if (s.mounted) Navigator.pop(s);
            },
            child: const Text('حفظ الهدف'),
          ),
        ],
      ),
    ),
  );
}

Future<void> fundGoal(BuildContext c, Goal g) async {
  final a = TextEditingController();
  await showDialog(
    context: c,
    builder: (d) => AlertDialog(
      title: Text('إضافة إلى ${g.name}'),
      content: MoneyInput(controller: a, label: 'المبلغ'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(d),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () async {
            final x = double.tryParse(a.text) ?? 0;
            if (x <= 0) return;
            await Scope.of(c).fund(g, x);
            if (d.mounted) Navigator.pop(d);
          },
          child: const Text('حفظ'),
        ),
      ],
    ),
  );
}

Future<void> editSetup(BuildContext c, Wallet w) async {
  final a = TextEditingController(text: w.income.toStringAsFixed(0)),
      b = TextEditingController(text: w.savingsTarget.toStringAsFixed(0));
  await showDialog(
    context: c,
    builder: (d) => AlertDialog(
      title: const Text('إعدادات الدخل'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MoneyInput(controller: a, label: 'الدخل الشهري'),
          const SizedBox(height: 12),
          MoneyInput(controller: b, label: 'هدف الادخار'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(d),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () async {
            await w.setup(
              double.tryParse(a.text) ?? w.income,
              double.tryParse(b.text) ?? 0,
            );
            if (d.mounted) Navigator.pop(d);
          },
          child: const Text('حفظ'),
        ),
      ],
    ),
  );
}
