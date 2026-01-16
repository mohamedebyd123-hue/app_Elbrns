import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'flip_button.dart';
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

  Future<void> syncAllDevicesFromBoard() async {
    try {
      print('🔄 Syncing all devices from board...');
      
      final String esp32Url = 'http://192.168.4.1';
      final String route = '/ALL_STATUS';
      final String fullUrl = '$esp32Url$route';

      final response = await http
          .get(Uri.parse(fullUrl))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        // Parse response - expect format like: "2:ON,4:OFF,5:ON"
        final responseText = response.body.trim();
        print('📡 Board Response: $responseText');
        
        // Store states to avoid multiple setState calls
        final Map<int, bool> deviceStates = {};
        
        // Parse each device state
        final states = responseText.split(',');
        for (final state in states) {
          final parts = state.split(':');
          if (parts.length == 2) {
            final pin = int.tryParse(parts[0].trim());
            final isOn = parts[1].trim().toUpperCase() == 'ON';
            
            if (pin != null) {
              deviceStates[pin] = isOn;
              print('✅ Pin $pin is ${isOn ? "ON" : "OFF"}');
            }
          }
        }
        
        // Update all devices at once to avoid flickering
        if (mounted && deviceStates.isNotEmpty) {
          setState(() {
            // The flip buttons will read their states individually
          });
        }
      } else {
        print('❌ Failed to sync from board: ${response.statusCode}');
      }
    } catch (e) {
      print('🔴 Error syncing from board: $e');
      print('🔴 Make sure you are connected to WiFi: BERNS');
      print('🔴 ESP32 IP: 192.168.4.1');
    }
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
      
      // Sync all devices from board after loading data
      if (errorMessage == null) {
        await syncAllDevicesFromBoard();
      }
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
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.deepPurple.shade400,
                Colors.deepPurple.shade600,
                Colors.deepPurple.shade800,
              ],
            ),
          ),
          child: const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ),
      );
    }

    // Show error state
    if (errorMessage != null) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.deepPurple.shade400,
                Colors.deepPurple.shade600,
                Colors.deepPurple.shade800,
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 80,
                  color: Colors.white,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Error loading data',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  errorMessage!,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: loadData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.deepPurple,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade400,
              Colors.deepPurple.shade600,
              Colors.deepPurple.shade800,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.meeting_room,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        widget.roomName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Devices Grid
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (scrollNotification) {
                    // When scrolling stops, check for newly visible buttons
                    if (scrollNotification is ScrollEndNotification) {
                      _refreshVisibleButtons();
                    }
                    return false;
                  },
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 4,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: Colors.deepPurple,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Control Panel',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.deepPurple.shade50,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: devices != null && devices!.isNotEmpty
                                    ? Text(
                                        '${devices!.length} devices',
                                        style: TextStyle(
                                          color: Colors.deepPurple,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      )
                                    : const CircularProgressIndicator(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: _buildDevicesGrid(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          try {
            Navigator.popUntil(context, (route) => route.isFirst);
          } catch (e) {
            print('Error navigating back: $e');
            if (mounted && Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          }
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.home),
      ),
    );
  }

  void _refreshVisibleButtons() {
    // Force refresh of all visible buttons after scrolling
    if (mounted) {
      setState(() {
        // This will trigger rebuild of visible buttons
        // and they will read their states from the board
      });
    }
  }

  Widget _buildDevicesGrid() {
    if (devices == null || devices!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.device_hub_outlined,
              size: 80,
              color: Colors.deepPurple.shade200,
            ),
            const SizedBox(height: 20),
            const Text(
              'No devices yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Add devices from the admin panel',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }
    
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 0.85,
      ),
      itemCount: devices!.length,
      itemBuilder: (context, index) {
        if (index < 0 || index >= devices!.length) {
          return const SizedBox.shrink();
        }
        
        final device = devices![index];
        
        if (device == null || device.isEmpty) {
          return const SizedBox.shrink();
        }
        
        return _buildDeviceCard(device, index);
      },
    );
  }

  Widget _buildDeviceCard(Map<String, dynamic> device, int index) {
    if (device == null || device.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final deviceName = device['name']?.toString() ?? 'Unknown Device';
    final devicePin = device['pin'];
    
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 500 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        if (!mounted) return const SizedBox.shrink();
        
        return Transform.scale(
          scale: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple.shade50,
              Colors.deepPurple.shade100,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(
            color: Colors.deepPurple.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Device Icon/Text
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    deviceName,
                    style: const TextStyle(
                      color: Colors.deepPurple,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              
              const Spacer(),
              
              // Control Button - Flip Button
              SmartFlipButton(
                deviceName: deviceName,
                pin: devicePin != null ? int.tryParse(devicePin.toString()) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
