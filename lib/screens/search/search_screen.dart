import 'package:flutter/material.dart';

import '../../models/app_user.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Поиск')),
      body: const Center(
        child: Text(
          'Поиск скоро появится',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
