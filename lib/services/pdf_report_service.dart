// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
// import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../database/attendance_database.dart';

// class PdfReportService {
//   Future<void> generateAndDownload(List<AttendanceIssue> allData) async {
//     final pdf = pw.Document();
//     final font = await PdfGoogleFonts.interRegular();
//     final fontBold = await PdfGoogleFonts.interBold();

//     // Separate issues and daily tasks
//     final issues = allData.where((item) =>
//       item.label != "DAILY_PLAN" && item.label != "DAILY_ACHIEVEMENT"
//     ).toList();

//     final dailyTasks = allData.where((item) =>
//       item.label == "DAILY_PLAN" || item.label == "DAILY_ACHIEVEMENT"
//     ).toList()..sort((a, b) => b.timestamp.compareTo(a.timestamp));

//     // Fetch User Details
//     final prefs = await SharedPreferences.getInstance();
//     final userName = prefs.getString('user_name') ?? "Unknown";
//     final userMobile = prefs.getString('user_mobile') ?? "N/A";

//     pdf.addPage(
//       pw.Page(
//         pageFormat: PdfPageFormat.a4,
//         margin: const pw.EdgeInsets.all(32),
//         build: (pw.Context context) {
//           return pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               // HEADER
//               pw.Header(
//                 level: 0,
//                 child: pw.Row(
//                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                   children: [
//                     pw.Text("Attendance & Task Report",
//                         style: pw.TextStyle(
//                           font: fontBold,
//                           fontSize: 24,
//                           color: PdfColors.blue900,
//                         )),
//                     pw.Text(
//                       DateFormat('MMMM yyyy').format(DateTime.now()),
//                       style: pw.TextStyle(font: font, fontSize: 16, color: PdfColors.grey700),
//                     ),
//                   ],
//                 ),
//               ),
//               pw.SizedBox(height: 20),

//               // USER INFO TABLE
//               pw.Container(
//                 decoration: pw.BoxDecoration(
//                   border: pw.Border.all(color: PdfColors.grey400),
//                   borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
//                 ),
//                 padding: const pw.EdgeInsets.all(12),
//                 child: pw.Column(
//                   crossAxisAlignment: pw.CrossAxisAlignment.start,
//                   children: [
//                     _buildInfoRow("Employee Name:", userName, font, fontBold),
//                     pw.SizedBox(height: 5),
//                     _buildInfoRow("Employee Mobile:", userMobile, font, fontBold),
//                   ],
//                 ),
//               ),
//               pw.SizedBox(height: 30),

//               // ATTENDANCE ISSUES TABLE
//               if (issues.isNotEmpty) ...[
//                 pw.Text("Monthly Attendance Issues",
//                     style: pw.TextStyle(font: fontBold, fontSize: 18)),
//                 pw.SizedBox(height: 10),

//                 pw.TableHelper.fromTextArray(
//                   context: context,
//                   border: pw.TableBorder.all(color: PdfColors.grey300),
//                   headerDecoration: const pw.BoxDecoration(color: PdfColors.blue50),
//                   headerStyle: pw.TextStyle(font: fontBold, color: PdfColors.blue900),
//                   cellStyle: pw.TextStyle(font: font, fontSize: 10),
//                   cellAlignments: {
//                     0: pw.Alignment.centerLeft,
//                     1: pw.Alignment.center,
//                     2: pw.Alignment.center,
//                     3: pw.Alignment.center,
//                     4: pw.Alignment.centerLeft,
//                   },
//                   data: <List<String>>[
//                     <String>['Date', 'Time', 'Type', 'Status', 'Admin Remarks'],
//                     ...issues.map(
//                       (item) {
//                         final isResolved = item.comment != null && item.comment!.isNotEmpty;
//                         return [
//                           DateFormat('dd MMM yyyy').format(item.timestamp),
//                           DateFormat('hh:mm a').format(item.timestamp),
//                           item.label,
//                           isResolved ? "Resolved" : "Unresolved",
//                           item.comment ?? "-",
//                         ];
//                       },
//                     ),
//                   ],
//                 ),
//                 pw.SizedBox(height: 30),
//               ],

//               // DAILY TASKS SECTION
//               if (dailyTasks.isNotEmpty) ...[
//                 pw.Text("Daily Tasks & Achievements",
//                     style: pw.TextStyle(font: fontBold, fontSize: 18)),
//                 pw.SizedBox(height: 10),

//                 pw.TableHelper.fromTextArray(
//                   context: context,
//                   border: pw.TableBorder.all(color: PdfColors.grey300),
//                   headerDecoration: const pw.BoxDecoration(color: PdfColors.green50),
//                   headerStyle: pw.TextStyle(font: fontBold, color: PdfColors.green900),
//                   cellStyle: pw.TextStyle(font: font, fontSize: 10),
//                   cellAlignments: {
//                     0: pw.Alignment.centerLeft,
//                     1: pw.Alignment.center,
//                     2: pw.Alignment.center,
//                     3: pw.Alignment.centerLeft,
//                   },
//                   data: <List<String>>[
//                     <String>['Date', 'Time', 'Type', 'Task Description'],
//                     ...dailyTasks.map(
//                       (item) {
//                         final isPlan = item.label == "DAILY_PLAN";
//                         return [
//                           DateFormat('dd MMM yyyy').format(item.timestamp),
//                           DateFormat('hh:mm a').format(item.timestamp),
//                           isPlan ? "Daily Plan" : "Achievement",
//                           item.comment ?? "-",
//                         ];
//                       },
//                     ),
//                   ],
//                 ),
//                 pw.SizedBox(height: 20),
//               ],

//               // FOOTER
//               pw.Spacer(),
//               pw.Divider(),
//               pw.Row(
//                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                 children: [
//                   pw.Text("Rightshift Solutions", style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey)),
//                   pw.Text(
//                       "Generated: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}",
//                       style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey)),
//                 ],
//               ),
//             ],
//           );
//         },
//       ),
//     );

//     await Printing.sharePdf(
//         bytes: await pdf.save(), filename: 'Attendance_Report_${DateFormat('MMM_yyyy').format(DateTime.now())}.pdf');
//   }

//   pw.Widget _buildInfoRow(String label, String value, pw.Font font, pw.Font fontBold) {
//     return pw.Row(
//       children: [
//         pw.SizedBox(width: 120, child: pw.Text(label, style: pw.TextStyle(font: fontBold))),
//         pw.Text(value, style: pw.TextStyle(font: font)),
//       ],
//     );
//   }
// }
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/attendance_database.dart';
import '../utils/time_rules.dart';

class PdfReportService {
  Future<void> generateAndDownload(List<AttendanceIssue> allData) async {
    final pdf = pw.Document();

    final font = await PdfGoogleFonts.interRegular();
    final fontBold = await PdfGoogleFonts.interBold();

    // ---------------- USER INFO & SETTINGS ----------------
    final prefs = await SharedPreferences.getInstance();
    final userName = prefs.getString('user_name') ?? "Unknown";
    final userMobile = prefs.getString('user_mobile') ?? "N/A";

    final loginStr = prefs.getString('login_time') ?? "9:00";
    final logoutStr = prefs.getString('logout_time') ?? "18:00";
    final customLoginParts = loginStr.split(':');
    final customLogoutParts = logoutStr.split(':');
    
    final logoutHour = int.parse(customLogoutParts[0]);
    final logoutMin = int.parse(customLogoutParts[1]);

    // ---------------- MERGED DATA ----------------
    final Map<String, Map<String, String>> attendanceMap = {};
    final Map<String, Map<String, String>> dailyTaskMap = {};

    // Sort by timestamp to process in order
    allData.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    for (final item in allData) {
      final dateKey = DateFormat('dd MMM yyyy').format(item.timestamp);

      // -------- DAILY TASKS --------
      if (item.label == "DAILY_PLAN" ||
          item.label == "DAILY_ACHIEVEMENT") {
        dailyTaskMap.putIfAbsent(dateKey, () => {
              "plan": "",
              "achievement": "",
            });

        if (item.label == "DAILY_PLAN") {
          if (dailyTaskMap[dateKey]!["plan"]!.isEmpty) {
            dailyTaskMap[dateKey]!["plan"] = item.comment ?? "-";
          } else {
            dailyTaskMap[dateKey]!["plan"] = "${dailyTaskMap[dateKey]!["plan"]}\n${item.comment ?? "-"}";
          }
        } else {
          if (dailyTaskMap[dateKey]!["achievement"]!.isEmpty) {
            dailyTaskMap[dateKey]!["achievement"] = item.comment ?? "-";
          } else {
            dailyTaskMap[dateKey]!["achievement"] = "${dailyTaskMap[dateKey]!["achievement"]}\n${item.comment ?? "-"}";
          }
        }
        continue;
      }

      // -------- ATTENDANCE ISSUES --------
      attendanceMap.putIfAbsent(dateKey, () => {
            "login": "",
            "logout": "",
            "status": "Unresolved",
            "remarks": "",
          });

      if (item.label.startsWith("Late")) {
        if (attendanceMap[dateKey]!["login"]!.isEmpty) {
          attendanceMap[dateKey]!["login"] = item.label;
        } else {
          attendanceMap[dateKey]!["login"] = "${attendanceMap[dateKey]!["login"]}, ${item.label}";
        }
      } else if (item.label == "Login") {
        if (attendanceMap[dateKey]!["login"]!.isEmpty) {
          attendanceMap[dateKey]!["login"] = "On Time";
        }
      } else if (item.label == "Early") {
        // Calculate early duration
        final officeEnd = DateTime(
          item.timestamp.year, 
          item.timestamp.month, 
          item.timestamp.day, 
          logoutHour, 
          logoutMin
        );
        
        String earlyStr = "Early Logout";
        if (item.timestamp.isBefore(officeEnd)) {
          final diff = officeEnd.difference(item.timestamp);
          final hours = diff.inHours;
          final mins = diff.inMinutes.remainder(60);
          if (hours > 0) {
            earlyStr = "Early by $hours:${mins.toString().padLeft(2, '0')} min";
          } else {
            earlyStr = "Early by $mins min";
          }
        }
        
        if (attendanceMap[dateKey]!["logout"]!.isEmpty) {
          attendanceMap[dateKey]!["logout"] = earlyStr;
        } else {
          attendanceMap[dateKey]!["logout"] = "${attendanceMap[dateKey]!["logout"]}, $earlyStr";
        }
      } else if (item.label == "Logout") {
        if (attendanceMap[dateKey]!["logout"]!.isEmpty) {
          attendanceMap[dateKey]!["logout"] = "On Time";
        }
      } else if (item.label == "Absent") {
        attendanceMap[dateKey]!["login"] = "ABSENT";
        attendanceMap[dateKey]!["logout"] = "ABSENT";
        attendanceMap[dateKey]!["remarks"] = item.comment ?? "No record found";
      } else {
        // Fallback for any other labels
        if (attendanceMap[dateKey]!["remarks"]!.isEmpty) {
          attendanceMap[dateKey]!["remarks"] = item.label;
        } else {
          if (!attendanceMap[dateKey]!["remarks"]!.contains(item.label)) {
            attendanceMap[dateKey]!["remarks"] = "${attendanceMap[dateKey]!["remarks"]} | ${item.label}";
          }
        }
      }

      // Merge Admin Remarks (comments)
      if (item.comment != null && item.comment!.isNotEmpty && item.label != "Absent") {
        if (attendanceMap[dateKey]!["remarks"]!.isEmpty) {
          attendanceMap[dateKey]!["remarks"] = item.comment!;
        } else {
          // Avoid duplicating same remark
          if (!attendanceMap[dateKey]!["remarks"]!.contains(item.comment!)) {
            attendanceMap[dateKey]!["remarks"] = "${attendanceMap[dateKey]!["remarks"]} | ${item.comment}";
          }
        }
      }
    }

    // Determine status and clean up
    attendanceMap.forEach((date, data) {
      if (data["login"] == "ABSENT") return; // Keep absent days as they are

      final dateIssues = allData.where((i) => 
        DateFormat('dd MMM yyyy').format(i.timestamp) == date &&
        i.label != "DAILY_PLAN" && i.label != "DAILY_ACHIEVEMENT"
      ).toList();
      
      bool allResolved = dateIssues.isNotEmpty && dateIssues.every((i) => i.comment != null && i.comment!.isNotEmpty);
      data["status"] = allResolved ? "Resolved" : "Unresolved";
      
      if (data["remarks"]!.isEmpty) data["remarks"] = "-";
      if (data["login"]!.isEmpty) data["login"] = "Not Recorded";
      if (data["logout"]!.isEmpty) data["logout"] = "Not Recorded";
    });

    // Handle empty map scenarios if needed (though the service is called with data)
    dailyTaskMap.forEach((date, data) {
      if (data["plan"]!.isEmpty) data["plan"] = "-";
      if (data["achievement"]!.isEmpty) data["achievement"] = "-";
    });

    // ---------------- PDF PAGE ----------------
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // ---------- HEADER ----------
              pw.Text(
                "Attendance & Task Report",
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 22,
                  color: PdfColors.blue900,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text("Employee Name: $userName",
                  style: pw.TextStyle(font: font)),
              pw.Text("Mobile Number: $userMobile",
                  style: pw.TextStyle(font: font)),
              pw.Text("Shift Timings: ${formatTimeString(loginStr)} - ${formatTimeString(logoutStr)}",
                  style: pw.TextStyle(font: font)),
              pw.SizedBox(height: 20),

              // ---------- ATTENDANCE TABLE ----------
              pw.Text(
                "Monthly Attendance",
                style: pw.TextStyle(font: fontBold, fontSize: 16),
              ),
              pw.SizedBox(height: 8),

              pw.TableHelper.fromTextArray(
                context: context,
                headers: const [
                  "Date",
                  "Login",
                  "Logout",
                  "Status",
                  "Admin Remark"
                ],
                data: attendanceMap.entries.map((e) {
                  final v = e.value;
                  return [
                    e.key,
                    v["login"]!,
                    v["logout"]!,
                    v["status"]!,
                    v["remarks"]!,
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(font: fontBold, color: PdfColors.white),
                cellStyle: pw.TextStyle(font: font, fontSize: 10),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
                border: pw.TableBorder.all(color: PdfColors.grey400),
                columnWidths: {
                  0: const pw.FixedColumnWidth(80),
                  1: const pw.FixedColumnWidth(90),
                  2: const pw.FixedColumnWidth(90),
                  3: const pw.FixedColumnWidth(70),
                  4: const pw.FlexColumnWidth(),
                },
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerLeft,
                  2: pw.Alignment.centerLeft,
                  3: pw.Alignment.center,
                  4: pw.Alignment.centerLeft,
                },
              ),

              pw.SizedBox(height: 25),

              // ---------- DAILY TASK TABLE ----------
              pw.Text(
                "Daily Task Report",
                style: pw.TextStyle(font: fontBold, fontSize: 16),
              ),
              pw.SizedBox(height: 8),

              pw.TableHelper.fromTextArray(
                context: context,
                headers: const ["Date", "Plan Description", "Achievement Description"],
                data: dailyTaskMap.entries.map((e) {
                  return [
                    e.key,
                    e.value["plan"]!,
                    e.value["achievement"]!,
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(font: fontBold, color: PdfColors.white),
                cellStyle: pw.TextStyle(font: font, fontSize: 10),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.green900),
                border: pw.TableBorder.all(color: PdfColors.grey400),
                columnWidths: {
                  0: const pw.FixedColumnWidth(80),
                  1: const pw.FlexColumnWidth(),
                  2: const pw.FlexColumnWidth(),
                },
              ),

              pw.Spacer(),

              // ---------- FOOTER ----------
              pw.Divider(),
              pw.Text(
                "Generated on ${DateFormat('dd MMM yyyy • hh:mm a').format(DateTime.now())}",
                style: pw.TextStyle(font: font, fontSize: 9),
              ),
            ],
          );
        },
      ),
    );

    // ---------------- DOWNLOAD ----------------
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename:
          "Attendance_Report_${DateFormat('MMM_yyyy').format(DateTime.now())}.pdf",
    );
  }
}
