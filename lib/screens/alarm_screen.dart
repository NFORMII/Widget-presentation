import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  _AlarmScreenState createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  DateTime _selectedAlarmDateTime = DateTime.now();
  List<String> _savedAlarms = []; 

  final List<String> alarmQuotes = [
  
    "Your dreams won’t chase themselves! 💫",
  ];


  @override
  void initState() {
    super.initState();
    _loadSavedAlarms();
  }

 
  Future<void> _loadSavedAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? storedAlarms = prefs.getStringList('saved_alarms');

    if (storedAlarms != null) {
      setState(() {
        _savedAlarms = storedAlarms;
      });
    }
  }

  Future<void> _saveAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('saved_alarms', _savedAlarms);
  }

  
  void _addAlarm() async {
    final alarmText =
        "${_selectedAlarmDateTime.toLocal().toString().substring(0, 16)}"; // like the 2025-10-22 08:30

    setState(() {
      _savedAlarms.add(alarmText);
    });

    await _saveAlarms();
    _showAlarmPopup();
  }

  void _showAlarmPopup() {
    String quote = (alarmQuotes..shuffle()).first;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text("⏰ Alarm Saved!",
            style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold)),
        content: Text(
          "Alarm set for:\n$_selectedAlarmDateTime\n\n$quote",
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            child: Text("Done"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF9C27B0), Color(0xFFE91E63)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              Text("Set Alarm ",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Container(
                height: 250,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CupertinoDatePicker(
                  backgroundColor: Colors.transparent,
                  mode: CupertinoDatePickerMode.dateAndTime,
                  initialDateTime: _selectedAlarmDateTime,
                  onDateTimeChanged: (newDateTime) {
                    setState(() {
                      _selectedAlarmDateTime = newDateTime;
                    });
                  },
                ),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                ),
                child: const Text("Save Alarm ",
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                onPressed: _addAlarm,
              ),
              const SizedBox(height: 25),

              // where the alarms are saved
              Expanded(
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _savedAlarms.isEmpty
                      ? const Center(
                          child: Text("No alarms yet 😴",
                              style: TextStyle(color: Colors.white70)),
                        )
                      : ListView.builder(
                          itemCount: _savedAlarms.length,
                          itemBuilder: (context, index) {
                            final alarm = _savedAlarms[index];
                            return Card(
                              color: Colors.white.withOpacity(0.2),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                leading: const Icon(Icons.alarm,
                                    color: Colors.pinkAccent),
                                title: Text(alarm,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.white70),
                                  onPressed: () async {
                                    setState(() {
                                      _savedAlarms.removeAt(index);
                                    });
                                    await _saveAlarms();
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
