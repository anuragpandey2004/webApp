// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:webapp/screens/web_view_Screen.dart';

// import 'setup_screen.dart';

// class SplashScreen extends StatefulWidget {
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   String? licenseApi;
//   String? webApi;

//   @override
//   void initState() {
//     super.initState();
//     _checkSavedUrls();
//   }

//   Future<void> _checkSavedUrls() async {
//     final prefs = await SharedPreferences.getInstance();
//     licenseApi = prefs.getString('license_api');
//     webApi = prefs.getString('web_api');

//     if (licenseApi == null || webApi == null) {
//       // 👉 First launch, no URLs
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => SetupScreen()),
//       );
//     } else {
//       // 👉 Already saved, check license
//       _checkLicense();
//     }
//   }

//   Future<void> _checkLicense() async {
//     try {
//       final res = await http.get(Uri.parse("${licenseApi!}/global_settings"));

//       print("🔎 API Response Code: ${res.statusCode}");
//       print("🔎 API Response Body: ${res.body}");

//       if (res.statusCode == 200) {
//         final body = json.decode(res.body);

//         if (body['is_date_valid'] == true) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => WebViewScreen(url: webApi!)),
//           );
//         } else {
//           _showError("License expired! Valid until: ${body['valid_date']}");
//         }
//       } else {
//         _showError("License check failed!");
//       }
//     } catch (e) {
//       _showError("Error");
//     }
//   }

//   void _showError(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (_) => SetupScreen()),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(child: CircularProgressIndicator()),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:webapp/screens/web_view_Screen.dart';
import 'setup_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? licenseApi;
  String? webApi;
  String? componyName;
  String? androidId;
  @override
  void initState() {
    super.initState();
    _checkSavedUrls();
  }

  Future<void> _checkSavedUrls() async {
    final prefs = await SharedPreferences.getInstance();
    licenseApi = prefs.getString('license_api');
    webApi = prefs.getString('web_api');
    componyName = prefs.getString('compony_name');
    androidId = prefs.getString('android_id');
    if (licenseApi == null || webApi == null) {
      // First launch, no URLs
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SetupScreen()),
      );
    } else {
      // URLs exist, check license
      _checkLicense();
    }
  }

// https://www.techgendigital.com/global_settings?company_name=Techgen&android_id=test_2
  Future<void> _checkLicense() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedDate = prefs.getString('license_valid_date');
    DateTime now = DateTime.now();

    // Try fetching updated date from API
    try {
      final res = await http.get(Uri.parse(
          "${licenseApi!}/global_settings?company_name=${componyName!}&android_id=${androidId!}"));
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        if (body['valid_date'] != null) {
          String validDate = body['valid_date'];
          await prefs.setString(
              'license_valid_date', validDate); // save/update date
          savedDate = validDate; // use updated date
        }
      } else {
        print("error is=> ${res.body}");
        _showError(res.body);
      }
    } catch (e) {
      print("print $e");
      print("⚠️ API error, using saved date");
    }

    // Check license with savedDate (API updated or old)
    if (savedDate != null) {
      _navigateOrError(savedDate, now);
    } else {
      // No saved date → fallback to SetupScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SetupScreen()),
      );
    }
  }

  void _navigateOrError(String validDate, DateTime now) {
    DateTime valid = DateTime.parse(validDate);

    // License valid if today is same or before
    if (now.isAfter(valid)) {
      _showError("License expired! Valid until: $validDate");
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => WebViewScreen(url: webApi!)),
      );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SetupScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
