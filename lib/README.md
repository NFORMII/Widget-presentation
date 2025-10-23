# the cupertino date and time picker 
**Your stylish iOS-inspired Flutter alarm and event scheduler.

this is is a Flutter application that beautifully blends Material and Cupertino design principles.  
It lets users set alarms, schedule daily events, and view summaries — all inside a smooth, gradient-themed interface.



Features

- **home screen  
  A welcoming interface that introduces the app and guides users to get started.

- **Cupertino Date Picker (iOS-style): 
  Scroll wheel date picker built with `CupertinoDatePicker`, used for selecting event dates.  
  > *File: `calendar_screen.dart`

- **Material Event Management:
  Add, view, and store multiple events for each date.  
  > *Data persists using `shared_preferences`.

- **Alarm Screen: 
  iOS-style alarm setter using `CupertinoDatePickerMode.dateAndTime`.  
  A fun “Alarm Set” popup appears with random motivational quotes.  
  > *File: `alarm_screen.dart`

- **the countdown screen  
  Displays a simple stop watch view, where you can set your time and a limit as well.  
  it uses the cupertinotime picker widget
  > *File: `countdown_screen.dart`

- **Bottom Navigation Bar: 
  Seamlessly switch between Overview, Calendar, Alarm, and  countdownscreens.  
  > *File: `main.dart`

---

The app’s look and feel are a blend of:

- **Material Design; for structure (`Scaffold`, `ElevatedButton`, `BottomNavigationBar`)  
- **Cupertino Design; for interactivity (`CupertinoDatePicker`)  
- **Gradient Backgrounds; pink-to-purple theme across screens  
- **Friendly Emojis & Dialogs; makes the UX fun and relatable

---

lib/
│
├── main.dart # Entry point app navigation and theme
│
└── screens/
├── overview_screen.dart 
├── calendar_screen.dart 
├── alarm_screen.dart 
└── summary_screen.dart 

