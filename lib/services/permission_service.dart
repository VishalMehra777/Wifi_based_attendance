import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<bool> requestLocation() async {
    final status = await Permission.location.status;

    if (status.isGranted) return true;

    final result = await Permission.location.request();
    return result.isGranted;
  }
}