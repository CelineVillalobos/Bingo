import 'package:flutter/material.dart';
import 'pages/home_pages.dart';

//Programa principal, contiene 
void main() => runApp(BingoGeneratorApp());

class BingoGeneratorApp extends StatelessWidget {
  const BingoGeneratorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Generador de Bingos',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: BingoHomePage(),
    );
  }
}
