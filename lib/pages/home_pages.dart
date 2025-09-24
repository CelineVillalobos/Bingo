import 'dart:math';
import 'package:flutter/material.dart';
import '../models/bingo_carton.dart';
import '../widgets/bingo_carton_widget.dart';
import '../services/pdf_service.dart';
import 'package:printing/printing.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class BingoHomePage extends StatefulWidget {
  const BingoHomePage({super.key});

  @override
  _BingoHomePageState createState() => _BingoHomePageState();
}

class _BingoHomePageState extends State<BingoHomePage> {
  final Random _rng = Random();
  List<BingoCard> _cards = [];
  int _numCards = 1;
  final double _cardSize = 1.0;
  final TextEditingController _numController = TextEditingController(text: "1");

  String _slogan = "";
  File? _logoImage;
  bool _isPickingImage = false;

  final TextEditingController _sloganController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _sloganController.text = _slogan;
    _generateCards();
  }

  @override
  void dispose() {
    _numController.dispose();
    _sloganController.dispose();
    super.dispose();
  }

  void _generateCards() {
    final parsed = int.tryParse(_numController.text);
    if (parsed != null && parsed > 0) {
      setState(() {
        _numCards = parsed;
        _cards = List.generate(_numCards, (_) => BingoCard.generate(_rng));
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Por favor ingresa un número válido mayor que 0"),
        ),
      );
    }
  }

  Future<void> _pickImage() async {
    if (_isPickingImage) {
      return;
    }

    setState(() {
      _isPickingImage = true;
    });

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        setState(() {
          _logoImage = File(pickedFile.path);
        });
      }
    } finally {
      setState(() {
        _isPickingImage = false;
      });
    }
  }

  void _showCustomizeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Personalizar PDF"),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter dialogSetState) {
              return SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[
                    TextFormField(
                      controller: _sloganController,
                      decoration: InputDecoration(
                        labelText: "Texto",
                        hintText: "Ej. Lorem ipsum dolor sit amet",
                      ),
                    ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await _pickImage();
                              dialogSetState(() {});
                            },
                            icon: Icon(Icons.image),
                            label: Text(
                              _logoImage == null
                                  ? "Seleccionar Logo"
                                  : "Cambiar Logo",
                            ),
                          ),
                        ),
                        if (_logoImage != null) SizedBox(width: 15),
                        if (_logoImage != null)
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                dialogSetState(() {
                                  _logoImage = null; // Deselecciona la imagen
                                });
                              },
                              icon: Icon(Icons.delete_forever),
                              label: Text("Eliminar Logo"),
                            ),
                          ),
                      ],
                    ),
                    if (_logoImage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          "Logo seleccionado: ${_logoImage!.path.split('/').last}",
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Cancelar"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: Text("Guardar"),
              onPressed: () {
                setState(() {
                  _slogan = _sloganController.text;
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _exportPDF() async {
    final pdf = await PdfService.generateCards(
      _cards,
      slogan: _slogan,
      logoImage: _logoImage,
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Generador de Bingos')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Text('Número de cartones:'),
                SizedBox(width: 10),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: _numController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: ElevatedButton.icon(
                    onPressed: _generateCards,
                    icon: Icon(Icons.refresh),
                    label: Text('Generar'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8, right: 5),
                    child: ElevatedButton.icon(
                      onPressed: _exportPDF,
                      icon: Icon(Icons.picture_as_pdf),
                      label: Text('Guardar como PDF'),
                    ),
                  ),
                ),
                SizedBox(width: 2),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8, left: 5),
                    child: ElevatedButton.icon(
                      onPressed: _showCustomizeDialog,
                      icon: Icon(Icons.settings),
                      label: Text('Personalizar'),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _cards.length,
                itemBuilder: (context, index) {
                  return Transform.scale(
                    scale: _cardSize,
                    child: Card(
                      margin: EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Text(
                              'Cartón ${index + 1}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            BingoCardWidget(card: _cards[index]),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
