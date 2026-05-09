// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'home_page.dart';

// class SetTimingsScreen extends StatefulWidget {
//   const SetTimingsScreen({super.key});

//   @override
//   State<SetTimingsScreen> createState() => _SetTimingsScreenState();
// }

// class _SetTimingsScreenState extends State<SetTimingsScreen> {
//   TimeOfDay? _loginTime;
//   TimeOfDay? _logoutTime;
//   final _adminKeyController = TextEditingController();
//   bool _isLoading = false;

//   @override
//   void dispose() {
//     _adminKeyController.dispose();
//     super.dispose();
//   }

//   Future<void> _pickTime(bool isLogin) async {
//     final picked = await showTimePicker(
//       context: context,
//       initialTime: isLogin
//           ? (_loginTime ?? const TimeOfDay(hour: 9, minute: 0))
//           : (_logoutTime ?? const TimeOfDay(hour: 18, minute: 0)),
//     );
//     if (picked != null) {
//       setState(() {
//         if (isLogin) {
//           _loginTime = picked;
//         } else {
//           _logoutTime = picked;
//         }
//       });
//     }
//   }

//   Future<void> _activate() async {
//     if (_loginTime == null || _logoutTime == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please set both login and logout times")),
//       );
//       return;
//     }

//     if (_adminKeyController.text != "admin123") {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Invalid Admin Key")),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString('login_time', "${_loginTime!.hour}:${_loginTime!.minute}");
//       await prefs.setString('logout_time', "${_logoutTime!.hour}:${_logoutTime!.minute}");
//       await prefs.setBool('is_registered', true);

//       if (mounted) {
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(builder: (context) => const HomePage()),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: $e')),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Admin Assignment")),
//       body: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             const Icon(Icons.timer_outlined, size: 80, color: Colors.blue),
//             const SizedBox(height: 24),
//             const Text(
//               "Assign Shift Timings",
//               textAlign: TextAlign.center,
//               style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               "This step must be completed by an Admin to activate the account.",
//               textAlign: TextAlign.center,
//               style: TextStyle(color: Colors.grey),
//             ),
//             const SizedBox(height: 40),
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: () => _pickTime(true),
//                     icon: const Icon(Icons.login),
//                     label: Text(_loginTime == null
//                         ? "Set Login"
//                         : "Login: ${_loginTime!.format(context)}"),
//                     style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: () => _pickTime(false),
//                     icon: const Icon(Icons.logout),
//                     label: Text(_logoutTime == null
//                         ? "Set Logout"
//                         : "Logout: ${_logoutTime!.format(context)}"),
//                     style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 5),
//             TextField(
//               controller: _adminKeyController,
//               obscureText: true,
//               decoration: const InputDecoration(
//                 labelText: "Admin Activation Key",
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.vpn_key),
//               ),
//             ),
//             const SizedBox(height: 32),
//             ElevatedButton(
//               onPressed: _isLoading ? null : _activate,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.blue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(vertical: 16),
//               ),
//               child: _isLoading
//                   ? const CircularProgressIndicator(color: Colors.white)
//                   : const Text("ACTIVATE ACCOUNT", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:attendance_wifi/models/github_config.dart';
import 'package:attendance_wifi/ui/config_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_page.dart';
import '../utils/constants.dart';

class SetTimingsScreen extends StatefulWidget {
  const SetTimingsScreen({super.key});

  @override
  State<SetTimingsScreen> createState() => _SetTimingsScreenState();
}

class _SetTimingsScreenState extends State<SetTimingsScreen> {
  TimeOfDay? _loginTime;
  TimeOfDay? _logoutTime;
  final _adminKeyController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _adminKeyController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(bool isLogin) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isLogin
          ? (_loginTime ?? const TimeOfDay(hour: 9, minute: 0))
          : (_logoutTime ?? const TimeOfDay(hour: 18, minute: 0)),
    );
    if (picked != null) {
      setState(() {
        isLogin ? _loginTime = picked : _logoutTime = picked;
      });
    }
  }

  Future<void> _activate() async {
    if (_loginTime == null || _logoutTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please set both login and logout times")),
      );
      return;
    }

    final currentAdminKey = await AppConstants.getAdminKey();
    if (_adminKeyController.text != currentAdminKey) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid Admin Key")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'login_time',
        "${_loginTime!.hour}:${_loginTime!.minute}",
      );
      await prefs.setString(
        'logout_time',
        "${_logoutTime!.hour}:${_logoutTime!.minute}",
      );
      // await prefs.setBool('is_registered', true);

      // if (mounted) {
      //   Navigator.of(
      //     context,
      //   ).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage()));
      // }


      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ConfigScreen(
              onSaved: (context, cfg) async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('is_registered', true); // ✅ Only set here after config is complete

                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const HomePage()),
                    (route) => false,
                  );
                }
              },
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("Admin Assignment"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 30),

              // Header Card
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 2, 17, 124).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.schedule_rounded,
                          size: 56,
                          color: Color.fromARGB(255, 2, 17, 124),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        "Assign Shift Timings",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "This step must be completed by an Admin to activate your account",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Time Selection Card
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Shift Timings",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickTime(true),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: _loginTime != null
                                      ? const Color.fromARGB(255, 2, 17, 124).withOpacity(0.1)
                                      : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: _loginTime != null
                                        ? const Color.fromARGB(255, 2, 17, 124)
                                        : Colors.grey.shade300,
                                    width: 2,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.login_rounded,
                                      color: _loginTime != null
                                          ? const Color.fromARGB(255, 2, 17, 124)
                                          : Colors.grey.shade600,
                                      size: 32,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _loginTime == null
                                          ? "Login Time"
                                          : _loginTime!.format(context),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: _loginTime != null
                                            ? const Color.fromARGB(255, 2, 17, 124)
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickTime(false),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: _logoutTime != null
                                      ? Colors.orange.withOpacity(0.1)
                                      : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: _logoutTime != null
                                        ? Colors.orange
                                        : Colors.grey.shade300,
                                    width: 2,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.logout_rounded,
                                      color: _logoutTime != null
                                          ? Colors.orange
                                          : Colors.grey.shade600,
                                      size: 32,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _logoutTime == null
                                          ? "Logout Time"
                                          : _logoutTime!.format(context),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: _logoutTime != null
                                            ? Colors.orange
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Admin Key Card
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Admin Activation",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _adminKeyController,
                        obscureText: true,
                        style: const TextStyle(
                          fontSize: 16,
                          letterSpacing: 2,
                        ),
                        decoration: InputDecoration(
                          labelText: "Admin Activation Key",
                          labelStyle: TextStyle(color: Colors.grey.shade600),
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: Color.fromARGB(255, 2, 17, 124),
                          ),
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
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 2, 17, 124),
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Activate Button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _activate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 2, 17, 124),
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    shadowColor: const Color.fromARGB(255, 2, 17, 124).withOpacity(0.3),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.check_circle_outline, size: 22),
                            SizedBox(width: 12),
                            Text(
                              "ACTIVATE ACCOUNT",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
