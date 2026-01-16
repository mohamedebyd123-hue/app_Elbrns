import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'storge/data.dart';
import 'esp32_test_page.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final roomController = TextEditingController();
  final Map<int, TextEditingController> deviceControllers = {};
  final Map<int, int> selectedPins = {};
  final clientNameController = TextEditingController();

  File? clientImage;
  List<Map<String, dynamic>> rooms = [];
  
  // Available pins for ESP32
  final List<int> availablePins = [2, 4, 5, 12, 14, 15, 18, 19, 21, 22, 23, 26, 27, 32, 33];

  @override
  void dispose() {
    roomController.dispose();
    clientNameController.dispose();
    for (var controller in deviceControllers.values) {
      controller.dispose();
    }
    deviceControllers.clear();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      // Reload fresh data from storage
      rooms = await LocalData.getRooms();
      
      // Load client data
      final clientName = await LocalData.getClientName();
      if (clientName != null) clientNameController.text = clientName;
      final img = await LocalData.getClientImage();
      if (img != null && img.isNotEmpty) {
        clientImage = File(img);
      }
      
      // Update UI with fresh data
      setState(() {});
      
    } catch (e) {
      print('Error loading rooms data: $e');
      // Set empty rooms list to prevent crashes
      rooms = [];
      setState(() {});
    }
  }

  int getAutoPin() {
    int pin = 2; // Start from D2
    for (var r in rooms) {
      for (var d in r['devices']) {
        if (d['pin'] >= pin) pin = d['pin'] + 1;
      }
    }
    return pin;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GestureDetector(
            onTap: pickImage,
            child: CircleAvatar(
              radius: 50,
              backgroundImage: clientImage != null
                  ? FileImage(clientImage!)
                  : null,
              child: clientImage == null
                  ? const Icon(Icons.person, size: 40)
                  : null,
            ),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: clientNameController,
            decoration: const InputDecoration(
              labelText: 'Client Name',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (v) => LocalData.saveClientName(v),
          ),

          const SizedBox(height: 20),

          TextField(
            controller: roomController,
            decoration: const InputDecoration(
              labelText: 'Room Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 5),
          ElevatedButton(onPressed: addRoom, child: const Text('Add Room')),

          const SizedBox(height: 10),
          
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ESP32TestPage()),
              );
            },
            icon: const Icon(Icons.wifi_tethering),
            label: const Text('Test ESP32 Connection'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),

          const SizedBox(height: 20),

          ...rooms.asMap().entries.map((entry) {
            final roomIndex = entry.key;
            final room = entry.value;
            
            // Initialize controller for this room
            if (!deviceControllers.containsKey(roomIndex)) {
              deviceControllers[roomIndex] = TextEditingController();
            }
            final deviceController = deviceControllers[roomIndex]!;

            return Card(
              child: ExpansionTile(
                title: Text(room['name']?.toString() ?? 'Unknown Room'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: deviceController,
                          decoration: const InputDecoration(
                            labelText: 'Device Name',
                            hintText: 'مثال: أحمد',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<int>(
                          value: selectedPins[roomIndex] ?? 2,
                          decoration: const InputDecoration(
                            labelText: 'Select Pin',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.settings_input_component),
                          ),
                          items: availablePins.map((int pin) {
                            return DropdownMenuItem<int>(
                              value: pin,
                              child: Text('D$pin${pin == 2 ? ' (أحمد)' : ''}'),
                            );
                          }).toList(),
                          onChanged: (int? newValue) {
                            if (newValue != null) {
                              setState(() {
                                selectedPins[roomIndex] = newValue;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () => addDevice(roomIndex),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text('Add Device'),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'Devices in this room:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...(room['devices'] as List?)?.map<Widget>((d) {
                          if (d == null || d is! Map || d.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          
                          final deviceName = d['name']?.toString() ?? 'Unknown Device';
                          final devicePin = d['pin'];
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.device_hub,
                                  color: Colors.deepPurple,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    deviceName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                if (devicePin != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.deepPurple.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'PIN: $devicePin',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.deepPurple,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }) ?? [],
                        const SizedBox(height: 15),
                        ElevatedButton.icon(
                          onPressed: () => deleteRoom(roomIndex),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(Icons.delete),
                          label: const Text('Delete Room'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      clientImage = File(picked.path);
      await LocalData.saveClientImage(picked.path);
      setState(() {});
    }
  }

  Future<void> addRoom() async {
    if (roomController.text.isEmpty) return;
    await LocalData.addRoom(roomController.text);
    roomController.clear();
    loadData();
  }

  Future<void> addDevice(int roomIndex) async {
    try {
      // Check if room index is valid
      if (roomIndex < 0 || roomIndex >= rooms.length) {
        _showMessage('Invalid room index', Colors.red);
        return;
      }
      
      print('🔧 Adding device to room $roomIndex');
      print('🔧 Available controllers: ${deviceControllers.keys}');
      
      // Get or create controller for this room
      TextEditingController controller;
      if (deviceControllers.containsKey(roomIndex)) {
        controller = deviceControllers[roomIndex]!;
        print('🔧 Using existing controller for room $roomIndex');
      } else {
        controller = TextEditingController();
        deviceControllers[roomIndex] = controller;
        print('🔧 Created new controller for room $roomIndex');
      }
      
      final deviceName = controller.text.trim();
      final selectedPin = selectedPins[roomIndex] ?? 2;
      
      // Validate device name
      if (deviceName.isEmpty) {
        _showMessage('Please enter device name', Colors.red);
        return;
      }
      
      // Check for pin conflicts
      bool pinUsed = false;
      for (var room in rooms) {
        if (room.isEmpty) continue;
        
        final devicesList = room['devices'];
        if (devicesList == null || devicesList is! List) continue;
        
        for (var device in devicesList) {
          if (device == null || device is! Map || device.isEmpty) continue;
          
          final devicePin = device['pin'];
          if (devicePin != null && devicePin == selectedPin) {
            pinUsed = true;
            break;
          }
        }
        if (pinUsed) break;
      }
      
      if (pinUsed) {
        _showMessage('Pin D$selectedPin is already used by another device', Colors.orange);
        return;
      }
      
      // Save to local storage immediately
      await LocalData.addDevice(
        roomIndex: roomIndex,
        deviceName: deviceName,
        pin: selectedPin,
      );
      
      // Clear input field
      controller.clear();
      
      // Reload data immediately after saving
      await loadData();
      
      _showMessage('Device "$deviceName" added successfully on pin D$selectedPin', Colors.green);
      
    } catch (e) {
      print('Error adding device: $e');
      _showMessage('Error adding device: $e', Colors.red);
    }
  }

  Future<void> deleteRoom(int roomIndex) async {
    try {
      // Validate room index
      if (roomIndex < 0 || roomIndex >= rooms.length) {
        _showMessage('Invalid room index', Colors.red);
        return;
      }
      
      final room = rooms[roomIndex];
      final roomName = room['name']?.toString() ?? 'Room ${roomIndex + 1}';
      
      // Show confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Delete Room'),
            content: Text('Are you sure you want to delete "$roomName"?\n\nThis will also delete all devices in this room.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          );
        },
      );
      
      if (confirmed == true) {
        // Delete from local storage immediately
        await LocalData.deleteRoom(roomIndex);
        
        // Reload data immediately after deletion
        await loadData();
        
        _showMessage('Room "$roomName" deleted successfully', Colors.green);
      }
    } catch (e) {
      print('Error deleting room: $e');
      _showMessage('Error deleting room: $e', Colors.red);
    }
  }

  void _showMessage(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
