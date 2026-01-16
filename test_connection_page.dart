import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TestConnectionPage extends StatefulWidget {
  const TestConnectionPage({super.key});

  @override
  State<TestConnectionPage> createState() => _TestConnectionPageState();
}

class _TestConnectionPageState extends State<TestConnectionPage> {
  final TextEditingController ipController = TextEditingController(
    text: '192.168.4.1',
  );
  bool isLoading = false;
  String testResult = '';

  Future<void> testConnection() async {
    setState(() {
      isLoading = true;
      testResult = '';
    });

    try {
      final String esp32Url = 'http://${ipController.text}/';
      
      print('🔍 Testing connection to: $esp32Url');
      
      final response = await http.get(
        Uri.parse(esp32Url),
      ).timeout(
        const Duration(seconds: 10),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        setState(() {
          testResult = '✅ Connected successfully!\nESP32 is online and responding.\n\nResponse: ${response.body}';
        });
        print('✅ Connection successful!');
      } else {
        setState(() {
          testResult = '❌ Connection failed!\nStatus: ${response.statusCode}\nBody: ${response.body}';
        });
        print('❌ Connection failed with status: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        testResult = '🔴 Error: ${e.toString()}\n\nPossible solutions:\n1. Connect to ESP32 WiFi: "BERNS"\n2. Password: "24681012"\n3. Check ESP32 is powered on\n4. Verify IP address: 192.168.4.1\n5. Disable mobile data\n6. Try connecting to ESP32 network first';
      });
      print('🔴 Connection error: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test ESP32 Connection'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Test ESP32 Connection',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Enter your ESP32 IP address and test the connection:',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: ipController,
              decoration: const InputDecoration(
                labelText: 'ESP32 IP Address',
                hintText: 'e.g., 192.168.4.1',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.wifi),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : testConnection,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Test Connection'),
            ),
            const SizedBox(height: 20),
            if (testResult.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: testResult.contains('✅') 
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: testResult.contains('✅') 
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
                child: Text(
                  testResult,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            const Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🔧 Troubleshooting:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text('1. Make sure ESP32 is powered on'),
                    const Text('2. Check ESP32 is connected to WiFi'),
                    const Text('3. Verify IP address is correct'),
                    const Text('4. Try pinging: ping 192.168.4.1'),
                    const Text('5. Check firewall settings'),
                    const Text('6. Restart ESP32 if needed'),
                  ],
                ),
              ),
            ),
          ],
        ),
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
