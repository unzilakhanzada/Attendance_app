// lib/main.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const AttendanceResultApp());
}

/// ---------------------- Models ----------------------
class Student {
  String id;
  String rollNo;
  String name;
  String email;
  String phone;
  String semester;
  String profilePicUrl; // optional string
  Student({
    required this.id,
    required this.rollNo,
    required this.name,
    required this.email,
    required this.phone,
    required this.semester,
    this.profilePicUrl = '',
  });
}

class AttendanceRecord {
  String id;
  String studentId;
  DateTime date;
  bool present;
  AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.date,
    required this.present,
  });
}

class ResultRecord {
  String id;
  String studentId;
  String subject;
  double marks;
  String semester;
  ResultRecord({
    required this.id,
    required this.studentId,
    required this.subject,
    required this.marks,
    required this.semester,
  });
}

/// ---------------------- In-memory "database" ----------------------
/// Note: Data resets on refresh. This is deliberate for FlutLab demo.
class InMemoryDB {
  static final List<Student> students = [];
  static final List<AttendanceRecord> attendance = [];
  static final List<ResultRecord> results = [];

  static void clearAll() {
    students.clear();
    attendance.clear();
    results.clear();
  }
}

/// ---------------------- App ----------------------
class AttendanceResultApp extends StatefulWidget {
  const AttendanceResultApp({super.key});
  @override
  State<AttendanceResultApp> createState() => _AttendanceResultAppState();
}

class _AttendanceResultAppState extends State<AttendanceResultApp> {
  bool _dark = false;
  String? _currentUserId; // student id when student logged in
  bool _isAdmin = false; // true when admin logged in

  void logout() {
    setState(() {
      _currentUserId = null;
      _isAdmin = false;
    });
  }

  void loginAsAdmin() {
    setState(() {
      _isAdmin = true;
      _currentUserId = null;
    });
  }

  void loginAsStudent(String studentId) {
    setState(() {
      _currentUserId = studentId;
      _isAdmin = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Attendance & Result',
      theme: ThemeData(useMaterial3: true, brightness: Brightness.light),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: (_currentUserId == null && !_isAdmin)
          ? AuthScreen(
              onAdminLogin: loginAsAdmin,
              onStudentLogin: loginAsStudent,
              toggleTheme: () => setState(() => _dark = !_dark))
          : (_isAdmin
              ? AdminHome(
                  onLogout: logout,
                  toggleTheme: () => setState(() => _dark = !_dark))
              : StudentHome(
                  studentId: _currentUserId!,
                  onLogout: logout,
                  toggleTheme: () => setState(() => _dark = !_dark))),
    );
  }
}

/// ---------------------- Authentication Screen ----------------------
class AuthScreen extends StatefulWidget {
  final VoidCallback onAdminLogin;
  final void Function(String studentId) onStudentLogin;
  final VoidCallback toggleTheme;
  const AuthScreen(
      {super.key,
      required this.onAdminLogin,
      required this.onStudentLogin,
      required this.toggleTheme});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _studentMode = true; // toggle between student login and admin login
  final _rollCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _adminUserCtrl = TextEditingController();
  final _adminPassCtrl = TextEditingController();
  String? _error;

  static const adminUsername = 'admin';
  static const adminPassword = 'admin123';

  @override
  void dispose() {
    _rollCtrl.dispose();
    _emailCtrl.dispose();
    _adminUserCtrl.dispose();
    _adminPassCtrl.dispose();
    super.dispose();
  }

  void _studentLogin() {
    final roll = _rollCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final found = InMemoryDB.students
        .where((s) =>
            s.rollNo == roll && s.email.toLowerCase() == email.toLowerCase())
        .toList();
    if (found.isEmpty) {
      setState(() => _error = 'No student found with that Roll No and Email.');
    } else {
      setState(() => _error = null);
      widget.onStudentLogin(found.first.id);
    }
  }

  void _adminLogin() {
    final user = _adminUserCtrl.text.trim();
    final pass = _adminPassCtrl.text.trim();
    if (user == adminUsername && pass == adminPassword) {
      setState(() => _error = null);
      widget.onAdminLogin();
    } else {
      setState(() => _error = 'Invalid admin credentials.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance & Results - Login'),
        actions: [
          IconButton(
              onPressed: widget.toggleTheme,
              icon: const Icon(Icons.brightness_6))
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  ToggleButtons(
                    isSelected: [_studentMode, !_studentMode],
                    onPressed: (i) => setState(() => _studentMode = (i == 0)),
                    children: const [
                      Padding(
                          padding: EdgeInsets.all(8), child: Text('Student')),
                      Padding(padding: EdgeInsets.all(8), child: Text('Admin'))
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_studentMode) ...[
                    TextField(
                        controller: _rollCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Roll No')),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _emailCtrl,
                        decoration: const InputDecoration(labelText: 'Email')),
                    const SizedBox(height: 12),
                    ElevatedButton(
                        onPressed: _studentLogin,
                        child: const Text('Student Login')),
                    const SizedBox(height: 6),
                    const Text(
                        'If you are testing: first switch to Admin and add a student.'),
                  ] else ...[
                    TextField(
                        controller: _adminUserCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Username')),
                    const SizedBox(height: 8),
                    TextField(
                        controller: _adminPassCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Password'),
                        obscureText: true),
                    const SizedBox(height: 12),
                    ElevatedButton(
                        onPressed: _adminLogin,
                        child: const Text('Admin Login')),
                    const SizedBox(height: 6),
                    Text(
                        'Admin demo credentials: username: admin, password: admin123',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                  const SizedBox(height: 12),
                  if (_error != null)
                    Text(_error!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------------------- Student Home ----------------------
class StudentHome extends StatefulWidget {
  final String studentId;
  final VoidCallback onLogout;
  final VoidCallback toggleTheme;
  const StudentHome(
      {super.key,
      required this.studentId,
      required this.onLogout,
      required this.toggleTheme});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  Student get me =>
      InMemoryDB.students.firstWhere((s) => s.id == widget.studentId);
  List<AttendanceRecord> get myAttendance => InMemoryDB.attendance
      .where((a) => a.studentId == widget.studentId)
      .toList();
  List<ResultRecord> get myResults =>
      InMemoryDB.results.where((r) => r.studentId == widget.studentId).toList();

  void _markToday(bool present) {
    final today =
        DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final existing = InMemoryDB.attendance.firstWhere(
      (a) =>
          a.studentId == widget.studentId &&
          a.date.year == today.year &&
          a.date.month == today.month &&
          a.date.day == today.day,
      orElse: () => AttendanceRecord(
          id: '', studentId: '', date: DateTime.now(), present: false),
    );
    if (existing.id == '') {
      InMemoryDB.attendance.add(AttendanceRecord(
          id: UniqueKey().toString(),
          studentId: widget.studentId,
          date: today,
          present: present));
    } else {
      existing.present = present;
    }
    setState(() {});
  }

  String _attendanceSummary() {
    final total = myAttendance.length;
    final presentCount = myAttendance.where((a) => a.present).length;
    if (total == 0) return 'No attendance records';
    final pct = (presentCount / total * 100).toStringAsFixed(1);
    return '$presentCount / $total present (~$pct%)';
  }

  @override
  Widget build(BuildContext context) {
    final lastAttendance = myAttendance.isEmpty ? null : myAttendance.last;
    final today =
        DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final hasToday = myAttendance.any((a) =>
        a.date.year == today.year &&
        a.date.month == today.month &&
        a.date.day == today.day);
    final todayStatus = hasToday
        ? (myAttendance
                .firstWhere((a) =>
                    a.date.year == today.year &&
                    a.date.month == today.month &&
                    a.date.day == today.day)
                .present
            ? 'Present'
            : 'Absent')
        : 'Not marked';

    return Scaffold(
      appBar: AppBar(
        title: Text('Student: ${me.name}'),
        actions: [
          IconButton(
              onPressed: widget.toggleTheme,
              icon: const Icon(Icons.brightness_6)),
          IconButton(
              onPressed: widget.onLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                  child: Text(me.name.isNotEmpty ? me.name[0] : '?')),
              title: Text('${me.name} (${me.rollNo})'),
              subtitle: Text(
                  'Semester: ${me.semester}\nEmail: ${me.email}\nPhone: ${me.phone}'),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                child: Card(
                    child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text('Attendance: ${_attendanceSummary()}')))),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _markToday(true),
              child: const Text('Mark Present Today'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _markToday(false),
              child: const Text('Mark Absent Today'),
            )
          ]),
          const SizedBox(height: 12),
          ListTile(
            title: const Text('Today status'),
            subtitle: Text(todayStatus +
                (lastAttendance == null
                    ? ''
                    : '\nLast record: ${DateFormat.yMMMd().format(lastAttendance.date)} - ${lastAttendance.present ? 'Present' : 'Absent'}')),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: DefaultTabController(
              length: 2,
              child: Column(children: [
                const TabBar(tabs: [
                  Tab(text: 'Attendance History'),
                  Tab(text: 'Results')
                ]),
                Expanded(
                  child: TabBarView(children: [
                    // Attendance history
                    myAttendance.isEmpty
                        ? const Center(child: Text('No attendance records yet'))
                        : ListView.builder(
                            itemCount: myAttendance.length,
                            itemBuilder: (ctx, i) {
                              final a = myAttendance[i];
                              return ListTile(
                                leading: Icon(
                                    a.present
                                        ? Icons.check_circle
                                        : Icons.remove_circle,
                                    color:
                                        a.present ? Colors.green : Colors.red),
                                title: Text(DateFormat.yMMMd().format(a.date)),
                                subtitle:
                                    Text(a.present ? 'Present' : 'Absent'),
                              );
                            },
                          ),
                    // Results
                    myResults.isEmpty
                        ? const Center(child: Text('No results uploaded yet'))
                        : ListView.builder(
                            itemCount: myResults.length,
                            itemBuilder: (ctx, i) {
                              final r = myResults[i];
                              return ListTile(
                                title: Text('${r.subject} — ${r.marks}'),
                                subtitle: Text('Semester: ${r.semester}'),
                              );
                            },
                          ),
                  ]),
                )
              ]),
            ),
          )
        ]),
      ),
    );
  }
}

/// ---------------------- Admin Home ----------------------
class AdminHome extends StatefulWidget {
  final VoidCallback onLogout;
  final VoidCallback toggleTheme;
  const AdminHome(
      {super.key, required this.onLogout, required this.toggleTheme});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  List<Student> get students => InMemoryDB.students;
  List<AttendanceRecord> get attendance => InMemoryDB.attendance;
  List<ResultRecord> get results => InMemoryDB.results;

  final _tfRoll = TextEditingController();
  final _tfName = TextEditingController();
  final _tfEmail = TextEditingController();
  final _tfPhone = TextEditingController();
  final _tfSemester = TextEditingController();

  @override
  void dispose() {
    _tfRoll.dispose();
    _tfName.dispose();
    _tfEmail.dispose();
    _tfPhone.dispose();
    _tfSemester.dispose();
    super.dispose();
  }

  void _addStudent() {
    _tfRoll.clear();
    _tfName.clear();
    _tfEmail.clear();
    _tfPhone.clear();
    _tfSemester.clear();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Add Student'),
          content: SingleChildScrollView(
            child: Column(children: [
              TextField(
                  controller: _tfRoll,
                  decoration: const InputDecoration(labelText: 'Roll No')),
              TextField(
                  controller: _tfName,
                  decoration: const InputDecoration(labelText: 'Name')),
              TextField(
                  controller: _tfEmail,
                  decoration: const InputDecoration(labelText: 'Email')),
              TextField(
                  controller: _tfPhone,
                  decoration: const InputDecoration(labelText: 'Phone')),
              TextField(
                  controller: _tfSemester,
                  decoration: const InputDecoration(labelText: 'Semester')),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final roll = _tfRoll.text.trim();
                final name = _tfName.text.trim();
                final email = _tfEmail.text.trim();
                final phone = _tfPhone.text.trim();
                final sem = _tfSemester.text.trim();
                if (roll.isEmpty || name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Roll & Name required')));
                  return;
                }
                final s = Student(
                    id: UniqueKey().toString(),
                    rollNo: roll,
                    name: name,
                    email: email,
                    phone: phone,
                    semester: sem);
                setState(() => InMemoryDB.students.add(s));
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _deleteStudent(Student s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete student?'),
        content: Text('Delete ${s.name} (${s.rollNo}) and all related data?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                InMemoryDB.students.removeWhere((x) => x.id == s.id);
                InMemoryDB.attendance.removeWhere((a) => a.studentId == s.id);
                InMemoryDB.results.removeWhere((r) => r.studentId == s.id);
              });
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _markAttendanceForStudent(Student s) {
    DateTime selected = DateTime.now();
    bool present = true;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Mark attendance for ${s.name}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            const Text('Date: '),
            TextButton(
              onPressed: () async {
                final picked = await showDatePicker(
                    context: ctx,
                    initialDate: selected,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100));
                if (picked != null) {
                  selected = DateTime(picked.year, picked.month, picked.day);
                }
                setState(() {});
              },
              child: Text(DateFormat.yMMMd().format(selected)),
            ),
          ]),
          Row(children: [
            const Text('Status: '),
            DropdownButton<bool>(
                value: present,
                items: const [
                  DropdownMenuItem(value: true, child: Text('Present')),
                  DropdownMenuItem(value: false, child: Text('Absent'))
                ],
                onChanged: (v) => present = v ?? true),
          ]),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              // remove existing for that date if exists, then add
              InMemoryDB.attendance.removeWhere((a) =>
                  a.studentId == s.id &&
                  a.date.year == selected.year &&
                  a.date.month == selected.month &&
                  a.date.day == selected.day);
              InMemoryDB.attendance.add(AttendanceRecord(
                  id: UniqueKey().toString(),
                  studentId: s.id,
                  date: selected,
                  present: present));
              setState(() {});
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  void _uploadResult(Student s) {
    final subjCtrl = TextEditingController();
    final marksCtrl = TextEditingController();
    final semCtrl = TextEditingController(text: s.semester);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Upload result for ${s.name}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: subjCtrl,
              decoration: const InputDecoration(labelText: 'Subject')),
          TextField(
              controller: marksCtrl,
              decoration: const InputDecoration(labelText: 'Marks (numeric)'),
              keyboardType: TextInputType.number),
          TextField(
              controller: semCtrl,
              decoration: const InputDecoration(labelText: 'Semester')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final sub = subjCtrl.text.trim();
              final marks = double.tryParse(marksCtrl.text.trim()) ?? 0.0;
              final sem = semCtrl.text.trim();
              if (sub.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Subject required')));
                return;
              }
              InMemoryDB.results.add(ResultRecord(
                  id: UniqueKey().toString(),
                  studentId: s.id,
                  subject: sub,
                  marks: marks,
                  semester: sem));
              setState(() {});
              Navigator.pop(ctx);
            },
            child: const Text('Upload'),
          ),
        ],
      ),
    );
  }

  Widget _studentTile(Student s) {
    // compute attendance percentage
    final records =
        InMemoryDB.attendance.where((a) => a.studentId == s.id).toList();
    final total = records.length;
    final present = records.where((r) => r.present).length;
    final pct =
        total == 0 ? 'N/A' : ((present / total * 100).toStringAsFixed(1) + '%');

    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(s.name.isNotEmpty ? s.name[0] : '?')),
        title: Text('${s.name} (${s.rollNo})'),
        subtitle: Text(
            'Semester: ${s.semester}\nEmail: ${s.email}\nAttendance: $pct'),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'mark') _markAttendanceForStudent(s);
            if (v == 'result') _uploadResult(s);
            if (v == 'delete') _deleteStudent(s);
          },
          itemBuilder: (ctx) => const [
            PopupMenuItem(value: 'mark', child: Text('Mark/Update Attendance')),
            PopupMenuItem(value: 'result', child: Text('Upload Result')),
            PopupMenuItem(value: 'delete', child: Text('Delete Student')),
          ],
        ),
      ),
    );
  }

  void _seedSampleData() {
    setState(() {
      InMemoryDB.clearAll();
      final s1 = Student(
          id: UniqueKey().toString(),
          rollNo: 'S101',
          name: 'Ali Khan',
          email: 'ali@example.com',
          phone: '03000000001',
          semester: 'Fall 2025');
      final s2 = Student(
          id: UniqueKey().toString(),
          rollNo: 'S102',
          name: 'Sara Ali',
          email: 'sara@example.com',
          phone: '03000000002',
          semester: 'Fall 2025');
      InMemoryDB.students.addAll([s1, s2]);
      InMemoryDB.attendance.add(AttendanceRecord(
          id: UniqueKey().toString(),
          studentId: s1.id,
          date: DateTime.now().subtract(const Duration(days: 2)),
          present: true));
      InMemoryDB.attendance.add(AttendanceRecord(
          id: UniqueKey().toString(),
          studentId: s1.id,
          date: DateTime.now().subtract(const Duration(days: 1)),
          present: false));
      InMemoryDB.results.add(ResultRecord(
          id: UniqueKey().toString(),
          studentId: s1.id,
          subject: 'Math',
          marks: 85,
          semester: 'Fall 2025'));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
              onPressed: widget.toggleTheme,
              icon: const Icon(Icons.brightness_6)),
          IconButton(
              onPressed: widget.onLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Row(children: [
            ElevatedButton.icon(
                onPressed: _addStudent,
                icon: const Icon(Icons.person_add),
                label: const Text('Add Student')),
            const SizedBox(width: 8),
            ElevatedButton.icon(
                onPressed: _seedSampleData,
                icon: const Icon(Icons.auto_fix_high),
                label: const Text('Seed Sample Data')),
            const SizedBox(width: 8),
            ElevatedButton.icon(
                onPressed: () {
                  setState(() {});
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh')),
            const Spacer(),
            Text('Students: ${students.length}',
                style: Theme.of(context).textTheme.bodyLarge),
          ]),
          const SizedBox(height: 12),
          Expanded(
            child: students.isEmpty
                ? const Center(
                    child: Text(
                        'No students. Add students using the button above.'))
                : ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (ctx, i) => _studentTile(students[i]),
                  ),
          ),
        ]),
      ),
    );
  }
}
