import 'package:flutter/material.dart';

class MLConnectScreen extends StatefulWidget {
  const MLConnectScreen({super.key});

  @override
  State<MLConnectScreen> createState() => _MLConnectScreenState();
}

class _MLConnectScreenState extends State<MLConnectScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ML Connect'),
      ),
      body: const Center(
        child: Text('ML Connection Screen'),
      ),
    );
  }
}