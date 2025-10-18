import 'package:flutter/material.dart';
import '../models/user.dart';
import '../db/database_helper.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();
  final _dateNaissanceController = TextEditingController();
  String? _errorMessage;
  bool _obscurePassword = true; // État pour afficher/masquer le mot de passe
  bool _isLoading = false; // État pour le loader

  Future<void> _signup() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Afficher le loader
        _errorMessage = null;
      });

      final dbHelper = DatabaseHelper.instance;
      final user = User(
        fullName: _fullNameController.text,
        username: _usernameController.text,
        password: _passwordController.text,
        email: _emailController.text,
        dateNaissance: _dateNaissanceController.text,
      );

      try {
        await dbHelper.createUser(user);
        setState(() {
          _isLoading = false; // Cacher le loader
        });
        // Afficher le SnackBar de succès
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Inscription réussie !',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 1),
          ),
        );
        // Attendre la fin du SnackBar avant de naviguer
        await Future.delayed(const Duration(seconds: 1));
        Navigator.pushReplacementNamed(context, '/login');
      } catch (e) {
        setState(() {
          _isLoading = false; // Cacher le loader en cas d'erreur
          _errorMessage = 'Erreur lors de l\'inscription : $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Utiliser MediaQuery pour des tailles responsives
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      resizeToAvoidBottomInset: true, // S'adapter au clavier
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(screenHeight * 0.1), // ~80px
        child: AppBar(
          backgroundColor: Colors.purple.shade300,
          flexibleSpace: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/images/logo.png', // Remplace par le chemin du logo
                height: screenHeight * 0.1, // ~80px
                width: screenHeight * 0.18,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.school,
                  size: screenHeight * 0.1,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          elevation: 0, // Pas d'ombre pour un look épuré
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              child: Container(
                // S'assurer que le contenu occupe toute la hauteur disponible
                constraints: BoxConstraints(
                  minHeight: screenHeight -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom -
                      (screenHeight * 0.1),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Titre et sous-titre centrés
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.02,
                        horizontal: screenWidth * 0.04,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Créer un compte',
                            style: TextStyle(
                              fontSize: screenWidth * 0.07, // ~28px
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            'Créez votre compte pour commencer',
                            style: TextStyle(
                              fontSize: screenWidth * 0.04, // ~16px
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Formulaire
                    Padding(
                      padding: EdgeInsets.all(screenWidth * 0.04),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _fullNameController,
                              decoration: const InputDecoration(
                                labelText: 'Nom complet',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.person),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez entrer votre nom complet';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            TextFormField(
                              controller: _usernameController,
                              decoration: const InputDecoration(
                                labelText: 'Nom d\'utilisateur',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.account_circle),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez entrer un nom d\'utilisateur';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            TextFormField(
                              controller: _passwordController,
                              decoration: InputDecoration(
                                labelText: 'Mot de passe',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.lock),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              obscureText: _obscurePassword,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez entrer un mot de passe';
                                }
                                if (value.length < 6) {
                                  return 'Le mot de passe doit contenir au moins 6 caractères';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.email),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez entrer un email';
                                }
                                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                    .hasMatch(value)) {
                                  return 'Veuillez entrer un email valide';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            TextFormField(
                              controller: _dateNaissanceController,
                              decoration: const InputDecoration(
                                labelText: 'Date de naissance (YYYY-MM-DD)',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.calendar_today),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez entrer votre date de naissance';
                                }
                                if (!RegExp(r'^\d{4}-\d{2}-\d{2}$')
                                    .hasMatch(value)) {
                                  return 'Format de date invalide (YYYY-MM-DD)';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: screenHeight * 0.025),
                            if (_errorMessage != null)
                              Text(
                                _errorMessage!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            SizedBox(height: screenHeight * 0.025),
                            _isLoading
                                ? const SizedBox.shrink() // Cacher le bouton pendant le chargement
                                : ElevatedButton(
                              onPressed: _signup,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue.shade700,
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.1,
                                  vertical: screenHeight * 0.02,
                                ),
                                elevation: 3,
                              ),
                              child: Text(
                                'Créer',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: screenWidth * 0.04,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pushNamed(context, '/login');
                              },
                              child:
                              const Text('Déjà un compte ? Connectez-vous'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Footer
                    Container(
                      width: double.infinity,
                      color: Colors.black,
                      padding:
                      EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                      child: Text(
                        'auben@2025',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.035,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Loader bloquant
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5), // Fond semi-transparent
              child: Center(
                child: CircularProgressIndicator(
                  valueColor:
                  AlwaysStoppedAnimation<Color>(Colors.purple.shade300),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    _dateNaissanceController.dispose();
    super.dispose();
  }
}