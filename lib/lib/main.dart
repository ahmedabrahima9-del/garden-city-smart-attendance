import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Garden City Smart Attendance',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, String>> students = [];
  List<Map<String, String>> attendance = [];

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
    final savedAttendance = prefs.getString('attendance');

    setState(() {
      if (savedStudents != null) {
        students = List<Map<String, String>>.from(
          (jsonDecode(savedStudents) as List).map(
            (e) => Map<String, String>.from(e),
          ),
        );
      }

      if (savedAttendance != null) {
        attendance = List<Map<String, String>>.from(
          (jsonDecode(savedAttendance) as List).map(
            (e) => Map<String, String>.from(e),
          ),
        );
      }
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('students', jsonEncode(students));
    await prefs.setString('attendance', jsonEncode(attendance));
  }

  void addStudent() {
    final name = nameController.text.trim();
    final id = idController.text.trim();

    if (name.isEmpty || id.isEmpty) return;

    if (students.any((student) => student['id'] == id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرقم الجامعي موجود مسبقاً')),
      );
      return;
    }

    setState(() {
      students.add({'name': name, 'id': id});
    });

    saveData();

    nameController.clear();
    idController.clear();
    Navigator.pop(context);
  }

  void markAttendance(Map<String, String> student) {
    final today = DateTime.now().toString().substring(0, 10);
    final id = student['id']!;

    final alreadyMarked = attendance.any(
      (record) => record['id'] == id && record['date'] == today,
    );

    if (alreadyMarked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تسجيل حضور الطالب اليوم مسبقاً')),
      );
      return;
    }

    setState(() {
      attendance.add({
        'name': student['name']!,
        'id': id,
        'date': today,
        'time': TimeOfDay.now().format(context),
      });
    });

    saveData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تسجيل الحضور بنجاح')),
    );
  }

  void showAddStudentDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة طالب'),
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
      ),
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
    final today = DateTime.now().toString().substring(0, 10);

    final todayAttendance = attendance
        .where((record) => record['date'] == today)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Garden City Attendance'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('الطلاب'),
                        Text(
                          '${students.length}',
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('حضور اليوم'),
                        Text(
                          '${todayAttendance.length}',
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: showAddStudentDialog,
                icon: const Icon(Icons.person_add),
                label: const Text('إضافة طالب جديد'),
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
                  ? const Center(child: Text('لا يوجد طلاب حتى الآن'))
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
                              onPressed: () => markAttendance(student),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
