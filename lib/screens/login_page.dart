import 'package:flutter/material.dart';
import '../models/user.dart';
import '../db/database_helper.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _errorMessage;
  bool _isLoading = false; // État pour le loader
  bool _obscurePassword = true; // État pour afficher/masquer le mot de passe

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Afficher le loader
        _errorMessage = null;
      });

      final dbHelper = DatabaseHelper.instance;
      final user = await dbHelper.getUser(
        _usernameController.text,
        _passwordController.text,
      );

      setState(() {
        _isLoading = false; // Cacher le loader
      });

      if (user != null) {
        // Afficher le SnackBar de succès
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Connexion réussie !',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 1),
          ),
        );
        // Attendre la fin du SnackBar avant de naviguer
        await Future.delayed(const Duration(seconds: 1));
        Navigator.pushReplacementNamed(context, '/courses');
      } else {
        setState(() {
          _errorMessage = 'Utilisateur non trouvé ou mot de passe incorrect';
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
          elevation: 0, // Pas d'ombre
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              child: Container(
                // Occuper toute la hauteur disponible
                constraints: BoxConstraints(
                  minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom - (screenHeight * 0.1),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Titre et sous-titre centrés
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.01, // Espacement réduit
                        horizontal: screenWidth * 0.04,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Se connecter',
                            style: TextStyle(
                              fontSize: screenWidth * 0.07, // ~28px
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            'Connectez-vous pour continuer',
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
                            SizedBox(height: screenHeight * 0.015), // Espacement réduit
                            TextFormField(
                              controller: _passwordController,
                              decoration: InputDecoration(
                                labelText: 'Mot de passe',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.lock),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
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
                                return null;
                              },
                            ),
                            SizedBox(height: screenHeight * 0.015), // Espacement réduit
                            if (_errorMessage != null)
                              Text(
                                _errorMessage!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            SizedBox(height: screenHeight * 0.015), // Espacement réduit
                            _isLoading
                                ? const SizedBox.shrink() // Cacher le bouton pendant le chargement
                                : ElevatedButton(
                              onPressed: _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue.shade700,
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.1,
                                  vertical: screenHeight * 0.02,
                                ),
                                elevation: 3,
                              ),
                              child: Text(
                                'Se connecter',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: screenWidth * 0.04,
                                ),
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.01), // Espacement réduit
                            TextButton(
                              onPressed: () {
                                Navigator.pushNamed(context, '/signup');
                              },
                              child: const Text('Pas de compte ? Inscrivez-vous'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Footer
                    Container(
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
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.purple.shade300), // Couleur uniforme
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}