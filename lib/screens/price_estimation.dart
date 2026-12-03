import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class PriceEstimationScreen extends StatefulWidget {
  const PriceEstimationScreen({super.key});

  @override
  PriceEstimationScreenState createState() => PriceEstimationScreenState();
}

class PriceEstimationScreenState extends State<PriceEstimationScreen> {
  // Never commit a key. Pass it with --dart-define=SCRAPINGDOG_KEY=...
  final String apiKey = const String.fromEnvironment('SCRAPINGDOG_KEY');
  XFile? _image;
  String? _estimatedPrice;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _image = image;
      });
      await _searchWithGoogleLens(image);
    }
  }

  Future<void> _searchWithGoogleLens(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      final url = Uri.parse("https://api.scrapingdog.com/google_lens?api_key=$apiKey");
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"image": base64Image}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["results"].isNotEmpty) {
          setState(() {
            _estimatedPrice = "Estimated Price: ${data["results"][0]["title"]}";
          });
        } else {
          setState(() {
            _estimatedPrice = "Price not found";
          });
        }
      } else {
        setState(() {
          _estimatedPrice = "Failed to fetch price";
        });
      }
    } catch (e) {
      setState(() {
        _estimatedPrice = "Error estimating price: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Price Estimation")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _image == null
              ? const Text("No image selected.")
              : Image.file(File(_image!.path), height: 200),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _pickImage,
            child: const Text("Upload Photo"),
          ),
          const SizedBox(height: 20),
          _estimatedPrice == null
              ? const Text("Waiting for estimation...")
              : Text(_estimatedPrice!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
