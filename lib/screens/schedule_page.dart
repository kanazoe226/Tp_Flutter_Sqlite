import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/course.dart';
import '../models/schedule.dart';
import 'courses_page.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(screenHeight * 0.1),
        child: AppBar(
          backgroundColor: Theme.of(context).primaryColorLight, // Couleur cohérente avec CoursesPage et CourseDetailsPage
          flexibleSpace: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/images/logo.png',
                height: screenHeight * 0.1,
                width: screenHeight * 0.18,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.school,
                  size: screenHeight * 0.1,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              tooltip: 'Se déconnecter',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Déconnexion'),
                    content: const Text('Voulez-vous vraiment vous déconnecter ?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Non'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/login',
                                (route) => false,
                          );
                        },
                        child: const Text('Oui'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
          elevation: 0,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Mon emploi du temps',
                  style: TextStyle(
                    fontSize: screenWidth * 0.07,
                    fontWeight: FontWeight.bold,
                  ),
                  semanticsLabel: 'Mon emploi du temps',
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  'Tous les créneaux horaires',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: Colors.grey,
                  ),
                  semanticsLabel: 'Tous les créneaux horaires',
                ),
                SizedBox(height: screenHeight * 0.02),
                CoursesPage.staticCourses.isEmpty
                    ? const Center(
                  child: Text(
                    'Aucun cours disponible',
                    semanticsLabel: 'Aucun cours disponible',
                  ),
                )
                    : Column(
                  children: CoursesPage.staticCourses.map((course) {
                    final schedules = CoursesPage.staticSchedules[course.id] ?? [];
                    return Padding(
                      padding: EdgeInsets.only(bottom: screenHeight * 0.02),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.name,
                            style: TextStyle(
                              fontSize: screenWidth * 0.045,
                              fontWeight: FontWeight.bold,
                            ),
                            semanticsLabel: 'Cours: ${course.name}',
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          schedules.isEmpty
                              ? const Center(
                            child: Text(
                              'Aucun créneau horaire disponible',
                              semanticsLabel: 'Aucun créneau horaire disponible',
                            ),
                          )
                              : Table(
                            border: TableBorder.all(color: Colors.grey.shade300),
                            columnWidths: const {0: FlexColumnWidth()},
                            children: schedules.asMap().entries.map((entry) {
                              final index = entry.key;
                              final scheduleMap = entry.value;
                              String formattedDate;
                              try {
                                final parsedDate = DateTime.parse(scheduleMap['date']!);
                                formattedDate = DateFormat('EEEE, d MMMM yyyy', 'fr_FR').format(parsedDate);
                              } catch (e) {
                                formattedDate = scheduleMap['date']!;
                              }
                              return TableRow(
                                decoration: BoxDecoration(
                                  color: index % 2 == 0
                                      ? const Color(0xFFCE93D8)
                                      : index % 4 == 1
                                      ? Colors.grey.shade50
                                      : Colors.white,
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      '$formattedDate (${scheduleMap['time']}) - ${scheduleMap['room']}',
                                      style: TextStyle(fontSize: screenWidth * 0.04),
                                      semanticsLabel:
                                      '$formattedDate, de ${scheduleMap['time']}, ${scheduleMap['room']}',
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          width: double.infinity,
          color: Colors.black,
          padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
          child: Text(
            'auben@2025',
            style: TextStyle(
              color: Colors.white,
              fontSize: screenWidth * 0.035,
            ),
            textAlign: TextAlign.center,
            semanticsLabel: 'auben@2025',
          ),
        ),
      ),
    );
  }
}