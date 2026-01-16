import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import 'package:http/http.dart' as http;

class SmartFlipButton extends StatefulWidget {
  final String deviceName;
  final int? pin;

  const SmartFlipButton({super.key, required this.deviceName, this.pin});

  @override
  State<SmartFlipButton> createState() => _SmartFlipButtonState();
}

class _SmartFlipButtonState extends State<SmartFlipButton>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool isOn = false;
  bool isLongPressing = false;
  Timer? _longPressTimer;
  bool isLoading = true;
  Timer? _debounceTimer;
  bool _hasReadInitialState = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(
      begin: 0,
      end: pi,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    
    // Wait for widget to be fully built before reading state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_hasReadInitialState) {
        _hasReadInitialState = true;
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) {
            readDeviceState();
          }
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Re-check visibility when dependencies change
    _readStateIfVisible();
  }

  void _readStateIfVisible() {
    if (!mounted || _hasReadInitialState) return;
    
    // Simple check - read state after a short delay to allow for scroll completion
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && !_hasReadInitialState) {
        _hasReadInitialState = true;
        readDeviceState();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && mounted) {
      // Re-read state when app comes to foreground
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          readDeviceState();
        }
      });
    }
  }

  void toggle() async {
    if (isLongPressing) return;
    
    if (isOn) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    setState(() => isOn = !isOn);

    // 🚀 ESP32 Control - Send command to device
    if (widget.pin != null) {
      await sendCommand(widget.pin!, isOn);
    }
  }

  void _startLongPress() {
    if (isLongPressing) return;
    
    setState(() {
      isLongPressing = true;
    });

    _longPressTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted && isLongPressing) {
        _showTimerDialog();
        setState(() {
          isLongPressing = false;
        });
      }
    });
  }

  void _cancelLongPress() {
    if (_longPressTimer != null) {
      _longPressTimer!.cancel();
      _longPressTimer = null;
    }
    if (mounted) {
      setState(() {
        isLongPressing = false;
      });
    }
  }

  void _showTimerDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        TimeOfDay onTime = TimeOfDay(hour: 7, minute: 0);
        TimeOfDay offTime = TimeOfDay(hour: 23, minute: 0);

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Timer - ${widget.deviceName}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Set timer for this device:'),
                  const SizedBox(height: 16),

                  // ON Time
                  Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.green),
                      const SizedBox(width: 8),
                      const Text('Turn ON:'),
                      const Spacer(),
                      InkWell(
                        onTap: () async {
                          final TimeOfDay? picked = await showTimePicker(
                            context: context,
                            initialTime: onTime,
                          );
                          if (picked != null) {
                            setState(() => onTime = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('${onTime.hour.toString().padLeft(2, '0')}:${onTime.minute.toString().padLeft(2, '0')}'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // OFF Time
                  Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.red),
                      const SizedBox(width: 8),
                      const Text('Turn OFF:'),
                      const Spacer(),
                      InkWell(
                        onTap: () async {
                          final TimeOfDay? picked = await showTimePicker(
                            context: context,
                            initialTime: offTime,
                          );
                          if (picked != null) {
                            setState(() => offTime = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.red.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('${offTime.hour.toString().padLeft(2, '0')}:${offTime.minute.toString().padLeft(2, '0')}'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${widget.deviceName} timer set: ON ${onTime.format(context)} - OFF ${offTime.format(context)}'),
                        backgroundColor: Colors.blue,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                    // TODO: Implement actual timer logic
                  },
                  child: const Text('Set Timer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 📡 Read device state from ESP32 with debouncing
  Future<void> readDeviceState() async {
    if (widget.pin == null || !mounted) return;
    
    // Cancel any pending requests
    _debounceTimer?.cancel();
    
    // Debounce to avoid rapid requests
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) return;
      
      try {
        final String esp32Url = 'http://192.168.4.1';
        final String route = '/STATUS${widget.pin}';
        final String fullUrl = '$esp32Url$route';

        print('🔍 Reading state from ESP32:');
        print('   URL: $fullUrl');
        print('   PIN: ${widget.pin}');

        final response = await http
            .get(Uri.parse(fullUrl))
            .timeout(const Duration(seconds: 2));

        print('📡 Response Status: ${response.statusCode}');
        print('📡 Response Body: ${response.body}');

        if (response.statusCode == 200 && mounted) {
          // Parse response - expect "ON" or "OFF"
          final state = response.body.trim().toUpperCase();
          final newState = state == 'ON';
          
          print('✅ Device state: Pin ${widget.pin} -> $state');
          
          setState(() {
            isOn = newState;
            isLoading = false;
            // Set animation to match current state
            if (isOn) {
              _controller.forward();
            } else {
              _controller.reverse();
            }
          });
        } else if (mounted) {
          setState(() => isLoading = false);
        }
      } catch (e) {
        print('🔴 Error reading device state: $e');
        print('🔴 Make sure you are connected to WiFi: BERNS');
        print('🔴 ESP32 IP: 192.168.4.1');
        if (mounted) {
          setState(() => isLoading = false);
        }
      }
    });
  }

  // 📡 ESP32 Communication Function
  Future<void> sendCommand(int pin, bool state) async {
    try {
      // Your ESP32 IP address (Access Point)
      final String esp32Url = 'http://192.168.4.1';

      // Create route based on your ESP32 code format
      final String route = '/LED${pin}_${state ? "ON" : "OFF"}';
      final String fullUrl = '$esp32Url$route';

      print('🚀 Sending command to ESP32:');
      print('   URL: $fullUrl');
      print('   PIN: $pin');
      print('   State: ${state ? "ON" : "OFF"}');
      print('   Device: ${widget.deviceName}');

      final response = await http
          .get(Uri.parse(fullUrl))
          .timeout(const Duration(seconds: 5));

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print(
          '✅ Command sent successfully: Pin $pin -> ${state ? "ON" : "OFF"}',
        );
      } else {
        print('❌ Failed to send command: ${response.statusCode}');
        print('❌ Response: ${response.body}');
      }
    } catch (e) {
      print('🔴 Error sending command: $e');
      print('🔴 Make sure you are connected to WiFi: BERNS');
      print('🔴 ESP32 IP: 192.168.4.1');
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _longPressTimer?.cancel();
    _longPressTimer = null;
    _controller.stop();
    _controller.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Show loading state while reading initial state
    if (isLoading) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.grey.shade400, Colors.grey.shade600]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Loading...',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: toggle,
      onLongPressStart: (_) => _startLongPress(),
      onLongPressEnd: (_) => _cancelLongPress(),
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, __) {
          if (!mounted) return const SizedBox.shrink();
          
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_animation.value),
            child: _animation.value <= pi / 2 ? front() : back(),
          );
        },
      ),
    );
  }

  Widget front() {
    return button(
      Colors.grey.shade700,
      Colors.grey.shade500,
      Icons.power,
      'OFF',
    );
  }

  Widget back() {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(pi),
      child: button(Colors.green, Colors.lightGreen, Icons.lightbulb, 'ON'),
    );
  }

  Widget button(Color c1, Color c2, IconData icon, String status) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c1, c2]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Colors.white, size: 36),
            Text(status, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
