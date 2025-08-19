import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:intl/intl.dart';

void main() {
  runApp(TaskManagerApp());
}

class TaskManagerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'مدير المهام',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AppTheme {
  static final lightTheme = ThemeData(
    primaryColor: Color(0xFF6C63FF),
    colorScheme: ColorScheme.light(
      primary: Color(0xFF6C63FF),
      secondary: Color(0xFFFF6584),
      background: Color(0xFFF8F9FA),
    ),
    fontFamily: 'Tajawal',
    appBarTheme: AppBarTheme(
      backgroundColor: Color(0xFF6C63FF),
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
  );

  static final darkTheme = ThemeData(
    primaryColor: Color(0xFF6C63FF),
    colorScheme: ColorScheme.dark(
      primary: Color(0xFF6C63FF),
      secondary: Color(0xFFFF6584),
      background: Color(0xFF121212),
    ),
    fontFamily: 'Tajawal',
    appBarTheme: AppBarTheme(
      backgroundColor: Color(0xFF1E1E1E),
      elevation: 0,
      centerTitle: true,
    ),
  );
}

class TaskController extends GetxController {
  var tasks = <Task>[].obs;
  var profileImage = Rxn<File>();
  var isLoading = false.obs;

  void addTask(String title, String details, DateTime date) {
    tasks.add(Task(
      title: title,
      details: details,
      date: date,
      isCompleted: false,
    ));
  }

  void toggleTaskCompletion(int index) {
    tasks[index].isCompleted = !tasks[index].isCompleted;
    tasks.refresh();
  }

  void deleteTask(int index) {
    tasks.removeAt(index);
  }

  void updateProfileImage(File image) {
    profileImage.value = image;
  }

  List<Task> get completedTasks => tasks.where((task) => task.isCompleted).toList();
  List<Task> get pendingTasks => tasks.where((task) => !task.isCompleted).toList();
}

class Task {
  final String title;
  final String details;
  final DateTime date;
  bool isCompleted;

  Task({
    required this.title,
    required this.details,
    required this.date,
    required this.isCompleted,
  });
}

class SplashScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Future.delayed(Duration(seconds: 2), () {
      Get.off(() => HomeScreen());
    });

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6C63FF),
              Color(0xFF9D4EDD),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.task_alt_rounded, size: 80, color: Colors.white),
              SizedBox(height: 20),
              Text(
                'مدير المهام',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'نظم مهامك بكل سهولة',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final TaskController controller = Get.put(TaskController());
  final TextEditingController titleController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      controller.updateProfileImage(File(pickedImage.path));
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF6C63FF),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) selectedDate.value = picked;
  }

  void _addTask() {
    if (titleController.text.isNotEmpty && detailsController.text.isNotEmpty) {
      controller.addTask(
        titleController.text,
        detailsController.text,
        selectedDate.value ?? DateTime.now(),
      );
      titleController.clear();
      detailsController.clear();
      selectedDate.value = null;

      Get.snackbar(
        'تمت الإضافة',
        'تمت إضافة المهمة بنجاح',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        borderRadius: 12,
        margin: EdgeInsets.all(16),
      );
    } else {
      Get.snackbar(
        'خطأ',
        'يرجى ملء جميع الحقول',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        borderRadius: 12,
        margin: EdgeInsets.all(16),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('مدير المهام'),

      ),
      drawer: _buildDrawer(),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAddTaskSection(),
            SizedBox(height: 30),
            _buildTasksHeader(),
            SizedBox(height: 16),
            _buildTasksList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddTaskSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'إضافة مهمة جديدة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C63FF),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'عنوان المهمة',
                prefixIcon: Icon(Icons.title, color: Color(0xFF6C63FF)),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: detailsController,
              decoration: InputDecoration(
                labelText: 'تفاصيل المهمة',
                prefixIcon: Icon(Icons.description, color: Color(0xFF6C63FF)),
              ),
              maxLines: 3,
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.calendar_today, size: 18),
                    label: Text('اختيار التاريخ'),
                    onPressed: _selectDate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Obx(() => selectedDate.value != null
                    ? Text(
                  DateFormat('yyyy/MM/dd').format(selectedDate.value!),
                  style: TextStyle(fontWeight: FontWeight.bold),
                )
                    : SizedBox.shrink()),
              ],
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(Icons.add_task, size: 20),
                label: Text('إضافة المهمة'),
                onPressed: _addTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksHeader() {
    return Row(
      children: [
        Text(
          'مهامي',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Theme.of(Get.context!).colorScheme.primary,
          ),
        ),
        Spacer(),
        Obx(() => Text(
          '${controller.tasks.length} مهمة',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        )),
      ],
    );
  }

  Widget _buildTasksList() {
    return Obx(() => controller.tasks.isEmpty
        ? _buildEmptyState()
        : ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: controller.tasks.length,
      separatorBuilder: (context, index) => SizedBox(height: 12),
      itemBuilder: (context, index) => _buildTaskItem(controller.tasks[index], index),
    ));
  }

  Widget _buildEmptyState() {
    return Container(
      padding: EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.task_alt_outlined, size: 64, color: Colors.grey[300]),
          SizedBox(height: 16),
          Text(
            'لا توجد مهام حالياً',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'ابدأ بإضافة مهمة جديدة',
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskItem(Task task, int index) {
    return Dismissible(
      key: Key('${task.title}-$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        child: Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) => controller.deleteTask(index),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Checkbox(
            value: task.isCompleted,
            onChanged: (value) => controller.toggleTaskCompletion(index),
            shape: CircleBorder(),
            activeColor: Color(0xFF6C63FF),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              color: task.isCompleted ? Colors.grey : null,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 4),
              Text(
                task.details,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey[600],
                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              SizedBox(height: 4),
              Text(
                DateFormat('yyyy/MM/dd').format(task.date),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
          trailing: Icon(
            task.isCompleted ? Icons.check_circle : Icons.access_time,
            color: task.isCompleted ? Colors.green : Colors.orange,
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6C63FF),
              Color(0xFF9D4EDD),
            ],
          ),
        ),
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text('المستخدم'),
              accountEmail: Text('user@example.com'),
              currentAccountPicture: GestureDetector(
                onTap: _pickImage,
                child: Obx(() => CircleAvatar(
                  backgroundColor: Colors.white,
                  backgroundImage: controller.profileImage.value != null
                      ? FileImage(controller.profileImage.value!)
                      : null,
                  child: controller.profileImage.value == null
                      ? Icon(Icons.person, color: Color(0xFF6C63FF))
                      : null,
                )),
              ),
              decoration: BoxDecoration(color: Colors.transparent),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _buildDrawerItem(
                      icon: Icons.done_all,
                      title: 'المهام المكتملة',
                      count: controller.completedTasks.length,
                      onTap: () => Get.to(() => TasksScreen(
                        title: 'المهام المكتملة',
                        tasks: controller.completedTasks,
                      )),
                    ),
                    _buildDrawerItem(
                      icon: Icons.pending_actions,
                      title: 'المهام غير المكتملة',
                      count: controller.pendingTasks.length,
                      onTap: () => Get.to(() => TasksScreen(
                        title: 'المهام غير المكتملة',
                        tasks: controller.pendingTasks,
                      )),
                    ),
                    Divider(indent: 20, endIndent: 20),
                    _buildDrawerItem(
                      icon: Icons.settings,
                      title: 'الإعدادات',
                      onTap: () {},
                    ),
                    _buildDrawerItem(
                      icon: Icons.help,
                      title: 'المساعدة',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    int count = 0,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Color(0xFF6C63FF).withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Color(0xFF6C63FF), size: 20),
      ),
      title: Text(title),
      trailing: count > 0
          ? Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Color(0xFF6C63FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          count.toString(),
          style: TextStyle(color: Colors.white, fontSize: 12),
        ),
      )
          : null,
      onTap: onTap,
    );
  }
}

class TasksScreen extends StatelessWidget {
  final String title;
  final List<Task> tasks;

  TasksScreen({required this.title, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: tasks.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey[300]),
            SizedBox(height: 16),
            Text(
              'لا توجد مهام',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: tasks.length,
        itemBuilder: (context, index) => Card(
          elevation: 1,
          margin: EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            title: Text(tasks[index].title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(tasks[index].details),
                SizedBox(height: 4),
                Text(
                  DateFormat('yyyy/MM/dd').format(tasks[index].date),
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            trailing: Icon(
              tasks[index].isCompleted ? Icons.check_circle : Icons.access_time,
              color: tasks[index].isCompleted ? Colors.green : Colors.orange,
            ),
          ),
        ),
      ),
    );
  }
}