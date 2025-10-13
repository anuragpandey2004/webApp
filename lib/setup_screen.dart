import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webapp/helpers/device_id_manager.dart';
import 'package:webapp/screens/web_view_Screen.dart';
import 'package:webapp/splash_screen.dart';

class SetupScreen extends StatefulWidget {
  @override
  _SetupScreenState createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final licenseController = TextEditingController();
  final webController = TextEditingController();
  final componyNameController = TextEditingController();

  Future<void> _saveUrls() async {
    final prefs = await SharedPreferences.getInstance();
    final licenseUrl = licenseController.text.trim();
    final webUrl = webController.text.trim();
    final componyName = componyNameController.text.trim();
    await prefs.setString('license_api', licenseUrl);
    await prefs.setString('web_api', webUrl);
    await prefs.setString('compony_name', componyName);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SplashScreen()),
    );
  }

  @override
  void initState() {
    _initDeviceId();
    super.initState();
  }

  Future<void> _initDeviceId() async {
    final id = await DeviceIdManager.getDeviceId(); // <-- get the ID here
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('android_id', id);
    print(id);
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        title: const Text("Setup URLs"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade600,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 8,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.settings, size: 60, color: Colors.blue),
                    const SizedBox(height: 16),
                    const Text(
                      "Enter Your API URLs",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: componyNameController,
                      decoration: InputDecoration(
                        labelText: "Compony Name",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.business),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: licenseController,
                      decoration: InputDecoration(
                        labelText: "License API URL",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.vpn_key),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: webController,
                      decoration: InputDecoration(
                        labelText: "WebView API URL",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.web),
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: Colors.blue.shade600,
                        ),
                        onPressed: _saveUrls,
                        icon: const Icon(
                          Icons.save,
                          color: Colors.black,
                        ),
                        label: const Text(
                          "Save & Continue",
                          style: TextStyle(fontSize: 16, color: Colors.black),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
