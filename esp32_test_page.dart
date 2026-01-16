import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ESP32TestPage extends StatefulWidget {
  const ESP32TestPage({super.key});

  @override
  State<ESP32TestPage> createState() => _ESP32TestPageState();
}

class _ESP32TestPageState extends State<ESP32TestPage> {
  bool isTesting = false;
  String testResult = '';
  List<String> testLog = [];

  Future<void> testESP32Connection() async {
    setState(() {
      isTesting = true;
      testResult = 'جاري الاتصال...';
      testLog.clear();
    });

    try {
      // Test 1: Basic connection
      addLog('🔍 جاري الاتصال بـ ESP32...');
      
      final response = await http.get(
        Uri.parse('http://192.168.4.1/'),
      ).timeout(const Duration(seconds: 10));

      addLog('📡 حالة الاستجابة: ${response.statusCode}');
      addLog('📡 محتوى الاستجابة: ${response.body}');

      if (response.statusCode == 200) {
        addLog('✅ تم الاتصال بنجاح!');
        
        // Test 2: Test specific pins
        await testPin(2, 'D2 (أحمد)');
        await Future.delayed(const Duration(milliseconds: 500));
        await testPin(14, 'D14');
        await Future.delayed(const Duration(milliseconds: 500));
        await testPin(15, 'D15');
        
        setState(() {
          testResult = '✅ تمت جميع الاختبارات بنجاح!';
        });
      } else {
        addLog('❌ فشل الاتصال بالحالة: ${response.statusCode}');
        setState(() {
          testResult = '❌ تعذر الاتصال';
        });
      }
    } catch (e) {
      addLog('🔴 خطأ في الاتصال: $e');
      addLog('🔴 تأكد من الاتصال بشبكة WiFi: BERNS');
      setState(() {
        testResult = '❌ تعذر الاتصال';
      });
    } finally {
      setState(() {
        isTesting = false;
      });
    }
  }

  Future<void> testPin(int pin, String pinName) async {
    addLog('🔍 اختبار $pinName (Pin $pin)...');
    
    try {
      // Test ON
      final onResponse = await http.get(
        Uri.parse('http://192.168.4.1/LED${pin}_ON'),
      ).timeout(const Duration(seconds: 5));

      if (onResponse.statusCode == 200) {
        addLog('✅ $pinName تم التشغيل بنجاح');
        
        // Test OFF
        await Future.delayed(const Duration(milliseconds: 200));
        final offResponse = await http.get(
          Uri.parse('http://192.168.4.1/LED${pin}_OFF'),
        ).timeout(const Duration(seconds: 5));

        if (offResponse.statusCode == 200) {
          addLog('✅ $pinName تم الإطفاء بنجاح');
        } else {
          addLog('❌ $pinName فشل الإطفاء: ${offResponse.statusCode}');
        }
      } else {
        addLog('❌ $pinName فشل التشغيل: ${onResponse.statusCode}');
      }
    } catch (e) {
      addLog('🔴 خطأ في اختبار $pinName: ${e.toString()}');
    }
  }

  void addLog(String message) {
    setState(() {
      testLog.add('${DateTime.now().toString().substring(11, 19)} - $message');
    });
    print(message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ESP32 Connection Test'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Test Result
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: testResult.contains('✅') 
                    ? Colors.green.shade50
                    : testResult.contains('❌') 
                        ? Colors.red.shade50
                        : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: testResult.contains('✅') 
                      ? Colors.green
                      : testResult.contains('❌') 
                          ? Colors.red
                          : Colors.blue,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Connection Status',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    testResult.isEmpty ? 'Not tested yet' : testResult,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Test Button
            ElevatedButton(
              onPressed: isTesting ? null : testESP32Connection,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: isTesting
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text('Testing...'),
                      ],
                    )
                  : const Text('Test ESP32 Connection'),
            ),
            
            const SizedBox(height: 20),
            
            // Connection Info
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connection Info:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('WiFi Network: BERNS'),
                    Text('Password: 24681012'),
                    Text('ESP32 IP: 192.168.4.1'),
                    Text('Protocol: HTTP GET'),
                    SizedBox(height: 8),
                    Text(
                      'Make sure your phone is connected to the ESP32 WiFi network before testing.',
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Test Log
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Test Log:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: testLog.isEmpty
                            ? const Center(
                                child: Text(
                                  'No tests run yet',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            : ListView.builder(
                                itemCount: testLog.length,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 2),
                                    child: Text(
                                      testLog[index],
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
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
