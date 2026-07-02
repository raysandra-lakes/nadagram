import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold
          ),
          )
        ),
      body: const 
      Column(
        children: [
          const Divider(height: 1,color: Colors.grey,),
          Center(
            child: Text('halaman profile'),
          )
        ]
      ),
    );
  }
}