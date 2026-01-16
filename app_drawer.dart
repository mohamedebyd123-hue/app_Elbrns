import 'package:flutter/material.dart';
import 'storge/data.dart';
import 'dart:io';
import 'contact_page.dart';
import 'esp32_test_page.dart';
import 'esp32_control_page.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String? clientName;
  String? clientImage;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    clientName = await LocalData.getClientName();
    clientImage = await LocalData.getClientImage();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.deepPurple),
            currentAccountPicture: CircleAvatar(
              backgroundImage: clientImage != null
                  ? FileImage(File(clientImage!)) as ImageProvider
                  : const AssetImage('assets/user.png'),
            ),
            accountName: Text(clientName ?? 'Smart Home mody'),
            accountEmail: const Text('Smart Home Application'),
          ),

          ListTile(
            leading: const Icon(Icons.meeting_room),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
            },
          ),

          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('عن التطبيق'),
            onTap: () {
              Navigator.pop(context);
            },
          ),

          ListTile(
            leading: const Icon(Icons.contact_phone),
            title: const Text('تواصل معنا'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactPage()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.wifi_tethering),
            title: const Text('اخستبار الاتصال'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ESP32TestPage()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('غرفة التحكم'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ESP32ControlPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
