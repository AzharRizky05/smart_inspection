import 'package:flutter/material.dart';
import 'dashboard_screen.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'leader_dashboard.dart';
import 'pic_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final supabase = Supabase.instance.client;

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  bool isHiddenPassword = true;

  // Login()
  Future<void> login() async {
    try {

      final auth = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      // sementara 
      print("USER LOGIN = ${auth.user?.id}");

      final userId = auth.user!.id;

      final profile = await supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      final role = profile['role'];

      print("ROLE = $role");

      if (!mounted) return;

      if (role == 'INSPECTOR') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const DashboardScreen(),
          ),
        );
      }
      else if (role == 'PIC') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const PicDashboardScreen(),
          ),
        );
      }
      else if (role == 'LEADER') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const LeaderDashboard(),
          ),
        );
      }

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );

    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        // BACKGROUND HIJAU
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1FAA59),
              Color(0xFF17914D),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Stack(
          children: [

            // ORNAMEN ATAS KANAN
            Positioned(
              top: 100,
              right: 40,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white24,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

            // ORNAMEN BAWAH KIRI
            Positioned(
              bottom: 80,
              left: 30,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white24,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

            // LOGIN CARD
            Center(
              child: SingleChildScrollView(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      // LOGO
                      Image.asset(
                        'assets/logo.png',
                        height: 90,
                      ),

                      const SizedBox(height: 20),

                      // TITLE
                      const Text(
                        'Smart Inspection',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3748),
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Masukkan email dan password',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 35),

                      // USERNAME
                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          const Text(
                            'EMAIL',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 10),

                          TextField(
                            controller: emailController,
                            decoration: InputDecoration(
                              hintText: 'Masukan Email',
                              prefixIcon: const Icon(Icons.email),
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // PASSWORD
                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment
                                    .spaceBetween,
                            children: const [

                              Text(
                                'PASSWORD',
                                style: TextStyle(
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          TextField(
                            controller: passwordController,
                            obscureText: isHiddenPassword,

                            decoration: InputDecoration(
                              hintText:
                                  'Masukkan password',

                              prefixIcon:
                                  const Icon(Icons.lock),

                              suffixIcon: IconButton(
                                icon: Icon(
                                  isHiddenPassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () {
                                  setState(() {
                                    isHiddenPassword =
                                        !isHiddenPassword;
                                  });
                                },
                              ),

                              filled: true,
                              fillColor:
                                  Colors.grey.shade100,

                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(15),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 35),

                      // BUTTON LOGIN
                      SizedBox(
                        width: double.infinity,
                        height: 55,

                        child: ElevatedButton(
                          onPressed: () async {

                            if (emailController.text.isEmpty ||
                                passwordController.text.isEmpty) {

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Email dan Password wajib diisi',
                                  ),
                                ),
                              );

                              return;
                            }

                            await login();

                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF1FAA59),

                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(15),
                            ),

                            elevation: 8,
                          ),

                          child: const Text(
                            'Masuk',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}