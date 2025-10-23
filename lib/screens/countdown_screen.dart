import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class CountdownAlarmScreen extends StatefulWidget {
  const CountdownAlarmScreen({super.key});

  @override
  _CountdownAlarmScreenState createState() => _CountdownAlarmScreenState();
}

class _CountdownAlarmScreenState extends State<CountdownAlarmScreen> {
  Duration _selectedDuration = const Duration(minutes: 1);
  Duration _remainingTime = Duration.zero;
  bool _isCountingDown = false;
  Timer? _timer;
  List<String> _savedCountdowns = [];

  final List<String> alarmQuotes = [
    "Time’s up! wrap it up",
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedCountdowns();
  }

  Future<void> _loadSavedCountdowns() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? stored = prefs.getStringList('saved_countdowns');
    if (stored != null) {
      setState(() {
        _savedCountdowns = stored;
      });
    }
  }

  Future<void> _saveCountdowns() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('saved_countdowns', _savedCountdowns);
  }

  void _startCountdown() {
    if (_isCountingDown) return; // this prevents multiple timer to be running at thesame times

    setState(() {
      _remainingTime = _selectedDuration;
      _isCountingDown = true;
    });

    final endTime = DateTime.now().add(_selectedDuration);
    final countdownText =
        "Countdown started for ${_selectedDuration.inMinutes} min(s), ends at ${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}";

    setState(() {
      _savedCountdowns.add(countdownText);
    });
    _saveCountdowns();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds <= 1) {
        timer.cancel();
        _isCountingDown = false;
        _remainingTime = Duration.zero;
        _showTimeUpPopup();
      } else {
        setState(() {
          _remainingTime -= const Duration(seconds: 1);
        });
      }
    });
  }

  void _stopCountdown() {
    _timer?.cancel();
    setState(() {
      _isCountingDown = false;
    });
  }

  void _showTimeUpPopup() {
    String quote = (alarmQuotes..shuffle()).first;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          "🚨 Time’s Up!",
          style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold),
        ),
        content: Text(
          quote,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            child: const Text("Got it"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
              const Text(
                "⏳ Countdown Timer",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Cupertino Timer Picker
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),


                //MAIN FOCUS AREA 
                child: CupertinoTimerPicker(
                  mode: CupertinoTimerPickerMode.hm,
                  backgroundColor: Colors.transparent,
                  initialTimerDuration: _selectedDuration,
                  onTimerDurationChanged: (Duration newDuration) {
                    setState(() {
                      _selectedDuration = newDuration;
                    });
                  },
                ),
              ),
              const SizedBox(height: 25),

              // Live countdown display
              Text(
                _isCountingDown
                    ? _formatDuration(_remainingTime)
                    : "00:00:00",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 14),
                    ),
                    onPressed: _startCountdown,
                    child: const Text("Start",
                        style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white24,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 14),
                    ),
                    onPressed: _stopCountdown,
                    child: const Text("Stop",
                        style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // Saved Countdowns
              Expanded(
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _savedCountdowns.isEmpty
                      ? const Center(
                          child: Text("No countdowns yet make one",
                              style: TextStyle(color: Colors.white70)),
                        )
                      : ListView.builder(
                          itemCount: _savedCountdowns.length,
                          itemBuilder: (context, index) {
                            final countdown = _savedCountdowns[index];
                            return Card(
                              color: Colors.white.withOpacity(0.2),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                leading: const Icon(Icons.timer,
                                    color: Colors.pinkAccent),
                                title: Text(
                                  countdown,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.white70),
                                  onPressed: () async {
                                    setState(() {
                                      _savedCountdowns.removeAt(index);
                                    });
                                    await _saveCountdowns();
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

