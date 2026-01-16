import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'flip_button.dart';
import 'storge/data.dart';

class ModernRoomPage extends StatefulWidget {
  final String roomName;
  final List<Map<String, dynamic>> devices;

  const ModernRoomPage({
    super.key,
    required this.roomName,
    required this.devices,
  });

  @override
  State<ModernRoomPage> createState() => _ModernRoomPageState();
}

class _ModernRoomPageState extends State<ModernRoomPage>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _fabController;
  late Animation<double> _headerAnimation;
  late Animation<double> _fabAnimation;
  
  // Data management
  List<Map<String, dynamic>> _devices = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
    
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _headerAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeInOut,
    ));
    
    _fabAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabController,
      curve: Curves.elasticOut,
    ));
    
    _headerController.forward();
    _fabController.forward();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      
      // Reload fresh data from storage
      final rooms = await LocalData.getRooms();
      
      // Find current room by name (safer than index)
      Map<String, dynamic>? currentRoom;
      try {
        currentRoom = rooms.firstWhere(
          (room) => room['name'] == widget.roomName,
          orElse: () => {},
        );
      } catch (e) {
        print('Room not found: ${widget.roomName}');
      }
      
      if (currentRoom != null && currentRoom.isNotEmpty) {
        final devicesList = currentRoom['devices'];
        if (devicesList != null && devicesList is List) {
          _devices = List<Map<String, dynamic>>.from(devicesList);
        } else {
          _devices = [];
        }
      } else {
        _devices = [];
      }
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load devices';
        _devices = [];
      });
    }
  }

  @override
  void didUpdateWidget(ModernRoomPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload data when widget updates
    _loadData();
  }

  @override
  void dispose() {
    _headerController.stop();
    _headerController.dispose();
    _fabController.stop();
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Show loading state
    if (_isLoading) {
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
    if (_errorMessage != null) {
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
                  _errorMessage!,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _loadData,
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
              // Modern Header
              AnimatedBuilder(
                animation: _headerAnimation,
                builder: (context, child) {
                  if (!mounted) return const SizedBox.shrink();
                  
                  return Transform.translate(
                    offset: Offset(0, 50 * (1 - _headerAnimation.value)),
                    child: Opacity(
                      opacity: _headerAnimation.value,
                      child: _buildModernHeader(),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 20),
              
              // Devices Grid
              Expanded(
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
                        _buildSectionTitle(),
                        const SizedBox(height: 20),
                        Expanded(
                          child: _buildDevicesGrid(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _fabAnimation,
        builder: (context, child) {
          if (!mounted) return const SizedBox.shrink();
          
          return Transform.scale(
            scale: _fabAnimation.value,
            child: FloatingActionButton(
              onPressed: () async {
                try {
                  Navigator.popUntil(context, (route) => route.isFirst);
                } catch (e) {
                  print('Error navigating back: $e');
                  // Fallback navigation
                  if (mounted && Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                }
              },
              backgroundColor: Colors.deepPurple,
              child: const Icon(Icons.home),
            ),
          );
        },
      ),
    );
  }

  Widget _buildModernHeader() {
    return Container(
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
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Smart Room',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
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
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Row(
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
          child: _devices != null && _devices.isNotEmpty
              ? Text(
                  '${_devices.length} devices',
                  style: TextStyle(
                    color: Colors.deepPurple,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : const CircularProgressIndicator(),
          ),
       
      ],
    );
  }

  Widget _buildDevicesGrid() {
    if (_devices.isEmpty || _devices.isEmpty) {
      return _buildEmptyState();
    }
    
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 0.85,
      ),
      itemCount: _devices.length,
      itemBuilder: (context, index) {
        // Null and empty check for index
        if (index < 0 || index >= _devices.length) {
          return const SizedBox.shrink();
        }
        
        final device = _devices[index];
        
        // Null and empty check for device
        if (device == null || device.isEmpty) {
          return const SizedBox.shrink();
        }
        
        return _buildModernDeviceCard(device, index);
      },
    );
  }

  Widget _buildModernDeviceCard(Map<String, dynamic> device, int index) {
    // Null and empty checks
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
              // Device Icon
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getDeviceIcon(deviceName),
                  color: Colors.deepPurple,
                  size: 24,
                ),
              ),
              
              const Spacer(),
              
              // Device Name
              Text(
                deviceName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 8),
              
              // Pin Info (only show if pin exists and is not null)
              if (devicePin != null && devicePin != '')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'PIN: $devicePin',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              
              const SizedBox(height: 10),
              
              // Control Button - Always show flip button with safe data
              SmartFlipButton(
                deviceName: deviceName,
                pin: devicePin,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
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

  IconData _getDeviceIcon(String deviceName) {
    final name = deviceName.toLowerCase();
    
    if (name.contains('light') || name.contains('lamp') || name.contains('ضوء')) {
      return Icons.lightbulb;
    } else if (name.contains('fan') || name.contains('مروحة')) {
      return Icons.wind_power;
    } else if (name.contains('ac') || name.contains('تكييف')) {
      return Icons.ac_unit;
    } else if (name.contains('tv') || name.contains('تلفزيون')) {
      return Icons.tv;
    } else if (name.contains('door') || name.contains('باب')) {
      return Icons.meeting_room;
    } else if (name.contains('window') || name.contains('شباك')) {
      return Icons.window;
    } else if (name.contains('camera') || name.contains('كاميرا')) {
      return Icons.videocam;
    } else if (name.contains('lock') || name.contains('قفل')) {
      return Icons.lock;
    } else if (name.contains('speaker') || name.contains('سبيكر')) {
      return Icons.speaker;
    } else if (name.contains('heater') || name.contains('مدفأة')) {
      return Icons.local_fire_department;
    } else {
      return Icons.device_hub;
    }
  }
}
