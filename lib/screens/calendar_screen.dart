import 'package:flutter/material.dart';

class CalendarScreen extends StatelessWidget { // make this stateful eventually
  const CalendarScreen({super.key});

  @override
Widget build(BuildContext context) {

//code for determining the calendar structure for a given month
DateTime today = DateTime.now(); // gets the current time
DateTime month = DateTime(today.year, today.month, 1); // sets the starting point of the month

// converts the month number to a string for a dynamic header
String monthName = '';
if (month.month == 1){
monthName = 'January';
}
if (month.month == 2){
monthName = 'February';
}
if (month.month == 3){
monthName = 'March';
}
if (month.month == 4){
monthName = 'April';
}
if (month.month == 5){
monthName = 'May';
}
if (month.month == 6){
monthName = 'June';
}
if (month.month == 7){
monthName = 'July';
}
if (month.month == 8){
monthName = 'August';
}
if (month.month == 9){
monthName = 'September';
}
if (month.month == 10){
monthName = 'October';
}
if (month.month == 11){
monthName = 'November';
}
if (month.month == 12){
monthName = 'December';
}

int startingWeekday = month.weekday; // creates the appropriate number of empty cells on the calendar of a given month

int daysInMonth = DateTime(month.year, month.month + 1, 0).day; // determines the number of days for a given month

    return Scaffold(
      // 1. Assign the AppBar to the Scaffold
      appBar: AppBar(
        title: const Text('My Calendar:'),
        backgroundColor: const Color.fromARGB(255, 138, 154, 134),
        centerTitle: true,
      ),

      body: Center(
        child: Column (children: [

      SizedBox(height: 30),

        Text(
  '$monthName, ${month.year}',
  style: TextStyle(
    fontSize: 24,
  ),
),

          Divider(
  color: Color.fromARGB(255, 0, 0, 0),     // Color of the line
  thickness: 1.0,         // Thickness of the line
  height: 20.0,           // Total space occupied by the widget (line + padding)
  indent: 10.0,           // Empty space before the line (left side)
  endIndent: 10.0,        // Empty space after the line (right side)
),

Row(
  children: [
    Expanded(
      child: Center(child: Text('Sun')),
    ),
    Expanded(
      child: Center(child: Text('Mon')),
    ),
    Expanded(
      child: Center(child: Text('Tue')),
    ),
    Expanded(
      child: Center(child: Text('Wed')),
    ),
    Expanded(
      child: Center(child: Text('Thu')),
    ),
    Expanded(
      child: Center(child: Text('Fri')),
    ),
    Expanded(
      child: Center(child: Text('Sat')),
    ),
  ],
),

      Divider(
       color: Color.fromARGB(255, 0, 0, 0),     // Color of the line
       thickness: 1.0,         // Thickness of the line
       height: 20.0,           // Total space occupied by the widget (line + padding)
        indent: 10.0,           // Empty space before the line (left side)
        endIndent: 10.0,        // Empty space after the line (right side)
),

// grid for the days of the month
Expanded(
  child: GridView.builder(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 7,
    ),
    itemCount: startingWeekday + daysInMonth, // calculates the number of cells of a given month (including the empty ones at the beginning)
    itemBuilder: (context, index) {

      // Empty spaces before the first day
      if (index < startingWeekday) {
        return const SizedBox();
      }

      // Actual calendar date
      int day = index - startingWeekday + 1;

    bool isToday = 
    day == today.day &&
    month.month == today.month && // Highlight the current day
    month.year == today.year;

      return Center(
  child: Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: isToday
          ? const Color.fromARGB(255, 138, 154, 134)
          : Colors.transparent,
      shape: BoxShape.circle,
    ),
    child: Text(
      '$day',
      style: TextStyle(
        color: isToday ? Colors.white : Colors.black,
      ),
    ),
  ),
);
    },
  ),
),
        ],
        )
      ),
    );
  }
}