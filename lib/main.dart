import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

// --- Global Initialization ---
late List<CameraDescription> cameras;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('app_box');
  cameras = await availableCameras();
  runApp(const MedicalApp());
}

class MedicalApp extends StatelessWidget {
  const MedicalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
        colorSchemeSeed: const Color(0xFF4D79FF),
      ),
      home: const DashboardScreen(),
    );
  }
}

// --- Widgets: GlassCard ---
class GlassCard extends StatelessWidget {
  final Widget child;
  const GlassCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white.withOpacity(0.7),
            child: child,
          ),
        ),
      ),
    );
  }
}

// --- Screen 1: Dashboard ---
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Hello, Kristen!", style: TextStyle(color: Colors.grey, fontSize: 16)),
                      Text("Medical System", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                    ],
                  ),
                  CircleAvatar(radius: 25, backgroundColor: Color(0xFF4D79FF), child: Icon(Icons.person, color: Colors.white)),
                ],
              ),
              const SizedBox(height: 25),

              // Extreme Feature: Health Chart
              const Text("Heart Rate Analysis", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 10),
              Container(
                height: 180,
                padding: const EdgeInsets.only(top: 20, right: 20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [const FlSpot(0, 3), const FlSpot(2, 5), const FlSpot(4, 4), const FlSpot(6, 8), const FlSpot(8, 6)],
                        isCurved: true,
                        color: const Color(0xFF4D79FF),
                        barWidth: 4,
                        belowBarData: BarAreaData(show: true, color: const Color(0xFF4D79FF).withOpacity(0.1)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // Services Grid
              const Text("Extreme Services", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 15),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  _serviceItem(context, "BMI Calc", Icons.calculate, Colors.blue, const BmiScreen()),
                  _serviceItem(context, "AI Symptom", Icons.psychology, Colors.orange, const SymptomScreen()),
                  _serviceItem(context, "Scanner", Icons.document_scanner, Colors.green, const ScannerScreen()),
                  _serviceItem(context, "History", Icons.history, Colors.purple, null),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Doctor Chat'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _serviceItem(BuildContext context, String title, IconData icon, Color color, Widget? page) {
    return InkWell(
      onTap: () => page != null ? Navigator.push(context, MaterialPageRoute(builder: (context) => page)) : null,
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)]),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// --- Screen 2: BMI Calculator (With Hive) ---
class BmiScreen extends StatefulWidget {
  const BmiScreen({super.key});
  @override
  State<BmiScreen> createState() => _BmiScreenState();
}

class _BmiScreenState extends State<BmiScreen> {
  final hCtrl = TextEditingController();
  final wCtrl = TextEditingController();
  String result = "0.0";

  void _calculate() {
    double h = double.parse(hCtrl.text) / 100;
    double w = double.parse(wCtrl.text);
    double bmi = w / (h * h);
    setState(() => result = bmi.toStringAsFixed(1));
    Hive.box('app_box').put('last_bmi', result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("BMI Calculator")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GlassCard(
              child: Column(
                children: [
                  TextField(controller: hCtrl, decoration: const InputDecoration(labelText: "Height (cm)"), keyboardType: TextInputType.number),
                  TextField(controller: wCtrl, decoration: const InputDecoration(labelText: "Weight (kg)"), keyboardType: TextInputType.number),
                  const SizedBox(height: 20),
                  ElevatedButton(onPressed: _calculate, style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)), child: const Text("Calculate BMI")),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text("Result: $result", style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFF4D79FF))),
          ],
        ),
      ),
    );
  }
}

// --- Screen 3: AI Symptom Checker ---
class SymptomScreen extends StatefulWidget {
  const SymptomScreen({super.key});
  @override
  State<SymptomScreen> createState() => _SymptomScreenState();
}

class _SymptomScreenState extends State<SymptomScreen> {
  final ctrl = TextEditingController();
  String advice = "Enter symptoms to get AI suggestion";

  void _check() {
    String input = ctrl.text.toLowerCase();
    setState(() {
      if (input.contains("fever")) advice = "Suggestion: Consult a General Physician.";
      else if (input.contains("eye")) advice = "Suggestion: Consult an Ophthalmologist.";
      else advice = "Suggestion: Visit a General Clinic for checkup.";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI Symptom Checker")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: ctrl, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: "e.g. I have fever and headache")),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _check, child: const Text("Check Symptoms")),
            const SizedBox(height: 40),
            GlassCard(child: Text(advice, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500))),
          ],
        ),
      ),
    );
  }
}

// --- Screen 4: ML Kit Scanner ---
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});
  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CameraController? _controller;
  final _textRecognizer = TextRecognizer();

  @override
  void initState() {
    super.initState();
    if (cameras.isNotEmpty) {
      _controller = CameraController(cameras[0], ResolutionPreset.high);
      _controller!.initialize().then((_) => setState(() {}));
    }
  }

  Future<void> _scanText() async {
    if (_controller == null) return;
    final image = await _controller!.takePicture();
    final inputImage = InputImage.fromFilePath(image.path);
    final recognizedText = await _textRecognizer.processImage(inputImage);

    showModalBottomSheet(
      context: context,
      builder: (c) => Container(padding: const EdgeInsets.all(20), child: SingleChildScrollView(child: Text(recognizedText.text))),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      body: Stack(
        children: [
          CameraPreview(_controller!),
          Positioned(bottom: 50, left: 100, right: 100, child: FloatingActionButton.extended(onPressed: _scanText, label: const Text("Scan Prescription"), icon: const Icon(Icons.camera))),
        ],
      ),
    );
  }
}