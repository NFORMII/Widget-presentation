import 'dart:convert'; 
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; 

class CalendarScreen extends StatefulWidget {
  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  //this block is in charcge of displaying the now time when youjust oen your calendar
  DateTime _selectedDate = DateTime.now();
  String _eventName = '';//user's textr

  //when you set a list of events on a particular date and it links them
  Map<DateTime, List<String>> _events = {};
  bool _isExpanded = true;

  @override
  void initState() {
    super.initState();
    _loadEvents(); // this part helps load saved events when app starts
  }

  // this is the local storage block it stored with the help of the shared preferencwesLoad events from local storage
  Future<void> _loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final String? storedEvents = prefs.getString('saved_events');

    if (storedEvents != null) {
      final decoded = jsonDecode(storedEvents) as Map<String, dynamic>;

      setState(() {
        _events = decoded.map((key, value) {
          final date = DateTime.parse(key);
          final list = List<String>.from(value);
          return MapEntry(date, list);
        });
      });
    }
  }

  // Saves my events to local storage
  Future<void> _saveEvents() async {
    final prefs = await SharedPreferences.getInstance();

    final Map<String, dynamic> stringifiedMap = _events.map((key, value) {
      return MapEntry(key.toIso8601String(), value);
    });

    await prefs.setString('saved_events', jsonEncode(stringifiedMap));
  }

  void _addEvent() async {
    if (_eventName.trim().isEmpty) return;

    final date = DateUtils.dateOnly(_selectedDate);

    setState(() {
      if (_events.containsKey(date)) {
        _events[date]!.add(_eventName);
      } else {
        _events[date] = [_eventName];
      }
      _eventName = '';
      _isExpanded = true;
    });

    await _saveEvents(); 
//this is for the pop up message
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text("Event Added successfully!", style: TextStyle(color: Colors.purple)),
        content: Text(
          "‘${_events[date]!.last}’ was added for ${date.toLocal().toString().split(' ')[0]}",
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            child: Text("DONE"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }


//list  special events for the day
  List<String> _getEventsForDate(DateTime date) {
    return _events[DateUtils.dateOnly(date)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final eventsForSelectedDate = _getEventsForDate(_selectedDate);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE91E63), Color(0xFF9C27B0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  const Text(
                    "Schedule an Event ",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Cupertino Date Picker
                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    
                    //AREA OF FOCUS WHERE MY CUPERTINO WIDGETS ARE
                    child: CupertinoDatePicker(
                      backgroundColor: Colors.transparent,
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: _selectedDate,
                      minimumYear: 2020,
                      maximumYear: 2030,
                      //everytime you scroll the time/date changes
                      onDateTimeChanged: (DateTime newDate) {
                        setState(() {
                          _selectedDate = newDate;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                  Text(
                    "Selected: ${_selectedDate.toLocal().toString().split(' ')[0]}",
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),

                  const SizedBox(height: 20),

                  // Event Input
                  TextField(
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: "(just add the event you dont have a choice)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onChanged: (val) => _eventName = val,
                  ),

                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 14),
                    ),
                    onPressed: _addEvent,
                    child: const Text(
                      "Save Your Event",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),

                  const SizedBox(height: 20),

                
                  if (eventsForSelectedDate.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          // Header (tappable)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16)),
                                color: Colors.white.withOpacity(0.3),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Events on ${_selectedDate.toLocal().toString().split(' ')[0]}",
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Icon(
                                    _isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          AnimatedCrossFade(
                            firstChild: Container(),
                            secondChild: Column(
                              children: eventsForSelectedDate.map((event) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 6, horizontal: 16),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.event,
                                          color: Colors.white70, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          event,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            crossFadeState: _isExpanded
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            duration: const Duration(milliseconds: 300),
                          ),
                        ],
                      ),
                    )
                  else
                    const Text(
                      "No events yet for this day yet",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
