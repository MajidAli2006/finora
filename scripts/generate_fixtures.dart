// Generates the deterministic JSON fixtures that back demo mode and the
// unit tests. Run from the repository root:
//
//   dart run scripts/generate_fixtures.dart
//
// Dates are stored as offsets from "now" (daysAgo / hoursAgo / daysAhead) so
// the demo always looks current; the mock data sources resolve them against
// the injected Clock.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

const _seed = 20260101;
const _currency = 'GBP';
const _days = 120;

const _accounts = [
  _Account('acc-current', 'Everyday Current', 'current', 'Monzo', '4821', 0),
  _Account('acc-savings', 'Rainy Day Savings', 'savings', 'Marcus', '0937', 1),
  _Account(
    'acc-credit',
    'Platinum Credit',
    'credit',
    'American Express',
    '3005',
    3,
  ),
  _Account(
    'acc-invest',
    'Index Portfolio',
    'investment',
    'Vanguard',
    '7712',
    4,
  ),
];

// (merchant, category, min, max, weight)
const _expenses = [
  _Merchant('Tesco', 'groceries', 1200, 9800, 9),
  _Merchant('Waitrose', 'groceries', 1500, 7600, 4),
  _Merchant('Pret A Manger', 'dining', 450, 1400, 7),
  _Merchant('Dishoom', 'dining', 2800, 9600, 2),
  _Merchant('Deliveroo', 'dining', 1400, 4200, 5),
  _Merchant('TfL Travel', 'transport', 280, 1240, 10),
  _Merchant('Uber', 'transport', 800, 3400, 4),
  _Merchant('Shell', 'transport', 4200, 7800, 2),
  _Merchant('Thames Water', 'utilities', 3200, 4100, 1),
  _Merchant('Octopus Energy', 'utilities', 7800, 12400, 1),
  _Merchant('Netflix', 'subscriptions', 1099, 1099, 1),
  _Merchant('Spotify', 'subscriptions', 1199, 1199, 1),
  _Merchant('iCloud', 'subscriptions', 299, 299, 1),
  _Merchant('Vue Cinema', 'entertainment', 1200, 2800, 2),
  _Merchant('Steam', 'entertainment', 999, 4999, 1),
  _Merchant('Boots', 'health', 600, 3400, 3),
  _Merchant('PureGym', 'health', 2499, 2499, 1),
  _Merchant('Zara', 'shopping', 2500, 9800, 2),
  _Merchant('Amazon', 'shopping', 800, 6400, 6),
  _Merchant('Apple Store', 'shopping', 4900, 24900, 1),
];

const List<String?> _notes = [
  null,
  null,
  null,
  'Weekly shop',
  'Lunch with the team',
  'Birthday present',
  'Split with Sam',
  'Work trip, to be reimbursed',
];

void main() {
  final random = Random(_seed);
  final transactions = <Map<String, Object?>>[];
  final balances = <String, int>{for (final a in _accounts) a.id: 0};
  var id = 1;

  String nextId() => 'txn-${(id++).toString().padLeft(4, '0')}';

  void add({
    required String accountId,
    required String merchant,
    required String category,
    required int amountMinor,
    required int daysAgo,
    required int hour,
    String status = 'cleared',
    String? note,
  }) {
    transactions.add({
      'id': nextId(),
      'accountId': accountId,
      'merchant': merchant,
      'category': category,
      'amountMinor': amountMinor,
      'currency': _currency,
      'daysAgo': daysAgo,
      'hour': hour,
      'status': status,
      'note': note,
    });
    balances[accountId] = balances[accountId]! + amountMinor;
  }

  final totalWeight = _expenses.fold<int>(0, (s, m) => s + m.weight);
  _Merchant pickMerchant() {
    var roll = random.nextInt(totalWeight);
    for (final m in _expenses) {
      if (roll < m.weight) return m;
      roll -= m.weight;
    }
    return _expenses.last;
  }

  for (var day = _days; day >= 0; day--) {
    // Salary on the 25th-ish of each month (every 30 days from day 118).
    if ((day - 118) % 30 == 0 && day <= 118) {
      add(
        accountId: 'acc-current',
        merchant: 'Northwind Ltd',
        category: 'income',
        amountMinor: 342000,
        daysAgo: day,
        hour: 7,
        note: 'Monthly salary',
      );
      add(
        accountId: 'acc-current',
        merchant: 'Transfer to savings',
        category: 'transfer',
        amountMinor: -60000,
        daysAgo: day,
        hour: 8,
      );
      add(
        accountId: 'acc-savings',
        merchant: 'Transfer from current',
        category: 'transfer',
        amountMinor: 60000,
        daysAgo: day,
        hour: 8,
      );
      add(
        accountId: 'acc-current',
        merchant: 'Transfer to investments',
        category: 'transfer',
        amountMinor: -25000,
        daysAgo: day,
        hour: 8,
      );
      add(
        accountId: 'acc-invest',
        merchant: 'Transfer from current',
        category: 'transfer',
        amountMinor: 25000,
        daysAgo: day,
        hour: 8,
      );
    }
    // Rent on the 1st-ish.
    if ((day - 112) % 30 == 0 && day <= 112) {
      add(
        accountId: 'acc-current',
        merchant: 'Riverside Lettings',
        category: 'housing',
        amountMinor: -142500,
        daysAgo: day,
        hour: 6,
        note: 'Rent',
      );
    }
    // Credit card repayment mid-month.
    if ((day - 100) % 30 == 0 && day <= 100) {
      add(
        accountId: 'acc-current',
        merchant: 'Amex payment',
        category: 'transfer',
        amountMinor: -48000,
        daysAgo: day,
        hour: 9,
      );
      add(
        accountId: 'acc-credit',
        merchant: 'Payment received',
        category: 'transfer',
        amountMinor: 48000,
        daysAgo: day,
        hour: 9,
      );
    }
    // Savings interest monthly.
    if ((day - 90) % 30 == 0 && day <= 90) {
      add(
        accountId: 'acc-savings',
        merchant: 'Interest',
        category: 'income',
        amountMinor: 1850 + random.nextInt(400),
        daysAgo: day,
        hour: 1,
      );
    }
    // Everyday spending: 0-4 transactions a day, more at weekends.
    final weekend = day % 7 == 0 || day % 7 == 1;
    final count = random.nextInt(weekend ? 5 : 4);
    for (var i = 0; i < count; i++) {
      final m = pickMerchant();
      final useCredit = m.category == 'shopping' || m.category == 'dining'
          ? random.nextDouble() < 0.5
          : random.nextDouble() < 0.15;
      add(
        accountId: useCredit ? 'acc-credit' : 'acc-current',
        merchant: m.name,
        category: m.category,
        amountMinor: -(m.min + random.nextInt(m.max - m.min + 1)),
        daysAgo: day,
        hour: 8 + random.nextInt(14),
        status: day <= 1 && random.nextDouble() < 0.4 ? 'pending' : 'cleared',
        note: _notes[random.nextInt(_notes.length)],
      );
    }
  }
  // Investment growth events.
  for (final day in [95, 65, 35, 5]) {
    add(
      accountId: 'acc-invest',
      merchant: 'Market movement',
      category: 'income',
      amountMinor: 9000 + random.nextInt(26000),
      daysAgo: day,
      hour: 18,
    );
  }

  // Opening balances so every account ends at a sensible figure.
  final opening = <String, int>{
    'acc-current': 455000,
    'acc-savings': 1215000,
    'acc-credit': -92000,
    'acc-invest': 2460000,
  };

  final accounts = [
    for (final a in _accounts)
      {
        'id': a.id,
        'name': a.name,
        'type': a.type,
        'institution': a.institution,
        'maskedNumber': a.last4,
        'currency': _currency,
        'openingBalanceMinor': opening[a.id],
        'balanceMinor': opening[a.id]! + balances[a.id]!,
        'colorIndex': a.colorIndex,
        'lastUpdatedHoursAgo': 1 + random.nextInt(30),
      },
  ];

  final goals = [
    {
      'id': 'goal-japan',
      'name': 'Trip to Japan',
      'icon': 'flight',
      'targetMinor': 450000,
      'savedMinor': 287500,
      'currency': _currency,
      'deadlineDaysAhead': 140,
      'createdDaysAgo': 95,
      'colorIndex': 0,
    },
    {
      'id': 'goal-emergency',
      'name': 'Emergency fund',
      'icon': 'shield',
      'targetMinor': 1000000,
      'savedMinor': 640000,
      'currency': _currency,
      'deadlineDaysAhead': null,
      'createdDaysAgo': 300,
      'colorIndex': 1,
    },
    {
      'id': 'goal-bike',
      'name': 'Gravel bike',
      'icon': 'bike',
      'targetMinor': 180000,
      'savedMinor': 42000,
      'currency': _currency,
      'deadlineDaysAhead': 60,
      'createdDaysAgo': 20,
      'colorIndex': 2,
    },
    {
      'id': 'goal-laptop',
      'name': 'New laptop',
      'icon': 'laptop',
      'targetMinor': 220000,
      'savedMinor': 220000,
      'currency': _currency,
      'deadlineDaysAhead': null,
      'createdDaysAgo': 200,
      'colorIndex': 4,
    },
  ];

  final notifications = [
    {
      'id': 'ntf-001',
      'type': 'transaction',
      'title': 'Large payment',
      'body': 'Riverside Lettings charged £1,425.00 to Everyday Current.',
      'hoursAgo': 3,
      'read': false,
      'referenceId': null,
    },
    {
      'id': 'ntf-002',
      'type': 'budget',
      'title': 'Dining is 80% spent',
      'body': 'You have used £192 of your £240 dining budget this month.',
      'hoursAgo': 9,
      'read': false,
      'referenceId': null,
    },
    {
      'id': 'ntf-003',
      'type': 'goal',
      'title': 'Goal reached',
      'body': 'New laptop is fully funded. Time to treat yourself.',
      'hoursAgo': 30,
      'read': true,
      'referenceId': 'goal-laptop',
    },
    {
      'id': 'ntf-004',
      'type': 'security',
      'title': 'New sign-in',
      'body': 'Your account was accessed from a new device in London.',
      'hoursAgo': 52,
      'read': true,
      'referenceId': null,
    },
    {
      'id': 'ntf-005',
      'type': 'system',
      'title': 'Statement ready',
      'body': 'Your November statement for Platinum Credit is available.',
      'hoursAgo': 96,
      'read': true,
      'referenceId': 'acc-credit',
    },
    {
      'id': 'ntf-006',
      'type': 'goal',
      'title': 'Keep it up',
      'body': 'Trip to Japan is 64% funded with 20 weeks to go.',
      'hoursAgo': 140,
      'read': true,
      'referenceId': 'goal-japan',
    },
  ];

  final users = [
    {
      'id': 'usr-demo',
      'email': 'demo@finora.app',
      'displayName': 'Alex Morgan',
      'password': 'Finora123',
    },
  ];

  _write('finora_accounts', 'accounts.json', accounts);
  _write('finora_transactions', 'transactions.json', transactions);
  _write('finora_savings_goals', 'savings_goals.json', goals);
  _write('finora_notifications', 'notifications.json', notifications);
  _write('finora_authentication', 'users.json', users);
  stdout.writeln(
    'Generated ${transactions.length} transactions across '
    '${accounts.length} accounts.',
  );
}

void _write(String package, String name, Object json) {
  final file = File('packages/features/$package/assets/fixtures/$name')
    ..createSync(recursive: true)
    ..writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    );
  stdout.writeln('  wrote ${file.path}');
}

class _Account {
  const _Account(
    this.id,
    this.name,
    this.type,
    this.institution,
    this.last4,
    this.colorIndex,
  );
  final String id;
  final String name;
  final String type;
  final String institution;
  final String last4;
  final int colorIndex;
}

class _Merchant {
  const _Merchant(this.name, this.category, this.min, this.max, this.weight);
  final String name;
  final String category;
  final int min;
  final int max;
  final int weight;
}
