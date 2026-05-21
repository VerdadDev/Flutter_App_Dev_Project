import 'package:flutter/material.dart';

/// Static informational page describing the app and its feature set.
///
/// No state management needed — content is hardcoded. Reached from the
/// settings or navigation drawer.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("About")),

      body: Padding(
        padding: EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              "StudyList",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 20),

            Text(
              "StudyList is a student productivity "
              "application built using Flutter "
              "and Provider state management.",
            ),

            SizedBox(height: 20),

            Text("Features:", style: TextStyle(fontWeight: FontWeight.bold)),

            SizedBox(height: 10),

            // Feature bullet list
            Text("• Weekly task planner"),
            Text("• Repeat schedules"),
            Text("• Assignments tracking"),
            Text("• Productivity dashboard"),
            Text("• Dark mode support"),
            Text("• Category management"),

            SizedBox(height: 30),

            Text("Version 1.0.0", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
