import 'package:attendance_wifi/services/github_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/attendance_database.dart';
import '../database/config_storage.dart';
import '../models/github_config.dart';
import '../utils/constants.dart';
import 'config_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final db = AttendanceDatabase();
  List<AttendanceIssue> _issues = [];
  bool _isLoading = true;
  GitHubConfig? _ghConfig;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await db.getCurrentMonthIssues();
    final cfg = await ConfigStorage().load();
    setState(() {
      _issues = data;
      _ghConfig = cfg;
      _isLoading = false;
    });
  }

  Future<void> _editComment(AttendanceIssue issue) async {
    final controller = TextEditingController(text: issue.comment);
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Edit Record", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Type: ${issue.label}", style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: "Admin Comment",
                hintText: "Enter reason or note...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              maxLines: 4,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              await db.updateIssueComment(issue.id, controller.text);
              Navigator.pop(context);
              _loadData();
            },
            child: const Text("Update", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _changeAdminKey() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Change Admin Key", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Enter a new security key for all administrative actions."),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: "New Admin Key",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              await AppConstants.updateAdminKey(controller.text.trim());
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Admin Key updated successfully!")),
                );
              }
            },
            child: const Text("Update Key"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("Admin Panel"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.vpn_key_outlined),
            onPressed: _changeAdminKey,
            tooltip: "Change Admin Key",
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    "Loading records...",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          : _issues.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(48.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              "No Records Found",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "There are no attendance records to display.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    _buildGHConfigCard(),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(20),
                          itemCount: _issues.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final item = _issues[index];
                            final statusColor = item.label.toLowerCase().contains('late')
                                ? Colors.red
                                : item.label.toLowerCase().contains('early')
                                    ? Colors.orange
                                    : Colors.blue;
                            final hasComment = item.comment != null && item.comment!.isNotEmpty;

                            return Card(
                              elevation: 0,
                              color: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: hasComment ? Colors.green.shade200 : Colors.grey.shade200,
                                  width: hasComment ? 2 : 1,
                                ),
                              ),
                              child: InkWell(
                                onTap: () => _editComment(item),
                                borderRadius: BorderRadius.circular(20),
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  statusColor.withOpacity(0.2),
                                                  statusColor.withOpacity(0.1),
                                                ],
                                              ),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Column(
                                              children: [
                                                Text(
                                                  DateFormat('dd').format(item.timestamp),
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 18,
                                                    color: statusColor,
                                                  ),
                                                ),
                                                Text(
                                                  DateFormat('MMM').format(item.timestamp).toUpperCase(),
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: statusColor.withOpacity(0.8),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 6,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: statusColor.withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(20),
                                                    border: Border.all(
                                                      color: statusColor.withOpacity(0.3),
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    item.label,
                                                    style: TextStyle(
                                                      color: statusColor,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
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
                                                      DateFormat('hh:mm a').format(item.timestamp),
                                                      style: TextStyle(
                                                        color: Colors.grey.shade700,
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade100,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              hasComment ? Icons.check_circle : Icons.edit_outlined,
                                              color: hasComment ? Colors.green : Colors.grey.shade700,
                                              size: 20,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (hasComment) ...[
                                        const SizedBox(height: 16),
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: Colors.green.shade50,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Colors.green.shade200,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                Icons.comment_outlined,
                                                size: 20,
                                                color: Colors.green.shade700,
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Admin Comment",
                                                      style: TextStyle(
                                                        color: Colors.green.shade700,
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      item.comment!,
                                                      style: TextStyle(
                                                        color: Colors.green.shade900,
                                                        fontSize: 14,
                                                        height: 1.4,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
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

  Widget _buildGHConfigCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.cloud_sync_rounded, color: Colors.blue),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  "GitHub Sync Status",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              if (_ghConfig == null)
                const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          if (_ghConfig != null) ...[
            _buildDetailRow("Repository", _ghConfig!.repo),
            const SizedBox(height: 8),
            _buildDetailRow("Branch", _ghConfig!.branch),
          ] else
            const Text(
              "No GitHub account connected. Attendance data is only stored locally.",
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _ghConfig == null || _isLoading ? null : _uploadMonthlyData,
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: const Text("Upload Data"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _ghConfig == null || _isLoading ? null : _fetchMonthlyData,
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text("Fetch Monthly"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _modifyGHConfig,
              icon: const Icon(Icons.settings_outlined, size: 18),
              label: Text(_ghConfig == null ? "Connect GitHub" : "Modify Connection"),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadMonthlyData() async {
    if (_ghConfig == null) return;
    setState(() => _isLoading = true);
    try {
      final localData = await db.getAllData();
      if (localData.isEmpty) {
        _showMsg("No data found to upload.");
        setState(() => _isLoading = false);
        return;
      }

      final gh = GitHubService(_ghConfig!);
      const filename = "attendance.json";

      final resDown = await gh.downloadJSON(filename);
      List<AttendanceIssue> combinedData = [];

      if (resDown.ok) {
        final List<dynamic> remoteList = resDown.data;
        combinedData = remoteList.map((e) => db.issueFromJson(e as Map<String, dynamic>)).toList();

        for (final localRecord in localData) {
          bool exists = combinedData.any((remote) =>
              remote.timestamp.year == localRecord.timestamp.year &&
              remote.timestamp.month == localRecord.timestamp.month &&
              remote.timestamp.day == localRecord.timestamp.day &&
              remote.label == localRecord.label);
          if (!exists) {
            combinedData.add(localRecord);
          }
        }
      } else {
        combinedData = localData;
      }

      final jsonList = combinedData.map((e) => db.issueToJson(e)).toList();
      final resUp = await gh.uploadJSON(filename, jsonList, "🚀 Sync attendance (Full)");

      if (resUp.ok) {
        _showMsg("Attendance synced to GitHub successfully!");
      } else {
        _showMsg("Upload failed: ${resUp.error}");
      }
    } catch (e) {
      _showMsg("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchMonthlyData() async {
    if (_ghConfig == null) return;

    final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Sync from GitHub"),
            content: const Text(
                "This will download all records from attendance.json and merge them into your local database. Continue?"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Sync Now")),
            ],
          ),
        ) ??
        false;

    if (!confirm) return;

    setState(() => _isLoading = true);
    try {
      final gh = GitHubService(_ghConfig!);
      final res = await gh.downloadJSON("attendance.json");

      if (res.ok) {
        final List<dynamic> list = res.data;
        final records = list.map((e) => db.issueFromJson(e as Map<String, dynamic>)).toList();

        await db.upsertIssues(records);
        _showMsg("Synced ${records.length} records from GitHub!");
        _loadData();
      } else {
        _showMsg("Fetch failed: ${res.error}");
      }
    } catch (e) {
      _showMsg("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showMsg(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        Text("$label: ", style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _modifyGHConfig() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConfigScreen(
          existing: _ghConfig,
          onSaved: (context, cfg) {
            Navigator.pop(context);
            _loadData();
          },
        ),
      ),
    );
  }
}