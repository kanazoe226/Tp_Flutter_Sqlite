import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/course.dart';
import '../models/schedule.dart';
import '../models/teacher.dart';
import 'courses_page.dart';

class CourseDetailsPage extends StatelessWidget {
  const CourseDetailsPage({super.key});

  // Fonction pour calculer la durée d'un créneau horaire (par exemple, "8H-10H" -> 2 heures)
  double calculateDuration(String time) {
    final parts = time.split('-');
    if (parts.length != 2) return 0.0;
    try {
      final startTime = int.parse(parts[0].replaceAll('H', '').trim());
      final endTime = int.parse(parts[1].replaceAll('H', '').trim());
      return (endTime - startTime).toDouble();
    } catch (e) {
      return 0.0; // Fallback si le format est invalide
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Récupérer l'ID du cours depuis les arguments de la route
    final courseId = ModalRoute.of(context)!.settings.arguments as int?;
    if (courseId == null || courseId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur : Identifiant de cours invalide', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
      return const SizedBox.shrink();
    }

    // Trouver le cours dans la liste statique
    final course = CoursesPage.staticCourses.firstWhere(
          (course) => course.id == courseId,
      orElse: () => Course(
        id: null,
        name: 'Cours non trouvé',
        description: null,
        teacherId: 0,
      ),
    );

    // Vérifier si le cours existe
    if (course.id == null) {
      return Scaffold(
        body: const Center(
          child: Text(
            'Cours non trouvé',
            semanticsLabel: 'Cours non trouvé',
          ),
        ),
      );
    }

    // Récupérer les horaires statiques pour ce cours
    final schedules = CoursesPage.staticSchedules[courseId]?.map((scheduleMap) {
      final timeParts = scheduleMap['time']!.split('-');
      return Schedule(
        id: null,
        courseId: courseId,
        date: scheduleMap['date']!,
        startTime: timeParts[0].trim(),
        endTime: timeParts.length > 1 ? timeParts[1].trim() : 'Inconnu',
        room: scheduleMap['room']!,
      );
    }).toList() ?? [];

    // Calculer le volume horaire total
    final totalHours = CoursesPage.staticSchedules[courseId]?.fold<double>(
      0.0,
          (sum, schedule) => sum + calculateDuration(schedule['time']!),
    ) ??
        0.0;

    // Créer un objet Teacher à partir des données statiques
    final teacher = Teacher(
      id: course.teacherId,
      firstName: course.teacherFirstName ?? 'Non assigné',
      lastName: course.teacherLastName ?? '',
      email: course.teacherEmail!, // Pas de fallback, car défini dans staticCourses
      phone: course.teacherPhone!, // Pas de fallback, car défini dans staticCourses
    );

    return Scaffold(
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
                        onPressed: () async {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Déconnexion réussie', style: TextStyle(color: Colors.white)),
                              backgroundColor: Colors.green,
                              duration: Duration(seconds: 1),
                            ),
                          );
                          await Future.delayed(const Duration(seconds: 1));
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
              crossAxisAlignment: CrossAxisAlignment.center, // Titre et sous-titre centrés
              children: [
                // Titre
                Text(
                  'Mon emploi du temps',
                  style: TextStyle(
                    fontSize: screenWidth * 0.07,
                    fontWeight: FontWeight.bold,
                  ),
                  semanticsLabel: 'Mon emploi du temps',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.01),
                // Sous-titre
                Text(
                  'Détail ${course.name}',
                  style: TextStyle(
                    fontSize: screenWidth * 0.05,
                    color: Colors.grey,
                  ),
                  semanticsLabel: 'Détail ${course.name}',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.02),
                // 1ère partie : Enseignant
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche
                      children: [
                        Text(
                          'Enseignant',
                          style: Theme.of(context).textTheme.headlineSmall,
                          semanticsLabel: 'Enseignant',
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        Text(
                          'Nom: ${teacher.firstName} ${teacher.lastName}',
                          style: Theme.of(context).textTheme.bodyMedium,
                          semanticsLabel: 'Nom: ${teacher.firstName} ${teacher.lastName}',
                        ),
                        Text(
                          'Téléphone: ${teacher.phone}',
                          style: Theme.of(context).textTheme.bodyMedium,
                          semanticsLabel: 'Téléphone: ${teacher.phone}',
                        ),
                        Text(
                          'Email: ${teacher.email}',
                          style: Theme.of(context).textTheme.bodyMedium,
                          semanticsLabel: 'Email: ${teacher.email}',
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                // 2ème partie : Contenu
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche
                      children: [
                        Text(
                          'Contenu',
                          style: Theme.of(context).textTheme.headlineSmall,
                          semanticsLabel: 'Contenu',
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        Text(
                          course.description ?? 'Aucun contenu disponible',
                          style: Theme.of(context).textTheme.bodyMedium,
                          semanticsLabel: 'Contenu: ${course.description ?? 'Aucun contenu disponible'}',
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                // 3ème partie : Volume horaire
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche
                      children: [
                        Text(
                          'Volume horaire',
                          style: Theme.of(context).textTheme.headlineSmall,
                          semanticsLabel: 'Volume horaire',
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        Text(
                          '$totalHours heures',
                          style: Theme.of(context).textTheme.bodyMedium,
                          semanticsLabel: 'Volume horaire: $totalHours heures',
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                // 4ème partie : Tableau des horaires
                Text(
                  course.name, // Nom du cours comme titre du tableau
                  style: TextStyle(fontSize: screenWidth * 0.045, fontWeight: FontWeight.bold),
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
                    final schedule = entry.value;
                    String formattedDate;
                    try {
                      final parsedDate = DateTime.parse(schedule.date);
                      formattedDate = DateFormat('EEEE, d MMMM yyyy', 'fr_FR').format(parsedDate);
                    } catch (e) {
                      formattedDate = schedule.date;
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
                            '$formattedDate (${schedule.startTime} - ${schedule.endTime}) - ${schedule.room}',
                            style: TextStyle(fontSize: screenWidth * 0.04),
                            semanticsLabel:
                            '$formattedDate, de ${schedule.startTime} à ${schedule.endTime}, ${schedule.room}',
                          ),
                        ),
                      ],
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/schedule');
        },
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.calendar_today),
        tooltip: 'Voir l\'emploi du temps',
      ),
    );
  }
}