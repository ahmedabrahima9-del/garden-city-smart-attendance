
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const GardenAttendanceApp());
}

class GardenAttendanceApp extends StatelessWidget {
  const GardenAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Garden City Attendance',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF173B5B),
        ),
        fontFamily: 'Roboto',
      ),
      home: const AttendanceHome(),
    );
  }
}

class AttendanceHome extends StatefulWidget {
  const AttendanceHome({super.key});

  @override
  State<AttendanceHome> createState() => _AttendanceHomeState();
}

class _AttendanceHomeState extends State<AttendanceHome> {
  List<Map<String, dynamic>> students = [];
  List<Map<String, dynamic>> attendance = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedStudents = prefs.getString('students');
    final savedAttendance = prefs.getString('attendance');

    setState(() {
      if (savedStudents != null) {
        students = List<Map<String, dynamic>>.from(
          jsonDecode(savedStudents),
        );
      }

      if (savedAttendance != null) {
        attendance = List<Map<String, dynamic>>.from(
          jsonDecode(savedAttendance),
        );
      }

      loading = false;
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('students', jsonEncode(students));
    await prefs.setString('attendance', jsonEncode(attendance));
  }

  Future<void> addStudent() async {
    final nameController = TextEditingController();
    final idController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة طالب جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الطالب',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            TextField(
              controller: idController,
              decoration: const InputDecoration(
                labelText: 'الرقم الجامعي',
                prefixIcon: Icon(Icons.badge),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final id = idController.text.trim();

              if (name.isEmpty || id.isEmpty) return;

              if (students.any((s) => s['id'] == id)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('الرقم الجامعي مسجل مسبقاً'),
                  ),
                );
                return;
              }

              setState(() {
                students.add({
                  'name': name,
                  'id': id,
                });
              });

              await saveData();

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('حفظ الطالب'),
          ),
        ],
      ),
    );
  }

  Future<void> markAttendance(
    Map<String, dynamic> student,
  ) async {
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);

    final alreadyMarked = attendance.any(
      (record) =>
          record['id'] == student['id'] &&
          record['date'] == today,
    );

    if (alreadyMarked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تسجيل حضور هذا الطالب اليوم بالفعل'),
        ),
      );
      return;
    }

    setState(() {
      attendance.add({
        'name': student['name'],
        'id': student['id'],
        'date': today,
        'time': DateFormat('hh:mm a').format(now),
      });
    });

    await saveData();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تسجيل حضور ${student['name']} بنجاح'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final todayCount = attendance
        .where((record) => record['date'] == today)
        .length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF173B5B),
          foregroundColor: Colors.white,
          title: const Text(
            'Garden City Attendance',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: addStudent,
          icon: const Icon(Icons.person_add),
          label: const Text('إضافة طالب'),
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF173B5B),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.fingerprint,
                          color: Colors.white,
                          size: 55,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'نظام الحضور الذكي',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Garden City University',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          DateFormat('yyyy/MM/dd').format(DateTime.now()),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          'عدد الطلاب',
                          students.length.toString(),
                          Icons.people,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statCard(
                          'حضور اليوم',
                          todayCount.toString(),
                          Icons.check_circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'قائمة الطلاب',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (students.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Text(
                          'لا يوجد طلاب حتى الآن\nاضغط إضافة طالب للبدء',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ...students.map((student) {
                    final marked = attendance.any(
                      (record) =>
                          record['id'] == student['id'] &&
                          record['date'] == today,
                    );

                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person),
                        ),
                        title: Text(student['name']),
                        subtitle: Text('الرقم الجامعي: ${student['id']}'),
                        trailing: marked
                            ? const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              )
                            : IconButton(
                                icon: const Icon(
                                  Icons.fingerprint,
                                  size: 30,
                                  color: Color(0xFF173B5B),
                                ),
                                onPressed: () => markAttendance(student),
                              ),
                      ),
                    );
                  }),
                  const SizedBox(height: 25),
                  const Text(
                    'سجل حضور اليوم',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ...attendance
                      .where((record) => record['date'] == today)
                      .map(
                        (record) => ListTile(
                          leading: const Icon(
                            Icons.verified,
                            color: Colors.green,
                          ),
                          title: Text(record['name']),
                          subtitle: Text(
                            '${record['id']} • ${record['time']}',
                          ),
                        ),
                      ),
                  const SizedBox(height: 80),
                ],
              ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 30, color: const Color(0xFF173B5B)),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}
