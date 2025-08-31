import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:todoapp_with_mern/config.dart';
import 'package:todoapp_with_mern/login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();
  bool _isNotValidate = false;
  @override
  void dispose() {
    super.dispose();
    emailController.dispose();
    passwordController.dispose();
  }

  void registerUser() async {
    if (emailController.text.isNotEmpty && passwordController.text.isNotEmpty) {
      var regbody = {
        'email': emailController.text,
        'password': passwordController.text,
      };
      var response = await http.post(
        Uri.parse(registration),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(regbody),
      );
      var jsonResponse = jsonDecode(response.body);
      // print(response);
      if (jsonResponse['status']) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => LoginPage()),
        );
      } else {
        print('some error occured');
      }
    } else {
      setState(() {
        _isNotValidate = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Email'),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                hintText: 'email',
                border: OutlineInputBorder(),
              ),
            ),
            Text('Password'),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(
                hintText: 'password',
                border: OutlineInputBorder(),
              ),
            ),
            GestureDetector(
              onTap: () => {registerUser()},
              child: Container(
                decoration: BoxDecoration(border: Border.all()),
                child: Text('register'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
