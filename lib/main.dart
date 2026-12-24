import 'package:flutter/material.dart';

void main() {
  runApp(const BiznesNazoratApp());
}

class AppColors {
  static const bg = Color(0xFF0B1020);
  static const surface = Color(0xFF121A2F);
  static const card = Color(0xFF16223D);
  static const border = Color(0xFF243456);
  static const primary = Color(0xFF2563EB);
  static const primaryLight = Color(0xFF3B82F6);
  static const cyan = Color(0xFF22D3EE);
  static const green = Color(0xFF22C55E);
  static const amber = Color(0xFFF59E0B);
  static const red = Color(0xFFEF4444);
  static const text = Color(0xFFF8FAFC);
  static const muted = Color(0xFF94A3B8);
}

class BiznesNazoratApp extends StatelessWidget {
  const BiznesNazoratApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BIZNES NAZORAT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.cyan,
          surface: AppColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bg,
          elevation: 0,
          centerTitle: false,
          iconTheme: IconThemeData(color: AppColors.text),
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _bottomIndex = 0;
  int? _drawerIndex;

  void _openBottomTab(int index) {
    setState(() {
      _drawerIndex = null;
      _bottomIndex = index;
    });
  }

  void _openDrawerPage(int index) {
    Navigator.pop(context);
    setState(() {
      _drawerIndex = index;
    });
  }

  String get _title {
    if (_drawerIndex != null) {
      switch (_drawerIndex) {
        case 0:
          return 'Korxonalar boshqaruvi';
        case 1:
          return 'Xomashyo & Qoplar';
        case 2:
          return 'Ostatka';
        case 3:
          return 'Mijozlar & Papkalar';
      }
    }
    switch (_bottomIndex) {
      case 0:
        return 'Kassa';
      case 1:
        return 'Sotuv daftari';
      case 2:
        return 'Ishchilar oyligi';
      case 3:
        return 'Bonuslar tahlili';
      default:
        return 'BIZNES NAZORAT';
    }
  }

  String get _subtitle {
    if (_drawerIndex != null) {
      switch (_drawerIndex) {
        case 0:
          return 'Har bir korxona mustaqil';
        case 1:
          return 'Kirim va harakat tarixi';
        case 2:
          return 'Zanjirli balans (01.11.2026 dan)';
        case 3:
          return 'Hududlar bo‘yicha papkalar';
      }
    }
    switch (_bottomIndex) {
      case 0:
        return 'Bugun, 21-dekabr';
      case 1:
        return 'Kunlik xaridlar jurnali';
      case 2:
        return 'Ro‘yxat, stavka va avans';
      case 3:
        return 'Umumiy ko‘rsatkichlar va arxiv';
      default:
        return '';
    }
  }

  Widget _currentBody() {
    if (_drawerIndex != null) {
      switch (_drawerIndex) {
        case 0:
          return const CompaniesPage();
        case 1:
          return const MaterialsPage();
        case 2:
          return const OstatkaPage();
        case 3:
          return const CustomersFoldersPage();
      }
    }
    switch (_bottomIndex) {
      case 0:
        return const KassaPage();
      case 1:
        return const SalesArchivePage();
      case 2:
        return const WorkersPage();
      case 3:
        return const BonusesPage();
      default:
        return const KassaPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: _AppDrawer(
        selectedIndex: _drawerIndex,
        onSelect: _openDrawerPage,
      ),
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: InkWell(
              onTap: () => _scaffoldKey.currentState?.openDrawer(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.menu, size: 22),
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            Text(
              _subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.muted,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: _currentBody(),
      floatingActionButton: (_drawerIndex == null && _bottomIndex == 0)
          ? FloatingActionButton(
              onPressed: () => _showAddKassaDialog(context),
              backgroundColor: AppColors.primaryLight,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.add, size: 28),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0E1528),
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 68,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _BottomItem(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Kassa',
                  color: AppColors.primaryLight,
                  selected: _drawerIndex == null && _bottomIndex == 0,
                  onTap: () => _openBottomTab(0),
                ),
                _BottomItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'Sotuv daftari',
                  color: const Color(0xFF60A5FA),
                  selected: _drawerIndex == null && _bottomIndex == 1,
                  onTap: () => _openBottomTab(1),
                ),
                _BottomItem(
                  icon: Icons.payments_outlined,
                  label: 'Oyliklar',
                  color: AppColors.amber,
                  selected: _drawerIndex == null && _bottomIndex == 2,
                  onTap: () => _openBottomTab(2),
                ),
                _BottomItem(
                  icon: Icons.show_chart_rounded,
                  label: 'Bonuslar',
                  color: const Color(0xFFEAB308),
                  selected: _drawerIndex == null && _bottomIndex == 3,
                  onTap: () => _openBottomTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddKassaDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Kassaga yozish',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Summa',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Sabab / izoh',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Saqlash'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _BottomItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? color.withValues(alpha: 0.2) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: selected
                    ? Border.all(color: color.withValues(alpha: 0.6))
                    : null,
              ),
              child: Icon(icon, size: 20, color: selected ? color : AppColors.muted),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.text : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  final int? selectedIndex;
  final ValueChanged<int> onSelect;

  const _AppDrawer({
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0E162B),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'B',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BIZNES NAZORAT',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        'ERP TIZIMI',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'ASOSIY BO‘LIMLAR',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              _DrawerItem(
                icon: Icons.apartment_outlined,
                title: 'Korxonalar boshqaruvi',
                selected: selectedIndex == 0,
                onTap: () => onSelect(0),
              ),
              _DrawerItem(
                icon: Icons.inventory_2_outlined,
                title: 'Xomashyo',
                selected: selectedIndex == 1,
                onTap: () => onSelect(1),
              ),
              _DrawerItem(
                icon: Icons.layers_outlined,
                title: 'Ostatka',
                selected: selectedIndex == 2,
                onTap: () => onSelect(2),
              ),
              _DrawerItem(
                icon: Icons.groups_outlined,
                title: 'Mijozlar / savdo',
                selected: selectedIndex == 3,
                onTap: () => onSelect(3),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: AppColors.amber,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'A',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Admin (ega)',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          'To‘liq ruxsat',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary.withValues(alpha: 0.25) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: selected ? Border.all(color: AppColors.primaryLight) : null,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: selected ? AppColors.primaryLight : AppColors.muted,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: selected ? AppColors.text : AppColors.muted,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class KassaPage extends StatelessWidget {
  const KassaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'JORIY QOLDIQ',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '12 480 000',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kirim', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          SizedBox(height: 4),
                          Text('+3 200 000', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Chiqim', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          SizedBox(height: 4),
                          Text('-1 150 000', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'BUGUNGI OPERATSIYALAR',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1,
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        const _OperationTile(
          title: 'Aziz Karimov',
          subtitle: 'Savdo to‘lovi • naqd',
          amount: '+2 000 000',
          isIncome: true,
        ),
        const _OperationTile(
          title: 'Xomashyo xaridi',
          subtitle: 'Sabab: gips • karta',
          amount: '-850 000',
          isIncome: false,
        ),
        const _OperationTile(
          title: 'Sardor Savdo',
          subtitle: 'Qarz to‘lovi • o‘tkazma',
          amount: '+1 200 000',
          isIncome: true,
        ),
        const _OperationTile(
          title: 'Transport',
          subtitle: 'Sabab: yetkazib berish',
          amount: '-300 000',
          isIncome: false,
        ),
      ],
    );
  }
}

class _OperationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  final bool isIncome;

  const _OperationTile({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isIncome,
  });

  @override
  Widget build(BuildContext context) {
    final color = isIncome ? AppColors.green : AppColors.amber;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class MaterialsPage extends StatelessWidget {
  const MaterialsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _InfoCard(title: 'Sement', subtitle: 'Xomashyo • kg', trailing: '12 400 kg', color: AppColors.cyan),
        const _InfoCard(title: 'Qum', subtitle: 'Xomashyo • kg', trailing: '8 200 kg', color: AppColors.cyan),
        const _InfoCard(title: 'Kley qop 25 kg', subtitle: 'Bo‘sh qop • dona', trailing: '1 500 dona', color: AppColors.amber),
      ],
    );
  }
}

class OstatkaPage extends StatelessWidget {
  const OstatkaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _InfoCard(title: 'Kley', subtitle: '+620 • -510', trailing: '110 qop', color: AppColors.green),
        const _InfoCard(title: 'Gips', subtitle: '+420 • -400', trailing: '20 qop', color: AppColors.amber),
      ],
    );
  }
}

class CustomersFoldersPage extends StatelessWidget {
  const CustomersFoldersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      padding: const EdgeInsets.all(16),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: const [
        _FolderCard(name: 'Kasbi', count: '24 ta', debt: '8 400 000 so‘m'),
        _FolderCard(name: 'Umumiy', count: '12 ta', debt: 'Qarzsiz'),
        _FolderCard(name: 'Chirchiq', count: '9 ta', debt: '3 150 000 so‘m'),
        _FolderCard(name: 'Zangiota', count: '7 ta', debt: 'Qarzsiz'),
      ],
    );
  }
}

class SalesArchivePage extends StatelessWidget {
  const SalesArchivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _InfoCard(title: '2026-12 oyi', subtitle: '38 ta savdo', trailing: '41 200 000 so‘m', color: AppColors.primaryLight),
        _InfoCard(title: '2026-11 oyi', subtitle: '52 ta savdo', trailing: 'Ochilganda yuklanadi', color: AppColors.muted),
      ],
    );
  }
}

class WorkersPage extends StatelessWidget {
  const WorkersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _InfoCard(title: 'Jasur Aliyev', subtitle: 'Dona hisobi • Qadoqlovchi', trailing: '1 200 so‘m/qop', color: AppColors.cyan),
        _InfoCard(title: 'Bobur Toshev', subtitle: 'Oylik • Haydovchi', trailing: '3 500 000', color: AppColors.amber),
      ],
    );
  }
}

class BonusesPage extends StatelessWidget {
  const BonusesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _InfoCard(title: '2026-12 oyi', subtitle: '840 dona bonusli qop', trailing: '4 200 000 so‘m', color: AppColors.amber),
        _InfoCard(title: '2026-11 oyi', subtitle: '400 dona bonusli qop', trailing: '2 000 000 so‘m', color: AppColors.muted),
      ],
    );
  }
}

class CompaniesPage extends StatelessWidget {
  const CompaniesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _InfoCard(title: 'ME‘MOR Toshkent', subtitle: 'Toshkent • +998 90 111 22 33', trailing: 'Faol', color: AppColors.green),
        _InfoCard(title: 'ME‘MOR Samarqand', subtitle: 'Samarqand • +998 93 222 33 44', trailing: 'Faol', color: AppColors.primaryLight),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String trailing;
  final Color color;

  const _InfoCard({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ],
            ),
          ),
          Text(trailing, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 14)),
        ],
      ),
    );
  }
}

class _FolderCard extends StatelessWidget {
  final String name;
  final String count;
  final String debt;

  const _FolderCard({
    required this.name,
    required this.count,
    required this.debt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.folder_outlined, color: AppColors.amber, size: 26),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(count, style: const TextStyle(fontSize: 11, color: AppColors.cyan)),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 2),
              Text(debt, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ],
      ),
    );
  }
}


