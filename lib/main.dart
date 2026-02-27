import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'package:vidlla/video_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PasswordScreen(),
    );
  }
}

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key});

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen>
    with SingleTickerProviderStateMixin {
  final String correctPass = "123578951";
  String input = "";

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _animation = Tween<double>(begin: 0, end: 24).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticIn),
    );
  }

  void checkPassword() {
    if (input == correctPass) {
      _showIpDialog();
    } else {
      _controller.forward(from: 0);
      setState(() => input = "");
    }
  }

  Future<void> _showIpDialog() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIp = prefs.getString("server_ip") ?? "";

    final TextEditingController ipController =
    TextEditingController(text: savedIp);

    if(!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Nhập IP Server"),
          content: TextField(
            controller: ipController,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(
              hintText: "192.168.x.x",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Huỷ"),
            ),
            ElevatedButton(
              onPressed: () async {
                final ip = ipController.text.trim();

                if (ip.isEmpty) return;

                /// 🔥 LƯU VÀO SHARED PREFERENCES
                await prefs.setString("server_ip", ip);

                Navigator.pop(context);

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        VideoListScreen(serverIp: ip),
                  ),
                );
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void onNumberTap(String number) {
    if (input.length >= correctPass.length) return;

    setState(() {
      input += number;
    });

    if (input.length == correctPass.length) {
      Future.delayed(const Duration(milliseconds: 200), checkPassword);
    }
  }

  void onDelete() {
    if (input.isEmpty) return;
    setState(() {
      input = input.substring(0, input.length - 1);
    });
  }

  Widget buildButton(String text,
      {VoidCallback? onTap, IconData? icon}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(22),
      ),
      onPressed: onTap,
      child: icon != null
          ? Icon(icon, size: 28)
          : Text(text, style: const TextStyle(fontSize: 26)),
    );
  }

  Widget buildNumberPad() {
    final items = [
      '1','2','3',
      '4','5','6',
      '7','8','9',
      '', '0', 'del'
    ];

    return GridView.builder(
      shrinkWrap: true,
      itemCount: items.length,
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        if (item.isEmpty) return const SizedBox();

        if (item == 'del') {
          return buildButton(
            '',
            icon: Icons.backspace_outlined,
            onTap: onDelete,
          );
        }

        return buildButton(
          item,
          onTap: () => onNumberTap(item),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(
                sin(_animation.value * pi) * 10,
                0,
              ),
              child: child,
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Nhập mật khẩu",
                  style: TextStyle(
                      fontSize: 22,
                      color: Colors.white),
                ),
                const SizedBox(height: 20),

                /// Dots
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: List.generate(
                    correctPass.length,
                        (index) => Container(
                      margin:
                      const EdgeInsets.symmetric(
                          horizontal: 8),
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index < input.length
                            ? Colors.white
                            : Colors.grey,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                buildNumberPad(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}