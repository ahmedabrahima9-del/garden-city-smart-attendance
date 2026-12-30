import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const GardenCityApp());
}

class GardenCityApp extends StatelessWidget {
  const GardenCityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Garden City Smart Attendance',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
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
  List<Map<String, String>> students = [];
  List<Map<String, String>> records = [];

  final nameController = TextEditingController();
  final idController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedStudents = prefs.getString('students');
    final savedRecords = prefs.getString('records');

    if (!mounted) return;

    setState(() {
      if (savedStudents != null) {
        students = (jsonDecode(savedStudents) as List)
            .map((e) => Map<String, String>.from(e))
            .toList();
      }

      if (savedRecords != null) {
        records = (jsonDecode(savedRecords) as List)
            .map((e) => Map<String, String>.from(e))
            .toList();
      }
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('students', jsonEncode(students));
    await prefs.setString('records', jsonEncode(records));
  }

  void addStudent() {
    final name = nameController.text.trim();
    final id = idController.text.trim();

    if (name.isEmpty || id.isEmpty) {
      return;
    }

    if (students.any((s) => s['id'] == id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرقم الجامعي موجود مسبقاً'),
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

    saveData();

    nameController.clear();
    idController.clear();

    Navigator.pop(context);
  }

  void markAttendance(Map<String, String> student) {
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final id = student['id']!;

    final alreadyPresent = records.any(
      (r) => r['id'] == id && r['date'] == today,
    );

    if (alreadyPresent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تسجيل حضور الطالب اليوم مسبقاً'),
        ),
      );
      return;
    }

    setState(() {
      records.add({
        'name': student['name']!,
        'id': id,
        'date': today,
        'time': TimeOfDay.now().format(context),
      });
    });

    saveData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم تسجيل الحضور بنجاح'),
      ),
    );
  }

  void openAddStudent() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة طالب جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الطالب',
                ),
              ),
              TextField(
                controller: idController,
                decoration: const InputDecoration(
                  labelText: 'الرقم الجامعي',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: addStudent,
              child: const Text('حفظ'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final todayRecords =
        records.where((r) => r['date'] == today).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Garden City Attendance'),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text('عدد الطلاب'),
                            Text(
                              '${students.length}',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text('حضور اليوم'),
                            Text(
                              '${todayRecords.length}',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: openAddStudent,
                  icon: const Icon(Icons.person_add),
                  label: const Text('إضافة طالب'),
                ),
              ),
              const SizedBox(height: 15),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'قائمة الطلاب',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: students.isEmpty
                    ? const Center(
                        child: Text('لا يوجد طلاب مسجلون'),
                      )
                    : ListView.builder(
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];

                          return Card(
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.person),
                              ),
                              title: Text(student['name']!),
                              subtitle: Text(student['id']!),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.fingerprint,
                                  color: Colors.teal,
                                ),
                                onPressed: () {
                                  markAttendance(student);
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
