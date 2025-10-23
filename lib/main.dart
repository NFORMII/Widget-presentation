// main hols the app entry point, the bottomnavbar, and  the annimation
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/alarm_screen.dart';
import 'screens/countdown_screen.dart';

void main() => runApp(WakeUpBuddyApp());

class WakeUpBuddyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "The cupertino Family😁",
      theme: ThemeData(
        colorSchemeSeed: Color(0xFFE91E63),
        useMaterial3: true,
      ),
      home: MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      OverviewScreen(
        onGetStarted: () {
          setState(() {
            _selectedIndex = 1;
          });
        },
      ),
      CalendarScreen(),
      AlarmScreen(),
      CountdownAlarmScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // this is the annimation section for the fade in fade out screen transitions
      body: AnimatedSwitcher(
        duration: Duration(milliseconds: 600),
        transitionBuilder: (Widget child, Animation<double> animation) {
          
          final offsetAnimation =
              Tween<Offset>(begin: Offset(0.1, 0.05), end: Offset.zero)
                  .animate(animation);
          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        backgroundColor: Colors.purple,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today), label: "Calendar"),
          BottomNavigationBarItem(icon: Icon(Icons.alarm), label: "Alarm"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Timer"),
        ],
      ),
    );
  }
}

