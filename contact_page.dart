import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart'; // مش شغالة
import 'admin_Page.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  void _showContactDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: SelectableText(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Copied to clipboard!'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text('Copy'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تواصل معنا'),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onLongPress: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AdminPage()),
                      );
                    },
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.shade100,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.3),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.contact_support,
                        size: 50,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'تواصل معنا',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'نحن هنا لمساعدتك في أي وقت',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Contact Methods
            _buildContactCard(
              context,
              icon: Icons.phone,
              title: 'الهاتف',
              subtitle: '+20 123 456 7890',
              onTap: () => _launchPhone(context, '+201234567890'),
            ),
            
            const SizedBox(height: 15),
            
            _buildContactCard(
              context,
              icon: Icons.email,
              title: 'البريد الإلكتروني',
              subtitle: 'support@smarthome.com',
              onTap: () => _launchEmail(context, 'support@smarthome.com'),
            ),
            
            const SizedBox(height: 15),
            
            _buildContactCard(
              context,
              icon: Icons.message,
              title: 'WhatsApp',
              subtitle: '+20 123 456 7890',
              onTap: () => _launchWhatsApp(context, '+201234567890'),
            ),
            
            const SizedBox(height: 15),
            
            _buildContactCard(
              context,
              icon: Icons.language,
              title: 'الموقع الإلكتروني',
              subtitle: 'www.smarthome.com',
              onTap: () => _launchWebsite(context, 'https://facebook.com/smarthome'),
            ),
            
            const SizedBox(height: 15),
            
            _buildContactCard(
              context,
              icon: Icons.location_on,
              title: 'العنوان',
              subtitle: 'القاهرة، مصر',
              onTap: () => _launchMap(context, 'Cairo, Egypt'),
            ),
            
            const SizedBox(height: 40),
            
            // Working Hours
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.deepPurple.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ساعات العمل',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'الأحد - الخميس: 9:00 ص - 6:00 م\n'
                    'الجمعة - السبت: 10:00 ص - 4:00 م',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Social Media
            const Text(
              'تابعنا على',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 15),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSocialButton(
                  icon: Icons.facebook,
                  onTap: () => _launchWebsite(context, 'https://facebook.com/smarthome'),
                ),
                _buildSocialButton(
                  icon: Icons.camera_alt,
                  onTap: () => _launchWebsite(context, 'https://instagram.com/smarthome'),
                ),
                _buildSocialButton(
                  icon: Icons.play_arrow,
                  onTap: () => _launchWebsite(context, 'https://youtube.com/smarthome'),
                ),
                _buildSocialButton(
                  icon: Icons.chat,
                  onTap: () => _launchWebsite(context, 'https://twitter.com/smarthome'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.deepPurple.shade100,
          child: Icon(
            icon,
            color: Colors.deepPurple,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSocialButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.deepPurple.shade100,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.deepPurple,
          size: 25,
        ),
      ),
    );
  }

  Future<void> _launchPhone(BuildContext context, String phone) async {
    try {
      if (phone.isEmpty) {
        debugPrint('Phone number is empty');
        return;
      }
      // Show phone number in dialog instead of launching
      _showContactDialog(context, 'Phone Number', phone);
    } catch (e) {
      debugPrint('Error showing phone: $e');
    }
  }

  Future<void> _launchEmail(BuildContext context, String email) async {
    try {
      if (email.isEmpty) {
        debugPrint('Email is empty');
        return;
      }
      // Show email in dialog instead of launching
      _showContactDialog(context, 'Email Address', email);
    } catch (e) {
      debugPrint('Error showing email: $e');
    }
  }

  Future<void> _launchWhatsApp(BuildContext context, String phone) async {
    try {
      if (phone.isEmpty) {
        debugPrint('Phone number is empty');
        return;
      }
      // Show WhatsApp number in dialog
      _showContactDialog(context, 'WhatsApp', phone);
    } catch (e) {
      debugPrint('Error showing WhatsApp: $e');
    }
  }

  Future<void> _launchWebsite(BuildContext context, String url) async {
    try {
      if (url.isEmpty) {
        debugPrint('URL is empty');
        return;
      }
      // Show website in dialog
      _showContactDialog(context, 'Website', url);
    } catch (e) {
      debugPrint('Error showing website: $e');
    }
  }

  Future<void> _launchMap(BuildContext context, String address) async {
    try {
      if (address.isEmpty) {
        debugPrint('Address is empty');
        return;
      }
      // Show address in dialog
      _showContactDialog(context, 'Address', address);
    } catch (e) {
      debugPrint('Error showing address: $e');
    }
  }

}
