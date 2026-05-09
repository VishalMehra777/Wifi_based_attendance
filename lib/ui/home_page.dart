
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../database/attendance_database.dart';
import '../services/wifi_scan_service.dart';
import '../services/permission_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../utils/time_rules.dart';
import 'report_status_screen.dart';
import 'set_timings_screen.dart';
import '../utils/banner_data.dart';
import 'dart:async';
import 'dart:math' as math;
import '../database/config_storage.dart';
import '../models/github_config.dart';

enum AttendanceState { loggedOut, loggedIn, completed }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  bool? inOffice;
  AttendanceState attendanceState = AttendanceState.loggedOut;
  String userName = "User";
  String loginTime = "";
  String logoutTime = "";
  GitHubConfig? _ghConfig;
  
  // Banner state
  bool _showBanner = false;
  String _bannerText = "";
  bool _isLogoutReminder = false;
  Timer? _bannerTimer;

  final db = AttendanceDatabase();
  final wifiService = WifiScanService();

  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _checkDailyStatus();
    checkOffice();
    _loadGHConfig();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 8, end: 22).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Setup periodic banner check
    _bannerTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (attendanceState == AttendanceState.loggedIn) {
        _updateBanner();
      }
    });
  }

  Future<void> _checkDailyStatus() async {
    final prefs = await SharedPreferences.getInstance();

    // Backend Safety Check: Ensure timings exist
    if (prefs.getString('login_time') == null || prefs.getString('logout_time') == null) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const SetTimingsScreen()),
        );
      }
      return;
    }

    setState(() {
      userName = prefs.getString('user_name') ?? "User";
      loginTime = prefs.getString('login_time') ?? "9:00";
      logoutTime = prefs.getString('logout_time') ?? "18:00";
    });

    final lastDate = prefs.getString('attendance_date') ?? "";
    final today = DateTime.now().toIso8601String().split('T').first;

    if (lastDate != today) {
      // New Day: Reset
      await prefs.setString('attendance_date', today);
      await prefs.setBool('today_logged_in', false);
      await prefs.setBool('today_completed', false);
      setState(() => attendanceState = AttendanceState.loggedOut);
    } else {
      // Same Day: Load State
      final isCompleted = prefs.getBool('today_completed') ?? false;
      final isLoggedIn = prefs.getBool('today_logged_in') ?? false;

      setState(() {
        if (isCompleted) {
          attendanceState = AttendanceState.completed;
        } else if (isLoggedIn) {
          attendanceState = AttendanceState.loggedIn;
        } else {
          attendanceState = AttendanceState.loggedOut;
        }
      });
      _updateBanner();
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    _bannerTimer?.cancel();
    super.dispose();
  }

  // ---------------- LOGIC ----------------

  Future<void> checkOffice() async {
    final granted = await PermissionService.requestLocation();
    if (!granted) {
      setState(() => inOffice = false);
      return;
    }

    final result = await wifiService.isInOffice();
    setState(() => inOffice = result);
  }

  Future<void> _loadGHConfig() async {
    final cfg = await ConfigStorage().load();
    if (mounted) {
      setState(() {
        _ghConfig = cfg;
      });
    }
  }

  void _updateBanner() {
    if (attendanceState != AttendanceState.loggedIn) {
      if (_showBanner) setState(() => _showBanner = false);
      return;
    }

    final isLogoutContext = isWithinLogoutThreshold(logoutTime);

    if (isLogoutContext) {
      if (!_isLogoutReminder) {
        // Transition to logout reminder
        // For logout, we can still use random or based on hour
        setState(() {
          _bannerText = BannerData.getRandomLogoutReminder();
          _isLogoutReminder = true;
          _showBanner = true; 
        });
      }
    } else {
      if (_bannerText.isEmpty || _isLogoutReminder) {
        // Show stable thought of the day
        final today = DateTime.now();
        final seed = today.year * 1000 + today.month * 100 + today.day;
        final random = math.Random(seed);
        final thoughts = BannerData.loginThoughts;
        
        setState(() {
          _bannerText = thoughts[random.nextInt(thoughts.length)];
          _isLogoutReminder = false;
          _showBanner = true;
        });
      }
    }
  }

  Future<void> handleAttendance() async {
    if (attendanceState == AttendanceState.completed) {
      showMsg("Attendance already completed for today.");
      return;
    }

    SystemSound.play(SystemSoundType.click);
    final prefs = await SharedPreferences.getInstance();

    // Fetch custom timings
    final loginStr = prefs.getString('login_time') ?? "9:0";
    final logoutStr = prefs.getString('logout_time') ?? "18:0";
    final customLogin = parseTimeOfDay(loginStr);
    final customLogout = parseTimeOfDay(logoutStr);

    if (attendanceState == AttendanceState.loggedOut) {
      // Action: Login
      if (isLateLogin(customTime: customLogin)) {
        await db.addIssue(getLateDuration(customTime: customLogin));
      } else {
        await db.addIssue("Login"); // Record on-time login
      }

      await prefs.setBool('today_logged_in', true);
      setState(() => attendanceState = AttendanceState.loggedIn);
      _updateBanner();

      showMsg("Login recorded successfully");
      _showActivityPrompt(true); // "Today's Plan"
    } else if (attendanceState == AttendanceState.loggedIn) {
      // Action: Logout
      if (isEarlyLogout(customTime: customLogout)) {
        await db.addIssue("Early");
      } else {
        await db.addIssue("Logout"); // Record on-time logout
      }

      await prefs.setBool('today_completed', true);
      setState(() => attendanceState = AttendanceState.completed);
      _updateBanner();

      showMsg("Logout recorded successfully");
      _showActivityPrompt(false); // "Today's Achievement"
    }
  }

  Future<void> _showActivityPrompt(bool isPlan) async {
    final controller = TextEditingController();
    final title = isPlan ? "Today's Plan" : "Today's Achievement";
    final hint = isPlan ? "What is your plan for today?" : "What did you achieve today?";
    final label = isPlan ? "DAILY_PLAN" : "DAILY_ACHIEVEMENT";

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false, // Prevents back button dismissal
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(24),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isPlan
                        ? const Color.fromARGB(255, 2, 17, 124)
                        : Colors.green,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isPlan ? Icons.today_rounded : Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hint,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: controller,
                        maxLines: 4,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: hint,
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: isPlan
                                  ? const Color.fromARGB(255, 2, 17, 124)
                                  : Colors.green,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.all(16),
                        ),
                      ),
                    ],
                  ),
                ),

                // Footer
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            // Skip without saving - user can add later if needed
                            if (mounted) Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: const Text(
                            "Skip",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (controller.text.trim().isNotEmpty) {
                              await db.addDailyActivity(label, controller.text.trim());
                              if (mounted) Navigator.pop(context);
                            } else {
                              showMsg("Please enter your ${isPlan ? 'plan' : 'achievement'} before saving.");
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isPlan
                                ? const Color.fromARGB(255, 2, 17, 124)
                                : Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Save",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showActivityHistory() async {
    final activities = await db.getDailyActivities();
    if (!mounted) return;
   await showDialog(
  context: context,
  builder: (context) => Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.all(20),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 2, 17, 124),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.history,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    "Daily Activity History",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Content
          Flexible(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 500),
              padding: const EdgeInsets.all(20),
              child: activities.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.history_outlined,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "No activities recorded yet",
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: activities.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final activity = activities[index];
                        final isPlan = activity.label == "DAILY_PLAN";

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isPlan
                                ? Colors.blue.shade50
                                : Colors.green.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isPlan
                                  ? Colors.blue.shade200
                                  : Colors.green.shade200,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ICON
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isPlan
                                      ? Colors.blue
                                      : Colors.green,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isPlan
                                      ? Icons.today_rounded
                                      : Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),

                              // TEXT
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: (isPlan
                                                ? Colors.blue
                                                : Colors.green)
                                            .withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        isPlan ? "PLAN" : "ACHIEVEMENT",
                                        style: TextStyle(
                                          color: isPlan
                                              ? Colors.blue.shade900
                                              : Colors.green.shade900,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      activity.comment ?? "",
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.access_time,
                                          size: 14,
                                          color: Colors.grey.shade600,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          "${DateFormat('dd MMM yyyy').format(activity.timestamp)} • ${DateFormat('hh:mm a').format(activity.timestamp)}",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 2, 17, 124),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Close",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);

  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> navigateToReport() async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ReportStatusScreen()),
    );
  }

  Widget _buildMotivationalBanner() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _isLogoutReminder ? Colors.orange.shade50 : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isLogoutReminder ? Colors.orange.shade200 : Colors.blue.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.stars_rounded,
            color: _isLogoutReminder ? Colors.orange : const Color.fromARGB(255, 2, 17, 124),
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isLogoutReminder ? "Reminder" : "Thought of the Day",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _isLogoutReminder ? Colors.orange.shade800 : const Color.fromARGB(255, 2, 17, 124),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _bannerText,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade800,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            color: Colors.grey.shade600,
            onPressed: () => setState(() => _showBanner = false),
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = attendanceState == AttendanceState.loggedIn;
    final isCompleted = attendanceState == AttendanceState.completed;

  // ---------------- app bar ----------------

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 80,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Circular Logo with better styling
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade200, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                backgroundImage: AssetImage('assets/images/logo.jpeg'),
              ),
            ),
            const SizedBox(width: 12),
            // Two-color Title with better styling
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
                children: [
                  TextSpan(
                    text: "Rightshift ",
                    style: TextStyle(color: Color.fromARGB(255, 2, 17, 124)),
                  ),
                  TextSpan(
                    text: "Solutions",
                    style: TextStyle(color: Colors.orange),
                  ),
                ],
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          // Activity History Button with better styling
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade100,
            ),
            child: IconButton(
              icon: const Icon(Icons.history, size: 24),
              color: Colors.black87,
              onPressed: _showActivityHistory,
              tooltip: 'Activity History',
            ),
          ),
          // GitHub Status Indicator
          Container(
            margin: const EdgeInsets.only(right: 12),
            child: Icon(
              Icons.cloud_done_rounded,
              size: 20,
              color: _ghConfig != null ? Colors.green : Colors.grey.shade400,
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_showBanner) _buildMotivationalBanner(),
              const SizedBox(height: 32),

              // Welcome Card
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome text section
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Welcome back,",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade600,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            userName,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.schedule, size: 20, color: Colors.grey.shade700),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Shift Timings",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${formatTimeString(loginTime)} - ${formatTimeString(logoutTime)}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Office Status Card
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Center(
                    child: Column(
                      children: [
                        if (inOffice == null)
                          const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: CupertinoActivityIndicator(),
                          )
                        else ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: inOffice!
                                  ? Colors.green.shade50
                                  : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: inOffice!
                                    ? Colors.green.shade200
                                    : Colors.red.shade200,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  inOffice! ? Icons.check_circle : Icons.cancel,
                                  color: inOffice! ? Colors.green.shade700 : Colors.red.shade700,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  inOffice! ? "In Office Range" : "Outside Office Range",
                                  style: TextStyle(
                                    color: inOffice! ? Colors.green.shade700 : Colors.red.shade700,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),

                          if (inOffice!)
                            AnimatedBuilder(
                              animation: _glowAnimation,
                              builder: (context, child) {
                                return Material(
                                  color: Colors.transparent,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    splashColor: Colors.white.withOpacity(0.35),
                                    onTapDown: (_) {
                                      HapticFeedback.lightImpact();
                                    },
                                    onTap: isCompleted ? null : handleAttendance,
                                    child: Container(
                                      width: 220,
                                      height: 220,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          center: const Alignment(-0.4, -0.6),
                                          radius: 1.2,
                                          colors: isCompleted
                                              ? [
                                                  Colors.grey.shade400,
                                                  Colors.grey.shade600,
                                                ]
                                              : (isLoggedIn
                                                    ? [
                                                        Colors.red.shade300,
                                                        Colors.red.shade700,
                                                      ]
                                                    : [
                                                        const Color.fromARGB(255, 2, 17, 124).withOpacity(0.8),
                                                        const Color.fromARGB(255, 2, 17, 124),
                                                      ]),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: isCompleted
                                                ? Colors.grey.withOpacity(0.4)
                                                : (isLoggedIn
                                                          ? Colors.red
                                                          : const Color.fromARGB(255, 2, 17, 124))
                                                      .withOpacity(0.45),
                                            blurRadius: _glowAnimation.value,
                                            spreadRadius: _glowAnimation.value / 2,
                                          ),
                                        ],
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            width: 180,
                                            height: 180,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: RadialGradient(
                                                colors: [
                                                  Colors.white.withOpacity(0.35),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                          Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                isCompleted
                                                    ? Icons.check_circle_outline
                                                    : (isLoggedIn ? Icons.logout : Icons.login),
                                                color: Colors.white,
                                                size: 48,
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                isCompleted
                                                    ? "COMPLETED"
                                                    : (isLoggedIn ? "LOGOUT" : "LOGIN"),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 3,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        onTap: navigateToReport,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.download_rounded,
                                  color: Colors.blue,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                "view\nReport",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        onTap: checkOffice,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.refresh_rounded,
                                  color: Colors.green,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                "Refresh\nLocation",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
