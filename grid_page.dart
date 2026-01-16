import 'package:flutter/material.dart';
import 'modern_room_page.dart';
import 'storge/data.dart';

class GridPage extends StatefulWidget {
  final int roomIndex;
  final String roomName;

  const GridPage({super.key, required this.roomIndex, required this.roomName});

  @override
  State<GridPage> createState() => _GridPageState();
}

class _GridPageState extends State<GridPage> {
  List<Map<String, dynamic>>? rooms;
  List<Map<String, dynamic>>? devices;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      
      // Reload fresh data from storage
      rooms = await LocalData.getRooms();
      
      // Null and empty checks
      if (rooms == null || rooms!.isEmpty) {
        throw Exception('No rooms found');
      }
      
      // Index validation
      if (widget.roomIndex < 0 || widget.roomIndex >= rooms!.length) {
        throw Exception('Invalid room index: ${widget.roomIndex}');
      }
      
      final room = rooms![widget.roomIndex];
      
      // Room validation
      if (room.isEmpty) {
        throw Exception('Room is empty');
      }
      
      final devicesList = room['devices'];
      
      // Devices list validation
      if (devicesList != null && devicesList is List) {
        devices = List<Map<String, dynamic>>.from(devicesList);
      } else {
        devices = [];
      }
      
    } catch (e) {
      print('Error loading data: $e');
      setState(() {
        errorMessage = e.toString();
        devices = [];
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void didUpdateWidget(GridPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload data when widget updates
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    // Show loading state
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Show error state
    if (errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.roomName),
          backgroundColor: Colors.deepPurple,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 80,
                color: Colors.red,
              ),
              const SizedBox(height: 20),
              const Text(
                'Error loading room',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                errorMessage!,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loadData,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // Show empty state
    if (devices == null || devices!.isEmpty) {
      return ModernRoomPage(
        roomName: widget.roomName,
        devices: [],
      );
    }

    return ModernRoomPage(
      roomName: widget.roomName,
      devices: devices!,
    );
  }
}
