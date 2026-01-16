import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalData {
  static const String roomsKey = 'rooms';
  static const String clientNameKey = 'client_name';
  static const String clientImageKey = 'client_image';

  static Future<List<Map<String, dynamic>>> getRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(roomsKey);
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  static Future<void> saveRooms(List<Map<String, dynamic>> rooms) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(roomsKey, jsonEncode(rooms));
  }

  static Future<void> addRoom(String roomName) async {
    final rooms = await getRooms();
    rooms.add({"name": roomName, "devices": []});
    await saveRooms(rooms);
  }

  static Future<String?> getClientName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(clientNameKey);
  }

  static Future<void> saveClientName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(clientNameKey, name);
  }

  static Future<String?> getClientImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(clientImageKey);
  }

  static Future<void> setClientImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(clientImageKey, path);
  }

  static Future<void> saveClientImage(String path) async {
    await setClientImage(path);
  }

  static Future<void> addDevice({
    required int roomIndex,
    required String deviceName,
    required int pin,
  }) async {
    final rooms = await getRooms();
    if (roomIndex < rooms.length) {
      rooms[roomIndex]['devices'].add({'name': deviceName, 'pin': pin});
      await saveRooms(rooms);
    }
  }

  static Future<void> updateDevice({
    required int roomIndex,
    required int deviceIndex,
    required String deviceName,
    required int pin,
  }) async {
    final rooms = await getRooms();
    if (roomIndex < rooms.length) {
      final devices = rooms[roomIndex]['devices'] as List;
      if (deviceIndex < devices.length) {
        devices[deviceIndex] = {'name': deviceName, 'pin': pin};
        await saveRooms(rooms);
      }
    }
  }

  static Future<void> deleteDevice(int roomIndex, int deviceIndex) async {
    final rooms = await getRooms();
    if (roomIndex < rooms.length) {
      final devices = rooms[roomIndex]['devices'] as List;
      if (deviceIndex < devices.length) {
        devices.removeAt(deviceIndex);
        await saveRooms(rooms);
      }
    }
  }

  static Future<void> deleteRoom(int roomIndex) async {
    final rooms = await getRooms();
    if (roomIndex < rooms.length) {
      rooms.removeAt(roomIndex);
      await saveRooms(rooms);
    }
  }
}
