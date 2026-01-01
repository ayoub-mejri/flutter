// lib/ui/home_page.dart
import 'package:date_picker_timeline/date_picker_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_to_do_app/controllers/task_controller.dart';
import 'package:flutter_to_do_app/services/notification_services.dart';
import 'package:flutter_to_do_app/services/theme_services.dart';
import 'package:flutter_to_do_app/ui/add_task_bar.dart';
import 'package:flutter_to_do_app/ui/theme.dart';
import 'package:flutter_to_do_app/ui/widgets/button.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime _selectedDate = DateTime.now();
  final TaskController _taskController = Get.put(TaskController());
  late final NotifyHelper _notifyHelper;

  @override
  void initState() {
    super.initState();
    _notifyHelper = Get.find<NotifyHelper>();
    _taskController.getTasks();
    _scheduleAllTaskNotifications();
  }

  void _scheduleAllTaskNotifications() {
    final now = DateTime.now();
    for (var task in _taskController.taskList) {
      if (task.isCompleted == 1) continue;

      try {
        final date = DateFormat.yMd().parse(task.date!);
        final time = DateFormat("HH:mm").parse(task.startTime!);
        final taskDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);

        DateTime notifTime = task.remind == null || task.remind == 0
            ? taskDateTime
            : taskDateTime.subtract(Duration(minutes: task.remind!));

        if (notifTime.isAfter(now)) {
          _notifyHelper.scheduleTaskNotifications(task);  // avec un "s"
        }
      } catch (e) {
        if (kDebugMode) print("Erreur parsing tâche ${task.title}: $e");
      }
    }
    _notifyHelper.checkPendingNotifications();
  }

  @override
  Widget build(BuildContext context) {
    // CORRIGÉ : size défini ici
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;

    return Scaffold(
      appBar: _appBar(),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.05,
                vertical: size.height * 0.01,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat.yMMMMd().format(DateTime.now()),
                        style: subHeadingStyle.copyWith(fontSize: isSmallScreen ? 14 : 16),
                      ),
                      SizedBox(height: 4),
                      Text("Today", style: headingStyle.copyWith(fontSize: isSmallScreen ? 20 : 24)),
                    ],
                  ),
                  MyButton(
                    label: "+ Add Task",
                    onTap: () async {
                      await Get.to(() => AddTaskpage());
                      _taskController.getTasks();
                      _scheduleAllTaskNotifications();
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: size.height * 0.02),

            // DATE PICKER
            SizedBox(
              height: size.height * 0.12,
              child: DatePicker(
                DateTime.now(),
                initialSelectedDate: DateTime.now(),
                selectionColor: primaryClr,
                selectedTextColor: Colors.white,
                dateTextStyle: GoogleFonts.lato(
                  textStyle: TextStyle(
                    fontSize: isSmallScreen ? 16 : 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                dayTextStyle: GoogleFonts.lato(
                  textStyle: TextStyle(
                    fontSize: isSmallScreen ? 10 : 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                monthTextStyle: GoogleFonts.lato(
                  textStyle: TextStyle(
                    fontSize: isSmallScreen ? 12 : 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                onDateChange: (date) => setState(() => _selectedDate = date),
              ),
            ),

            SizedBox(height: size.height * 0.02),

            // LISTE DES TÂCHES
            Expanded(child: _showTasks(isSmallScreen, size)),
          ],
        ),
      ),
    );
  }

  Widget _showTasks(bool isSmallScreen, Size size) {
    return Obx(() {
      final filteredTasks = _taskController.taskList
          .where((t) => t.date == DateFormat.yMd().format(_selectedDate))
          .toList();

      if (filteredTasks.isEmpty) {
        return Center(
          child: Text("No tasks yet!", style: subTitleStyle.copyWith(fontSize: isSmallScreen ? 14 : 16)),
        );
      }

      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
        itemCount: filteredTasks.length,
        itemBuilder: (_, i) => _buildTaskCard(filteredTasks[i], isSmallScreen),
      );
    });
  }

  Widget _buildTaskCard(task, bool isSmallScreen) {
    return GestureDetector(
      onTap: () => _showBottomSheet(context, task),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6),
        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
        decoration: BoxDecoration(
          color: _getBGClr(task.color ?? 0),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title ?? "",
                    style: titleStyle.copyWith(fontSize: isSmallScreen ? 15 : 17),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, color: Colors.grey[400], size: isSmallScreen ? 16 : 18),
                      SizedBox(width: 4),
                      Text(
                        "${task.startTime} - ${task.endTime}",
                        style: GoogleFonts.lato(
                          textStyle: TextStyle(fontSize: isSmallScreen ? 12 : 13, color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  // CORRIGÉ : .copyWith() au lieu de |
                  Text(
                    task.note ?? "",
                    style: subTitleStyle.copyWith(fontSize: isSmallScreen ? 12 : 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (task.remind != null && task.remind! > 0)
                    Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          Icon(Icons.notifications_active, color: Colors.grey[400], size: 14),
                          SizedBox(width: 4),
                          Text(
                            "Rappel: ${task.remind} min avant",
                            style: GoogleFonts.lato(
                              textStyle: TextStyle(
                                fontSize: isSmallScreen ? 10 : 11,
                                color: Colors.grey[500],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 10),
              height: 60,
              width: 0.5,
              color: Colors.grey[200]!.withOpacity(0.7),
            ),
            RotatedBox(
              quarterTurns: 3,
              child: Text(
                task.isCompleted == 1 ? "COMPLETED" : "TODO",
                style: GoogleFonts.lato(
                  textStyle: TextStyle(
                    fontSize: isSmallScreen ? 9 : 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getBGClr(int no) => [primaryClr, pinkClr, yellowClr][no.clamp(0, 2)];

  void _showBottomSheet(BuildContext context, task) {
    final size = MediaQuery.of(context).size;
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(top: 4),
        height: task.isCompleted == 1 ? size.height * 0.32 : size.height * 0.40,
        color: Get.isDarkMode ? Colors.grey[800] : Colors.white,
        child: Column(
          children: [
            Container(
              height: 6,
              width: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Get.isDarkMode ? Colors.grey[600] : Colors.grey[300],
              ),
            ),
            Spacer(),
            _bottomSheetButton("Edit Task", () async {
              Get.back();
              await Get.to(() => AddTaskpage(task: task));
              _taskController.getTasks();
              _scheduleAllTaskNotifications();
            }, Colors.blue[400]!, context),
            if (task.isCompleted != 1)
              _bottomSheetButton("Task Completed", () {
                _notifyHelper.cancelTaskNotifications(task);  // avec un "s"
                _taskController.markTaskCompleted(task.id!);
                Get.back();
              }, primaryClr, context),
            _bottomSheetButton("Delete Task", () {
              _notifyHelper.cancelTaskNotifications(task);  // avec un "s"
              _taskController.delete(task);
              Get.back();
            }, Colors.red[300]!, context),
            SizedBox(height: 20),
            _bottomSheetButton("Close", () => Get.back(), Colors.transparent, context, isClose: true),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _bottomSheetButton(String label, VoidCallback? onTap, Color clr, BuildContext context, {bool isClose = false}) {
    final size = MediaQuery.of(context).size;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 4),
        height: 55,
        width: size.width * 0.9,
        decoration: BoxDecoration(
          border: Border.all(
            width: 2,
            color: isClose ? (Get.isDarkMode ? Colors.grey[600]! : Colors.grey[300]!) : clr,
          ),
          borderRadius: BorderRadius.circular(20),
          color: isClose ? Colors.transparent : clr,
        ),
        child: Center(
          child: Text(
            label,
            style: isClose
                ? titleStyle.copyWith(fontSize: 14)
                : titleStyle.copyWith(color: Colors.white, fontSize: 14),
          ),
        ),
      ),
    );
  }

  AppBar _appBar() {
    return AppBar(
      elevation: 1,
      backgroundColor: context.theme.colorScheme.background,
      leading: GestureDetector(
        onTap: () {
          ThemeServices().switchTheme();
          _notifyHelper.displayNotification(
            title: "Thème changé",
            body: Get.isDarkMode ? "Thème clair activé" : "Thème sombre activé",
          );
        },
        child: Icon(
          Get.isDarkMode ? Icons.nightlight_round : Icons.wb_sunny_outlined,
          size: 22,
          color: Get.isDarkMode ? Colors.white : Colors.black,
        ),
      ),
      actions: [
        CircleAvatar(backgroundImage: AssetImage("images/profile.png")),
        SizedBox(width: 20),
      ],
    );
  }
}