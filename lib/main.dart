import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
runApp(const EmoRobotApp());
}

class EmoRobotApp extends StatelessWidget {
const EmoRobotApp({super.key});

@override
Widget build(BuildContext context) {
return MaterialApp(
title: 'EMO AI Robot Control',
debugShowCheckedModeBanner: false,
theme: ThemeData.dark().copyWith(
scaffoldBackgroundColor: const Color(0xFF0D0D11),
primaryColor: Colors.cyanAccent,
),
home: const ModeSelectionScreen(),
);
}
}

// ==========================================
// 1. MODE SELECTION SCREEN (Project vs Remote)
// ==========================================
class ModeSelectionScreen extends StatelessWidget {
const ModeSelectionScreen({super.key});

@override
Widget build(BuildContext context) {
return Scaffold(
body: Center(
child: Padding(
padding: const EdgeInsets.all(24.0),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Icon(Icons.android, size: 80, color: Colors.cyanAccent),
const SizedBox(height: 16),
const Text(
'EMO AI ROBOT SYSTEM',
style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.cyanAccent),
),
const SizedBox(height: 8),
const Text('தேவையான மோடை தேர்ந்தெடுக்கவும்', style: TextStyle(color: Colors.grey)),
const SizedBox(height: 40),

// Project Phone Button
ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: Colors.cyanAccent,
foregroundColor: Colors.black,
minimumSize: const Size(double.infinity, 55),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
),
icon: const Icon(Icons.smart_toy),
label: const Text('PROJECT PHONE MODE (ரோபோவுக்குள் இருப்பது)', style: TextStyle(fontWeight: FontWeight.bold)),
onPressed: () {
Navigator.push(context, MaterialPageRoute(builder: (_) => const ProjectPhoneScreen()));
},
),
const SizedBox(height: 16),

// Remote Phone Button
OutlinedButton.icon(
style: OutlinedButton.styleFrom(
foregroundColor: Colors.cyanAccent,
side: const BorderSide(color: Colors.cyanAccent, width: 2),
minimumSize: const Size(double.infinity, 55),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
),
icon: const Icon(Icons.settings_remote),
label: const Text('REMOTE PHONE MODE (கையில் இருப்பது)', style: TextStyle(fontWeight: FontWeight.bold)),
onPressed: () {
Navigator.push(context, MaterialPageRoute(builder: (_) => const RemotePhoneScreen()));
},
),
],
),
),
),
);
}
}

// ==========================================
// 2. PROJECT PHONE SCREEN (EMO Robot Face & Logic)
// ==========================================
class ProjectPhoneScreen extends StatefulWidget {
const ProjectPhoneScreen({super.key});

@override
State<ProjectPhoneScreen> createState() => _ProjectPhoneScreenState();
}

class _ProjectPhoneScreenState extends State<ProjectPhoneScreen> {
String _eyeState = 'IDLE'; // IDLE, BLINK, ALERT, HAPPY, SLEEP
String _statusText = 'ஹே ஈமோ என்று கூப்பிடவும்...';
Timer? _sleepTimer;
bool _isScreenDim = false;

@override
void initState() {
super.initState();
_startAutoBlink();
_resetSleepTimer();
}

void _resetSleepTimer() {
_sleepTimer?.cancel();
setState(() => _isScreenDim = false);
_sleepTimer = Timer(const Duration(seconds: 30), () {
setState(() {
_isScreenDim = true;
_eyeState = 'SLEEP';
});
});
}

void _startAutoBlink() {
Timer.periodic(const Duration(seconds: 4), (timer) {
if (_eyeState == 'IDLE') {
setState(() => _eyeState = 'BLINK');
Future.delayed(const Duration(milliseconds: 300), () {
if (mounted && _eyeState == 'BLINK') {
setState(() => _eyeState = 'IDLE');
}
});
}
});
}

void _onVoiceWakeUp() {
_resetSleepTimer();
setState(() {
_eyeState = 'ALERT';
_statusText = 'ஈமோ: ம்... சொல்லுங்க!';
});

Future.delayed(const Duration(seconds: 3), () {
if (mounted) {
setState(() {
_eyeState = 'HAPPY';
_statusText = 'நான் ஒரு ஏஐ ஸ்மார்ட் ஹோம் அசிஸ்டென்ட்!';
});
}
});
}

@override
void dispose() {
_sleepTimer?.cancel();
super.dispose();
}

@override
Widget build(BuildContext context) {
return Scaffold(
body: GestureDetector(
onTap: _resetSleepTimer,
child: AnimatedOpacity(
duration: const Duration(milliseconds: 500),
opacity: _isScreenDim ? 0.2 : 1.0,
child: Stack(
children: [
Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
_buildEyeWidget(),
const SizedBox(width: 40),
_buildEyeWidget(),
],
),
const SizedBox(height: 50),
Text(
_statusText,
style: const TextStyle(color: Colors.cyanAccent, fontSize: 18, fontWeight: FontWeight.w500),
),
],
),
),

Positioned(
bottom: 30,
right: 30,
child: FloatingActionButton(
backgroundColor: Colors.cyanAccent,
child: const Icon(Icons.mic, color: Colors.black),
onPressed: () => _onVoiceWakeUp(),
),
),
],
),
),
),
);
}

Widget _buildEyeWidget() {
double height = 120;
double width = 90;
Color color = Colors.cyanAccent;

if (_eyeState == 'BLINK' || _eyeState == 'SLEEP') {
height = 10;
} else if (_eyeState == 'ALERT') {
height = 140;
width = 100;
color = Colors.yellowAccent;
} else if (_eyeState == 'HAPPY') {
height = 100;
color = Colors.greenAccent;
}

return AnimatedContainer(
duration: const Duration(milliseconds: 250),
width: width,
height: height,
decoration: BoxDecoration(
color: color,
borderRadius: BorderRadius.circular(45),
boxShadow: [
BoxShadow(color: color.withOpacity(0.6), blurRadius: 20, spreadRadius: 5),
],
),
);
}
}

// ==========================================
// 3. REMOTE PHONE SCREEN (Dashboard & Controller)
// ==========================================
class RemotePhoneScreen extends StatefulWidget {
const RemotePhoneScreen({super.key});

@override
State<RemotePhoneScreen> createState() => _RemotePhoneScreenState();
}

class _RemotePhoneScreenState extends State<RemotePhoneScreen> {
final List<bool> relayStates = List.generate(8, () => false);
final List<String> _relayNames = [
'ஹால் லைட்', 'ஃபேன்', 'டிவி', 'பெட்ரூம் லைட்',
'சமையலறை', 'ஏசி', 'அவுட்டோர்', 'நைட் லேம்ப்'
];
final List<String> _historyLogs = [];
String _esp32Ip = "192.168.4.1";

Future<void> _toggleRelay(int index) async {
setState(() {
_relayStates[index] = !_relayStates[index];
String status = _relayStates[index] ? 'ON' : 'OFF';
_historyLogs.insert(0, "status செய்யப்பட்டது - {DateTime.now().minute}");
});

try {
final url = Uri.parse('http://{index + 1}&state=${relayStates[index] ? 1 : 0}');
await http.get(url).timeout(const Duration(seconds: 2));
} catch () {}
}

void _showEditNameDialog(int index) {
TextEditingController controller = TextEditingController(text: _relayNames[index]);
showDialog(
context: context,
builder: (ctx) => AlertDialog(
title: const Text('சுவிட்ச் பெயரை மாற்று'),
content: TextField(controller: controller),
actions: [
TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
ElevatedButton(
onPressed: () {
setState(() => _relayNames[index] = controller.text);
Navigator.pop(ctx);
},
child: const Text('சேமி'),
)
],
),
);
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
backgroundColor: const Color(0xFF16161E),
title: Row(
children: [
Container(width: 14, height: 14, decoration: BoxDecoration(color: Colors.cyanAccent, borderRadius: BorderRadius.circular(4))),
const SizedBox(width: 4),
Container(width: 14, height: 14, decoration: BoxDecoration(color: Colors.cyanAccent, borderRadius: BorderRadius.circular(4))),
const SizedBox(width: 10),
const Text('EMO Remote Control'),
],
),
actions: [
IconButton(icon: const Icon(Icons.history), onPressed: () => _showHistoryModal()),
IconButton(icon: const Icon(Icons.settings), onPressed: () => _showIpSettingsDialog()),
],
),
body: Column(
children: [
Container(
padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
color: const Color(0xFF1F1F2E),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceAround,
children: [
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
icon: const Icon(Icons.mic, color: Colors.white),
label: const Text('2-Way Audio Intercom', style: TextStyle(color: Colors.white)),
onPressed: () {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('டு-வே ஆடியோ இணைப்பு ஆன் செய்யப்பட்டது!')),
);
},
),
IconButton(
icon: const Icon(Icons.camera_alt, color: Colors.cyanAccent, size: 28),
onPressed: () {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('ஈமோ கேமரா படம் எடுத்துக்கொண்டது!')),
);
},
),
],
),
),
const SizedBox(height: 10),
Expanded(
child: GridView.builder(
padding: const EdgeInsets.all(12),
gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
crossAxisCount: 2,
childAspectRatio: 1.4,
crossAxisSpacing: 10,
mainAxisSpacing: 10,
),
itemCount: 8,
itemBuilder: (context, index) {
bool isOn = _relayStates[index];
return GestureDetector(
onLongPress: () => _showEditNameDialog(index),
child: AnimatedContainer(
duration: const Duration(milliseconds: 200),
decoration: BoxDecoration(
color: isOn ? Colors.cyanAccent.withOpacity(0.15) : const Color(0xFF1E1E28),
borderRadius: BorderRadius.circular(15),
border: Border.all(color: isOn ? Colors.cyanAccent : Colors.grey.shade800, width: 2),
),
padding: const EdgeInsets.all(12),
child: Column(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Icon(Icons.power_settings_new, color: isOn ? Colors.cyanAccent : Colors.grey),
Switch(value: isOn, activeColor: Colors.cyanAccent, onChanged: (_) => _toggleRelay(index)),
],
),
Text(
_relayNames[index],
style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isOn ? Colors.white : Colors.grey),
),
],
),
),
);
},
),
),
],
),
);
}

void _showHistoryModal() {
showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF16161E),
builder: (ctx) => Padding(
padding: const EdgeInsets.all(16.0),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text('சுவிட்ச் ஹிஸ்டரி லாக் (History)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
const SizedBox(height: 10),
Expanded(
child: _historyLogs.isEmpty
? const Center(child: Text('ஹிஸ்டரி எதுவும் இல்லை', style: TextStyle(color: Colors.grey)))
: ListView.builder(
itemCount: _historyLogs.length,
itemBuilder: (c, i) => ListTile(
leading: const Icon(Icons.check_circle_outline, color: Colors.cyanAccent),
title: Text(_historyLogs[i]),
),
),
),
],
),
),
);
}

void _showIpSettingsDialog() {
TextEditingController controller = TextEditingController(text: _esp32Ip);
showDialog(
context: context,
builder: (ctx) => AlertDialog(
title: const Text('ESP32 / Project Phone IP அட்ரஸ்'),
content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'IP Address')),
actions: [
ElevatedButton(
onPressed: () {
setState(() => _esp32Ip = controller.text);
Navigator.pop(ctx);
},
child: const Text('சேமி'),
)
],
),
);
}
}
