import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ESP32ControlPage extends StatefulWidget {
  const ESP32ControlPage({super.key});

  @override
  State<ESP32ControlPage> createState() => _ESP32ControlPageState();
}

class _ESP32ControlPageState extends State<ESP32ControlPage> {
  // All pins from your ESP32 code
  final List<int> pins = [15, 2, 4, 5, 18, 19, 21, 22, 23, 32, 12, 14, 27, 26, 33];
  final Map<int, bool> pinStates = {};
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize all pins to OFF
    for (int pin in pins) {
      pinStates[pin] = false;
    }
  }

  Future<void> togglePin(int pin) async {
    if (isLoading) return; // Prevent multiple simultaneous presses
    
    setState(() {
      isLoading = true;
    });

    try {
      final bool currentState = pinStates[pin] ?? false;
      final bool newState = !currentState;
      
      // Update state immediately for better UX
      setState(() {
        pinStates[pin] = newState;
      });
      
      // Create URL based on your ESP32 code format
      final String route = '/LED${pin}_${newState ? "ON" : "OFF"}';
      final String fullUrl = 'http://192.168.4.1$route';
      
      print('🚀 Toggling pin $pin to ${newState ? "ON" : "OFF"}');
      print('   URL: $fullUrl');
      
      final response = await http.get(
        Uri.parse(fullUrl),
      ).timeout(
        const Duration(seconds: 5),
      );
      
      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        print('✅ Pin $pin turned ${newState ? "ON" : "OFF"}');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Pin $pin (${getPinName(pin)}) turned ${newState ? "ON" : "OFF"}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 1),
            ),
          );
        }
      } else {
        // Revert state if failed
        setState(() {
          pinStates[pin] = currentState;
        });
        print('❌ Failed to control pin $pin');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to control pin $pin'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      // Revert state if error
      setState(() {
        pinStates[pin] = pinStates[pin] ?? false; // Keep current state
      });
      print('🔴 Error controlling pin $pin: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> turnAllOn() async {
    if (isLoading) return; // Prevent multiple simultaneous operations
    
    setState(() {
      isLoading = true;
    });
    
    try {
      for (int pin in pins) {
        if (!(pinStates[pin] ?? false)) {
          await togglePin(pin);
          await Future.delayed(const Duration(milliseconds: 200)); // Increased delay
        }
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> turnAllOff() async {
    if (isLoading) return; // Prevent multiple simultaneous operations
    
    setState(() {
      isLoading = true;
    });
    
    try {
      for (int pin in pins) {
        if (pinStates[pin] ?? false) {
          await togglePin(pin);
          await Future.delayed(const Duration(milliseconds: 200)); // Increased delay
        }
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  String getPinName(int pin) {
    // Map pin numbers to common names
    switch (pin) {
      case 2: return 'D2 (أحمد)';
      case 4: return 'D4';
      case 5: return 'D5';
      case 12: return 'D12';
      case 14: return 'D14';
      case 15: return 'D15';
      case 18: return 'D18';
      case 19: return 'D19';
      case 21: return 'D21';
      case 22: return 'D22';
      case 23: return 'D23';
      case 26: return 'D26';
      case 27: return 'D27';
      case 32: return 'D32';
      case 33: return 'D33';
      default: return 'Pin $pin';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ESP32 Control Room'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            onPressed: turnAllOn,
            icon: const Icon(Icons.power_settings_new),
            tooltip: 'Turn All ON',
          ),
          IconButton(
            onPressed: turnAllOff,
            icon: const Icon(Icons.power_off),
            tooltip: 'Turn All OFF',
          ),
        ],
      ),
      body: Column(
        children: [
          // Status bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.deepPurple.shade50,
            child: Column(
              children: [
                const Text(
                  'ESP32 Control Panel',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Connected to: 192.168.4.1',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.deepPurple.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'WiFi: BERNS | Password: 24681012',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.deepPurple.shade600,
                  ),
                ),
              ],
            ),
          ),
          
          // Pin grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                ),
                itemCount: pins.length,
                itemBuilder: (context, index) {
                  final int pin = pins[index];
                  final bool isOn = pinStates[pin] ?? false;
                  
                  return GestureDetector(
                    onTap: isLoading ? null : () => togglePin(pin),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isOn 
                              ? [Colors.green.shade400, Colors.green.shade600]
                              : [Colors.grey.shade400, Colors.grey.shade600],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: isOn ? Colors.green.shade300 : Colors.grey.shade300,
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isOn ? Icons.lightbulb : Icons.lightbulb_outline,
                            color: Colors.white,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            getPinName(pin),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            isOn ? 'ON' : 'OFF',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pop(context);
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.arrow_back),
      ),
    );
  }
}
