import 'package:flutter/material.dart';
import 'screens/pfe_sqlite_demo_screen.dart';

void main() {
  runApp(const MaterialApp(
    home: Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school, size: 64, color: Colors.purple),
            SizedBox(height: 20),
            Text(
              'DÉMO PFE DIRECTE',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                runApp(const MaterialApp(home: PfeSqliteDemoScreen()));
              },
              child: Text('Voir la base SQLite'),
            ),
          ],
        ),
      ),
    ),
  ));
}
