import 'package:flutter/material.dart';
import '../models/course.dart';

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  // Structure pour les créneaux horaires statiques
  static final Map<int, List<Map<String, String>>> staticSchedules = {
    1: [
      {'day': 'Lundi', 'date': '2025-10-13', 'time': '18H-21H', 'room': 'Salle 21B Annexe'},
      {'day': 'Mardi', 'date': '2025-10-14', 'time': '18H-21H', 'room': 'Salle 21B Annexe'},
      {'day': 'Mercredi', 'date': '2025-10-15', 'time': '18H-21H', 'room': 'Salle 21B Annexe'},
      {'day': 'Jeudi', 'date': '2025-10-16', 'time': '18H-21H', 'room': 'Salle 21B Annexe'},
      {'day': 'Vendredi', 'date': '2025-10-17', 'time': '18H-21H', 'room': 'Salle 21B Annexe'},
      {'day': 'Lundi', 'date': '2025-10-20', 'time': '18H-21H', 'room': 'Salle 21B Annexe'},
    ],
    2: [
      {'day': 'Lundi', 'date': '2025-10-13', 'time': '18H-21H', 'room': 'Salle 15'},
      {'day': 'Jeudi', 'date': '2025-10-16', 'time': '18H-21H', 'room': 'Salle 15'},
      {'day': 'Vendredi', 'date': '2025-10-17', 'time': '18H-21H', 'room': 'Salle 15'},
      {'day': 'Mardi', 'date': '2025-10-14', 'time': '18H-21H', 'room': 'Salle 15'},
      {'day': 'Mercredi', 'date': '2025-10-15', 'time': '18H-21H', 'room': 'Salle 15'},
    ],
    3: [
      {'day': 'Mardi', 'date': '2025-10-14', 'time': '15H-18H', 'room': 'Salle 15'},
      {'day': 'Mercredi', 'date': '2025-10-15', 'time': '15H-18H', 'room': 'Salle 15'},
      {'day': 'Jeudi', 'date': '2025-10-16', 'time': '15H-18H', 'room': 'Salle 25b Annexe'},
      {'day': 'Vendredi', 'date': '2025-10-17', 'time': '15H-18H', 'room': 'Salle 25b Annexe'},
      {'day': 'Lundi', 'date': '2025-10-20', 'time': '15H-18H', 'room': 'Salle Tour du Savoir'},
    ],
  };

  // Liste statique de cours avec email et phone
  static final List<Course> staticCourses = [
    Course(
      id: 1,
      name: 'Programmation Web',
      description: 'Cours de programmation d\'une application web avec Spring boot',
      teacherId: 1,
      teacherFirstName: 'TRAORE',
      teacherLastName: 'SALIFOU',
      teacherEmail: 'traore.salifou@example.com',
      teacherPhone: '76090909',
    ),
    Course(
      id: 2,
      name: 'Entrepot de données',
      description: 'Structure des data wherehouse',
      teacherId: 2,
      teacherFirstName: 'OUEDRAOGO',
      teacherLastName: 'Marie',
      teacherEmail: 'ouedraogo.marie@example.com',
      teacherPhone: '58080808',
    ),
    Course(
      id: 3,
      name: 'Texte mining',
      description: 'Analyse et préparation de données',
      teacherId: 3,
      teacherFirstName: 'SAWADOGO',
      teacherLastName: 'Martin',
      teacherEmail: 'sawadogo.martin@example.com',
      teacherPhone: '70282828',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(screenHeight * 0.1),
        child: AppBar(
          backgroundColor: Theme.of(context).primaryColorLight,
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
                  'Mon programme à la portée de main',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: Colors.grey,
                  ),
                  semanticsLabel: 'Mon programme à la portée de main',
                ),
                SizedBox(height: screenHeight * 0.02),
                staticCourses.isEmpty
                    ? const Center(
                  child: Text(
                    'Aucun cours disponible',
                    semanticsLabel: 'Aucun cours disponible',
                  ),
                )
                    : Column(
                  children: staticCourses.map((course) {
                    final schedules = staticSchedules[course.id] ?? [];
                    return Padding(
                      padding: EdgeInsets.only(bottom: screenHeight * 0.02),
                      child: Table(
                        border: TableBorder.all(color: Colors.grey.shade300),
                        columnWidths: const {0: FlexColumnWidth()},
                        children: [
                          TableRow(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Cours: ${course.name}',
                                            style: TextStyle(fontSize: screenWidth * 0.045, fontWeight: FontWeight.bold),
                                            semanticsLabel: 'Cours: ${course.name}',
                                          ),
                                          Text(
                                            'Enseignant: ${course.teacherFullName}',
                                            style: TextStyle(fontSize: screenWidth * 0.04),
                                            semanticsLabel: 'Enseignant: ${course.teacherFullName}',
                                          ),
                                        ],
                                      ),
                                    ),
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minHeight: screenHeight * 0.06,
                                      ),
                                      child: ElevatedButton(
                                        onPressed: () {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Ouverture des détails du cours: ${course.name}',
                                                style: const TextStyle(color: Colors.white),
                                              ),
                                              backgroundColor: Colors.green,
                                              duration: const Duration(seconds: 1),
                                            ),
                                          );
                                          Navigator.pushNamed(
                                            context,
                                            '/course_details',
                                            arguments: course.id,
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Theme.of(context).primaryColor,
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: screenWidth * 0.04,
                                            vertical: screenHeight * 0.01,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                        ),
                                        child: Text(
                                          'Voir +',
                                          style: TextStyle(fontSize: screenWidth * 0.04),
                                          semanticsLabel: 'Voir plus',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          ...schedules.asMap().entries.map((entry) {
                            final index = entry.key;
                            final schedule = entry.value;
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
                                    '${schedule['day']}, ${schedule['date']} (${schedule['time']}) - ${schedule['room']}',
                                    style: TextStyle(fontSize: screenWidth * 0.04),
                                    semanticsLabel: '${schedule['day']}, ${schedule['date']}, de ${schedule['time']}, ${schedule['room']}',
                                  ),
                                ),
                              ],
                            );
                          }),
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