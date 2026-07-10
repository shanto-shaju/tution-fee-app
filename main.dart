import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const TuitionApp());
}

class AppColors {
  static const navy = Color(0xFF0D1B3E);
  static const gold = Color(0xFFF5A623);
  static const ivory = Color(0xFFFAF8F3);
  static const surface = Color(0xFFFFFFFF);
  static const paid = Color(0xFF27AE60);
  static const deducted = Color(0xFFE74C3C);
  static const muted = Color(0xFF8A94A8);
  static const border = Color(0xFFE0E4ED);
  static const cardShadow = Color(0x1A0D1B3E);
}

class Student {
  final String id;
  final String name;
  Student({required this.id, required this.name});
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
  factory Student.fromJson(Map<String, dynamic> j) =>
      Student(id: j['id'], name: j['name']);
}

class ClassInfo {
  final String id;
  final String name;
  ClassInfo({required this.id, required this.name});
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
  factory ClassInfo.fromJson(Map<String, dynamic> j) =>
      ClassInfo(id: j['id'], name: j['name']);
}

class FeeRecord {
  final String id;
  final String studentName;
  final String className;
  final double amount;
  final DateTime date;
  final String status;
  final List<List<double?>> signature;

  FeeRecord({
    required this.id,
    required this.studentName,
    required this.className,
    required this.amount,
    required this.date,
    required this.status,
    required this.signature,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentName': studentName,
        'className': className,
        'amount': amount,
        'date': date.toIso8601String(),
        'status': status,
        'signature': signature,
      };

  factory FeeRecord.fromJson(Map<String, dynamic> j) => FeeRecord(
        id: j['id'],
        studentName: j['studentName'],
        className: j['className'],
        amount: (j['amount'] as num).toDouble(),
        date: DateTime.parse(j['date']),
        status: j['status'],
        signature: (j['signature'] as List)
            .map((e) => (e as List)
                .map((v) => v == null ? null : (v as num).toDouble())
                .toList())
            .toList(),
      );
}

class AppState extends ChangeNotifier {
  List<Student> students = [];
  List<ClassInfo> classes = [];
  List<FeeRecord> records = [];

  AppState() {
    _load();
  }

  String _uid() =>
      DateTime.now().millisecondsSinceEpoch.toString() +
      Random().nextInt(9999).toString();

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final sRaw = prefs.getString('students');
    final cRaw = prefs.getString('classes');
    final rRaw = prefs.getString('records');
    if (sRaw != null) {
      students =
          (jsonDecode(sRaw) as List).map((e) => Student.fromJson(e)).toList();
    }
    if (cRaw != null) {
      classes = (jsonDecode(cRaw) as List)
          .map((e) => ClassInfo.fromJson(e))
          .toList();
    }
    if (rRaw != null) {
      records =
          (jsonDecode(rRaw) as List).map((e) => FeeRecord.fromJson(e)).toList();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'students', jsonEncode(students.map((e) => e.toJson()).toList()));
    await prefs.setString(
        'classes', jsonEncode(classes.map((e) => e.toJson()).toList()));
    await prefs.setString(
        'records', jsonEncode(records.map((e) => e.toJson()).toList()));
  }

  void addStudent(String name) {
    students.add(Student(id: _uid(), name: name.trim()));
    _save();
    notifyListeners();
  }

  void removeStudent(String id) {
    students.removeWhere((s) => s.id == id);
    _save();
    notifyListeners();
  }

  void addClass(String name) {
    classes.add(ClassInfo(id: _uid(), name: name.trim()));
    _save();
    notifyListeners();
  }

  void removeClass(String id) {
    classes.removeWhere((c) => c.id == id);
    _save();
    notifyListeners();
  }

  void addRecord(FeeRecord r) {
    records.insert(0, r);
    _save();
    notifyListeners();
  }

  void deleteRecord(String id) {
    records.removeWhere((r) => r.id == id);
    _save();
    notifyListeners();
  }

  String newId() => _uid();

  double get totalPaid => records
      .where((r) => r.status == 'paid')
      .fold(0, (sum, r) => sum + r.amount);

  double get totalDeducted => records
      .where((r) => r.status == 'deducted')
      .fold(0, (sum, r) => sum + r.amount);
}

class TuitionApp extends StatefulWidget {
  const TuitionApp({super.key});
  @override
  State<TuitionApp> createState() => _TuitionAppState();
}

class _TuitionAppState extends State<TuitionApp> {
  final _state = AppState();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (_, __) => MaterialApp(
        title: 'Tuition Fee',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.navy,
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: AppColors.ivory,
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.navy,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: false,
          ),
        ),
        home: HomeScreen(state: _state),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final AppState state;
  const HomeScreen({super.key, required this.state});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      FeeListScreen(state: widget.state),
      AddFeeScreen(state: widget.state),
      ManageScreen(state: widget.state),
    ];

    return Scaffold(
      body: screens[_tab],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          backgroundColor: Colors.white,
          indicatorColor: AppColors.navy.withOpacity(0.1),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long, color: AppColors.navy),
              label: 'Fee Records',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle, color: AppColors.navy),
              label: 'Add Fee',
            ),
            NavigationDestination(
              icon: Icon(Icons.manage_accounts_outlined),
              selectedIcon:
                  Icon(Icons.manage_accounts, color: AppColors.navy),
              label: 'Manage',
            ),
          ],
        ),
      ),
    );
  }
}

class FeeListScreen extends StatelessWidget {
  final AppState state;
  const FeeListScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00', 'en_IN');

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Fee Records',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            Text('${state.records.length} entries',
                style:
                    const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.navy,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              children: [
                _SummaryTile(
                  label: 'Total Paid',
                  amount: '₹${fmt.format(state.totalPaid)}',
                  color: AppColors.paid,
                  icon: Icons.check_circle_outline,
                ),
                const SizedBox(width: 12),
                _SummaryTile(
                  label: 'Deducted',
                  amount: '₹${fmt.format(state.totalDeducted)}',
                  color: AppColors.deducted,
                  icon: Icons.remove_circle_outline,
                ),
                const SizedBox(width: 12),
                _SummaryTile(
                  label: 'Net Balance',
                  amount:
                      '₹${fmt.format(state.totalPaid - state.totalDeducted)}',
                  color: AppColors.gold,
                  icon: Icons.account_balance_wallet_outlined,
                ),
              ],
            ),
          ),
          Expanded(
            child: state.records.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long_outlined,
                            size: 72,
                            color: AppColors.muted.withOpacity(0.4)),
                        const SizedBox(height: 16),
                        const Text('No fee records yet',
                            style: TextStyle(
                                color: AppColors.muted, fontSize: 16)),
                        const SizedBox(height: 8),
                        const Text(
                            'Tap "Add Fee" to create your first entry',
                            style: TextStyle(
                                color: AppColors.muted, fontSize: 13)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.records.length,
                    itemBuilder: (ctx, i) => FeeCard(
                      record: state.records[i],
                      onDelete: () {
                        showDialog(
                          context: ctx,
                          builder: (_) => AlertDialog(
                            title: const Text('Delete Record'),
                            content: const Text(
                                'Are you sure you want to delete this fee record?'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Cancel')),
                              TextButton(
                                onPressed: () {
                                  state.deleteRecord(state.records[i].id);
                                  Navigator.pop(ctx);
                                },
                                child: const Text('Delete',
                                    style: TextStyle(
                                        color: AppColors.deducted)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  final IconData icon;
  const _SummaryTile(
      {required this.label,
      required this.amount,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(amount,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 13),
                overflow: TextOverflow.ellipsis),
            Text(label,
                style:
                    const TextStyle(color: Colors.white54, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class FeeCard extends StatelessWidget {
  final FeeRecord record;
  final VoidCallback onDelete;
  const FeeCard({super.key, required this.record, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isPaid = record.status == 'paid';
    final statusColor = isPaid ? AppColors.paid : AppColors.deducted;
    final fmt = NumberFormat('#,##0.00', 'en_IN');
    final dateFmt = DateFormat('dd MMM yyyy');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 16,
              offset: Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.school, color: AppColors.gold, size: 18),
                    SizedBox(width: 8),
                    Text('TUITION FEE RECEIPT',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            letterSpacing: 1.2)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          isPaid
                              ? Icons.check_circle_outline
                              : Icons.remove_circle_outline,
                          color: Colors.white,
                          size: 13),
                      const SizedBox(width: 4),
                      Text(isPaid ? 'PAID' : 'DEDUCTED',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                              letterSpacing: 0.8)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _TableRow(
                    label: 'Student Name',
                    value: record.studentName,
                    bold: true),
                _Divider(),
                _TableRow(
                    label: 'Class / Subject', value: record.className),
                _Divider(),
                _TableRow(
                    label: 'Amount',
                    value: '₹ ${fmt.format(record.amount)}',
                    valueColor: statusColor,
                    bold: true,
                    large: true),
                _Divider(),
                _TableRow(
                    label: 'Date',
                    value: dateFmt.format(record.date),
                    icon: Icons.calendar_today_outlined),
                _Divider(),
                _TableRow(
                    label: 'Receipt No.',
                    value:
                        '#${record.id.substring(record.id.length - 6).toUpperCase()}',
                    valueColor: AppColors.muted),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.ivory,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('DIGITAL SIGNATURE',
                              style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 10,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w600)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                  color: statusColor.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified_outlined,
                                    size: 10, color: statusColor),
                                const SizedBox(width: 3),
                                Text('Verified',
                                    style: TextStyle(
                                        fontSize: 9,
                                        color: statusColor,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      record.signature.isEmpty
                          ? Container(
                              height: 60,
                              alignment: Alignment.center,
                              child: const Text('No signature',
                                  style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12)),
                            )
                          : SizedBox(
                              height: 70,
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _SignatureViewPainter(
                                    record.signature, AppColors.navy),
                              ),
                            ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.ivory,
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(14)),
              border:
                  const Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Issued: ${DateFormat('dd/MM/yyyy HH:mm').format(record.date)}',
                  style: const TextStyle(
                      color: AppColors.muted, fontSize: 11),
                ),
                GestureDetector(
                  onTap: onDelete,
                  child: const Row(
                    children: [
                      Icon(Icons.delete_outline,
                          color: AppColors.deducted, size: 16),
                      SizedBox(width: 4),
                      Text('Delete',
                          style: TextStyle(
                              color: AppColors.deducted, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool large;
  final Color? valueColor;
  final IconData? icon;
  const _TableRow(
      {required this.label,
      required this.value,
      this.bold = false,
      this.large = false,
      this.valueColor,
      this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 4,
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            flex: 6,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 13, color: AppColors.muted),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: valueColor ?? AppColors.navy,
                      fontSize: large ? 18 : 14,
                      fontWeight:
                          bold ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 0, thickness: 1, color: AppColors.border);
}

class _SignatureViewPainter extends CustomPainter {
  final List<List<double?>> points;
  final Color color;
  _SignatureViewPainter(this.points, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    double minX = double.infinity, minY = double.infinity;
    double maxX = double.negativeInfinity, maxY = double.negativeInfinity;
    for (final p in points) {
      if (p[0] != null && p[1] != null) {
        if (p[0]! < minX) minX = p[0]!;
        if (p[1]! < minY) minY = p[1]!;
        if (p[0]! > maxX) maxX = p[0]!;
        if (p[1]! > maxY) maxY = p[1]!;
      }
    }
    if (minX == double.infinity) return;
    final sigW = maxX - minX == 0 ? 1.0 : maxX - minX;
    final sigH = maxY - minY == 0 ? 1.0 : maxY - minY;
    final scaleX = size.width / sigW * 0.9;
    final scaleY = size.height / sigH * 0.85;
    final scale = min(scaleX, scaleY);
    final offsetX = (size.width - sigW * scale) / 2 - minX * scale;
    final offsetY = (size.height - sigH * scale) / 2 - minY * scale;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path();
    bool newStroke = true;
    for (final p in points) {
      if (p[0] == null || p[1] == null) {
        newStroke = true;
        continue;
      }
      final x = p[0]! * scale + offsetX;
      final y = p[1]! * scale + offsetY;
      if (newStroke) {
        path.moveTo(x, y);
        newStroke = false;
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

class AddFeeScreen extends StatefulWidget {
  final AppState state;
  const AddFeeScreen({super.key, required this.state});
  @override
  State<AddFeeScreen> createState() => _AddFeeScreenState();
}

class _AddFeeScreenState extends State<AddFeeScreen> {
  String? _selectedStudent;
  String? _selectedClass;
  final _amountCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  String _status = 'paid';
  final List<List<double?>> _sigPoints = [];
  bool _isSigning = false;
  final _formKey = GlobalKey<FormState>();

  void _clearSignature() => setState(() => _sigPoints.clear());

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedStudent == null) {
      _snack('Please select a student');
      return;
    }
    if (_selectedClass == null) {
      _snack('Please select a class');
      return;
    }
    if (_sigPoints.isEmpty) {
      _snack('Please add a digital signature');
      return;
    }
    widget.state.addRecord(FeeRecord(
      id: widget.state.newId(),
      studentName: _selectedStudent!,
      className: _selectedClass!,
      amount: double.parse(_amountCtrl.text),
      date: _date,
      status: _status,
      signature: List.from(_sigPoints),
    ));
    setState(() {
      _selectedStudent = null;
      _selectedClass = null;
      _amountCtrl.clear();
      _date = DateTime.now();
      _status = 'paid';
      _sigPoints.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Fee record saved successfully!'),
          ],
        ),
        backgroundColor: AppColors.paid,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.deducted,
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: const Text('Add Fee Entry',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SectionLabel('Student'),
            _DropdownCard(
              hint: widget.state.students.isEmpty
                  ? 'No students — add in Manage tab'
                  : 'Select student',
              value: _selectedStudent,
              items: widget.state.students.map((s) => s.name).toList(),
              onChanged: (v) => setState(() => _selectedStudent = v),
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 14),
            _SectionLabel('Class / Subject'),
            _DropdownCard(
              hint: widget.state.classes.isEmpty
                  ? 'No classes — add in Manage tab'
                  : 'Select class',
              value: _selectedClass,
              items: widget.state.classes.map((c) => c.name).toList(),
              onChanged: (v) => setState(() => _selectedClass = v),
              icon: Icons.class_outlined,
            ),
            const SizedBox(height: 14),
            _SectionLabel('Fee Amount (₹)'),
            _InputCard(
              child: TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'))
                ],
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter amount' : null,
                decoration: const InputDecoration(
                  hintText: '0.00',
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.currency_rupee,
                      color: AppColors.navy, size: 20),
                ),
                style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 14),
            _SectionLabel('Date'),
            GestureDetector(
              onTap: _pickDate,
              child: _InputCard(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: AppColors.navy, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        DateFormat('dd MMMM yyyy').format(_date),
                        style: const TextStyle(
                            color: AppColors.navy,
                            fontSize: 15,
                            fontWeight: FontWeight.w500),
                      ),
                      const Spacer(),
                      const Icon(Icons.keyboard_arrow_down,
                          color: AppColors.muted),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _SectionLabel('Status'),
            _InputCard(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatusToggle(
                        label: 'Paid',
                        icon: Icons.check_circle_outline,
                        selected: _status == 'paid',
                        activeColor: AppColors.paid,
                        onTap: () => setState(() => _status = 'paid'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatusToggle(
                        label: 'Deducted',
                        icon: Icons.remove_circle_outline,
                        selected: _status == 'deducted',
                        activeColor: AppColors.deducted,
                        onTap: () => setState(() => _status = 'deducted'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            _SectionLabel('Digital Signature'),
            _InputCard(
              child: Column(
                children: [
                  Container(
                    height: 150,
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.ivory,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: _isSigning
                              ? AppColors.navy
                              : AppColors.border,
                          width: _isSigning ? 1.5 : 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        children: [
                          GestureDetector(
                            onPanStart: (d) {
                              setState(() {
                                _isSigning = true;
                                if (_sigPoints.isNotEmpty) {
                                  _sigPoints.add([null, null]);
                                }
                                _sigPoints.add([
                                  d.localPosition.dx,
                                  d.localPosition.dy
                                ]);
                              });
                            },
                            onPanUpdate: (d) {
                              setState(() => _sigPoints.add([
                                    d.localPosition.dx,
                                    d.localPosition.dy
                                  ]));
                            },
                            onPanEnd: (_) =>
                                setState(() => _isSigning = false),
                            child: CustomPaint(
                              painter:
                                  _SignaturePadPainter(_sigPoints),
                              child: Container(
                                  width: double.infinity,
                                  height: double.infinity),
                            ),
                          ),
                          if (_sigPoints.isEmpty)
                            const Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.gesture,
                                      color: AppColors.muted, size: 32),
                                  SizedBox(height: 6),
                                  Text('Sign here',
                                      style: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 13)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: _clearSignature,
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text('Clear'),
                          style: TextButton.styleFrom(
                              foregroundColor: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.save_outlined, color: Colors.white),
                label: const Text('Save Fee Record',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  shadowColor: AppColors.navy.withOpacity(0.4),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SignaturePadPainter extends CustomPainter {
  final List<List<double?>> points;
  _SignaturePadPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.navy
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path();
    bool newStroke = true;
    for (final p in points) {
      if (p[0] == null || p[1] == null) {
        newStroke = true;
        continue;
      }
      if (newStroke) {
        path.moveTo(p[0]!, p[1]!);
        newStroke = false;
      } else {
        path.lineTo(p[0]!, p[1]!);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

class ManageScreen extends StatelessWidget {
  final AppState state;
  const ManageScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: const Text('Manage',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ManageSection(
            title: 'Students',
            subtitle: '${state.students.length} registered',
            icon: Icons.person_outline,
            color: AppColors.navy,
            items: state.students.map((s) => _Item(s.id, s.name)).toList(),
            onAdd: (name) => state.addStudent(name),
            onDelete: (id) => state.removeStudent(id),
            addHint: 'Student name',
            addLabel: 'Add Student',
          ),
          const SizedBox(height: 20),
          _ManageSection(
            title: 'Classes',
            subtitle: '${state.classes.length} classes',
            icon: Icons.class_outlined,
            color: const Color(0xFF6B4EAF),
            items: state.classes.map((c) => _Item(c.id, c.name)).toList(),
            onAdd: (name) => state.addClass(name),
            onDelete: (id) => state.removeClass(id),
            addHint: 'e.g. Class 10 - Maths',
            addLabel: 'Add Class',
          ),
        ],
      ),
    );
  }
}

class _Item {
  final String id;
  final String name;
  _Item(this.id, this.name);
}

class _ManageSection extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<_Item> items;
  final Function(String) onAdd;
  final Function(String) onDelete;
  final String addHint;
  final String addLabel;

  const _ManageSection(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.color,
      required this.items,
      required this.onAdd,
      required this.onDelete,
      required this.addHint,
      required this.addLabel});

  @override
  State<_ManageSection> createState() => _ManageSectionState();
}

class _ManageSectionState extends State<_ManageSection> {
  final _ctrl = TextEditingController();

  void _add() {
    final val = _ctrl.text.trim();
    if (val.isEmpty) return;
    widget.onAdd(val);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 12,
              offset: Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                Icon(widget.icon, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15)),
                    Text(widget.subtitle,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.ivory,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(
                        hintText: widget.addHint,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                        hintStyle: const TextStyle(
                            color: AppColors.muted, fontSize: 13),
                      ),
                      style: const TextStyle(fontSize: 14),
                      onSubmitted: (_) => _add(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _add,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    elevation: 0,
                  ),
                  child: const Text('Add',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          const Divider(height: 0, color: AppColors.border),
          widget.items.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'No ${widget.title.toLowerCase()} added yet',
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 13),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: widget.items.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 0, color: AppColors.border),
                  itemBuilder: (ctx, i) {
                    final item = widget.items[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 2),
                      leading: CircleAvatar(
                        backgroundColor: widget.color.withOpacity(0.1),
                        radius: 18,
                        child: Text(
                          item.name.isNotEmpty
                              ? item.name[0].toUpperCase()
                              : '?',
                          style: TextStyle(
                              color: widget.color,
                              fontWeight: FontWeight.w700,
                              fontSize: 14),
                        ),
                      ),
                      title: Text(item.name,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.deducted, size: 20),
                        onPressed: () {
                          showDialog(
                            context: ctx,
                            builder: (_) => AlertDialog(
                              title: Text(
                                  'Remove ${widget.title.substring(0, widget.title.length - 1)}'),
                              content: Text(
                                  'Remove "${item.name}" from the list?'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Cancel')),
                                TextButton(
                                  onPressed: () {
                                    widget.onDelete(item.id);
                                    Navigator.pop(ctx);
                                  },
                                  child: const Text('Remove',
                                      style: TextStyle(
                                          color: AppColors.deducted)),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text.toUpperCase(),
          style: const TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1)),
    );
  }
}

class _InputCard extends StatelessWidget {
  final Widget child;
  const _InputCard({required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 6,
              offset: Offset(0, 2))
        ],
      ),
      child: child,
    );
  }
}

class _DropdownCard extends StatelessWidget {
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final IconData icon;

  const _DropdownCard(
      {required this.hint,
      required this.value,
      required this.items,
      required this.onChanged,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return _InputCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: DropdownButtonFormField<String>(
          value: value,
          hint: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.muted),
              const SizedBox(width: 10),
              Text(hint,
                  style: const TextStyle(
                      color: AppColors.muted, fontSize: 14)),
            ],
          ),
          decoration: const InputDecoration(border: InputBorder.none),
          icon: const Icon(Icons.keyboard_arrow_down,
              color: AppColors.muted),
          items: items
              .map((s) => DropdownMenuItem(
                    value: s,
                    child: Row(
                      children: [
                        Icon(icon, size: 16, color: AppColors.navy),
                        const SizedBox(width: 10),
                        Text(s,
                            style: const TextStyle(
                                color: AppColors.navy, fontSize: 14)),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: items.isEmpty ? null : onChanged,
          isExpanded: true,
        ),
      ),
    );
  }
}

class _StatusToggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _StatusToggle(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.activeColor,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? activeColor : AppColors.ivory,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: selected ? activeColor : AppColors.border,
              width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 18,
                color: selected ? Colors.white : AppColors.muted),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: selected ? Colors.white : AppColors.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
          ],
        ),
      ),
    );
  }
}