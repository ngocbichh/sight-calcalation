import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: SightCalculationPage());
  }
}

class SightCalculationPage extends StatefulWidget {
  @override
  _SightCalculationPageState createState() => _SightCalculationPageState();
}

class _SightCalculationPageState extends State<SightCalculationPage> {
  final TextEditingController _speedController = TextEditingController();
  final TextEditingController _distanceController = TextEditingController();
  final TextEditingController _zoomController = TextEditingController();
  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;
  bool _isListening = false;
  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _flutterTts = FlutterTts();
  }

  void _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() {
        _isListening = true;
      });
      _speech.listen(
        onResult: (result) {
          setState(() {
            String resultText = result.recognizedWords;
            if (resultText.contains("tốc độ")) {
              _speedController.text = resultText.split("tốc độ")[1].trim();
            } else if (resultText.contains("cự ly")) {
              _distanceController.text = resultText.split("cự ly")[1].trim();
            } else if (resultText.contains("thân thu nhỏ")) {
              _zoomController.text = resultText.split("thân thu nhỏ")[1].trim();
            }
          });
        },
      );
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
    });
  }

  void _calculateSightHole() {
    double speed = double.parse(_speedController.text);
    double distance = double.parse(_distanceController.text);
    double zoom = double.parse(_zoomController.text);
    double result = (speed * distance) / (zoom * 1000);
    _flutterTts.speak("Lỗ ngắm tính được là ${result.toStringAsFixed(2)}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Tính Lỗ Ngắm")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _speedController,
              decoration: InputDecoration(labelText: "Tốc độ (m/s)"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _distanceController,
              decoration: InputDecoration(labelText: "Cự ly (m)"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _zoomController,
              decoration: InputDecoration(labelText: "Thân thu nhỏ"),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _startListening,
                  child: Text(_isListening ? "Ngừng lắng nghe" : "Lắng nghe"),
                ),
                SizedBox(width: 20),
                ElevatedButton(
                  onPressed: _calculateSightHole,
                  child: Text("Tính Lỗ Ngắm"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
