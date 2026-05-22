import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xFF016630),titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          title: Center(child: const Text('Pakar Cabai')),
        ),
        body: Container(
          width: double.infinity,
          height: 415,
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              side:BorderSide(
                width: 1,
                color: Color.fromARGB(255, 103, 179, 255),
              ),
              borderRadius: BorderRadius.circular(14),
             ),
            shadows: [
              BoxShadow(
                color: Color(0x19000000),
                blurRadius: 2,
                offset: Offset(0, 1),
                spreadRadius: -1,
              ),
              BoxShadow(
                color: Color(0x19000000),
                blurRadius: 3,
                offset: Offset(0, 1),
                spreadRadius: 0,
              )
            ],
            image: DecorationImage(
              opacity: 0.2,
              image: NetworkImage('lib/icons/daun_bgp.png'),
              fit: BoxFit.cover,
            ),
          ),

        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Color(0xFFFFFFFF),
          selectedItemColor: const Color(0xFF008236),
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: 'Diagnosa',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.book),
              label: 'Penyakit',
            ),
          ],
        ),
      ),
    );
  }
}