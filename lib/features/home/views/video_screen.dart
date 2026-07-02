import 'package:flutter/material.dart';

class VideoScreen extends StatelessWidget {
  const VideoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black ,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Video',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          ),
        ),
      body: Column(
        children: [
          const Divider(height: 1, color: Colors.grey,),
          Center(
            child: Text('halaman video'),
          )
        ],
      )
    );
  }
}