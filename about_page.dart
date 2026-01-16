import 'package:flutter/material.dart';
import 'contact_page.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عن التطبيق'),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Logo and Title
            Center(
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.home,
                      size: 60,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Smart Home Control',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // App Description
            _buildSection(
              '🏠 عن التطبيق',
              'تطبيق Smart Home Control هو نظام متطور للتحكم في الأجهزة المنزلية الذكية. يتيح لك التحكم في الإضاءة والمعدات الكهربائية من خلال هاتفك الذكي بسهولة وأمان.',
            ),
            
            const SizedBox(height: 30),
            
            // Features
            _buildSection(
              '✨ المميزات',
              '• تحكم سهل في الأجهزة من أي مكان\n'
              '• واجهة مستخدم عصرية وسهلة الاستخدام\n'
              '• إضافة غرف وأجهزة غير محدودة\n'
              '• اتصال آمن مع ESP32\n'
              '• حفظ بيانات المستخدم محلياً\n'
              '• تصميم جذاب وتجربة مستخدم ممتازة',
            ),
            
            const SizedBox(height: 30),
            
            // Technology
            _buildSection(
              '🛠️ التقنية المستخدمة',
              '• Flutter لتطوير واجهة المستخدم\n'
              '• ESP32 للتحكم في الأجهزة\n'
              '• WiFi للاتصال بالإنترنت\n'
              '• SharedPreferences للتخزين المحلي\n'
              '• HTTP Protocol للتواصل مع الأجهزة',
            ),
            
            const SizedBox(height: 30),
            
            // Developer Info
            _buildSection(
              '👨‍💻 مطور التطبيق',
              'تم تطوير هذا التطبيق بواسطة فريق متخصص في تطوير حلول المنازل الذكية. نهدف لتقديم أفضل تجربة تحكم في الأجهزة المنزلية.',
            ),
            
            const SizedBox(height: 40),
            
            // Contact Button
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ContactPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.contact_phone),
                label: const Text('تواصل معنا'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          content,
          style: const TextStyle(
            fontSize: 16,
            height: 1.5,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
