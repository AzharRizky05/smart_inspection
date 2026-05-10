import 'package:flutter/material.dart';
import '../main.dart'; // 🔥 akses fontController

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  /// 🔥 APPBAR LOGO
  Widget appBarTitleWithLogo(String title) {
    return Row(
      children: [
        Image.asset(
          "assets/logo.png",
          height: 26,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  /// 🔥 CARD BIASA
  Widget buildCard(String title, String content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  /// 🔥 CARD STATISTIK
  Widget buildStatCard(
    String value,
    String title,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  /// 🔥 CARD KHUSUS SETTING FONT
  Widget fontSettingCard(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Ukuran Font",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          AnimatedBuilder(
            animation: fontController,
            builder: (context, _) {
              return Column(
                children: [
                  Slider(
                    min: 0.8,
                    max: 2.0,
                    divisions: 6,
                    value: fontController.scale,
                    label: fontController.scale.toStringAsFixed(1),
                    onChanged: (value) {
                      fontController.setScale(value);
                    },
                  ),

                  Text(
                    "Ukuran: ${fontController.scale.toStringAsFixed(1)}x",
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: appBarTitleWithLogo("Info"),
        backgroundColor: Colors.green,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// 🔥 HEADER MODERN
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Colors.green,
                    Colors.greenAccent,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [

                  Image.asset(
                    "assets/logo.png",
                    height: 70,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    "Smart Inspection",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Digital Inspection Monitoring System",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Version 1.0.0",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// 🔥 SETTING FONT
            fontSettingCard(context),

            /// 🔥 STATISTIK
            Row(
              children: [

                Expanded(
                  child: buildStatCard(
                    "3",
                    "Area",
                    Colors.blue,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: buildStatCard(
                    "Realtime",
                    "Monitoring",
                    Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            /// Tentang
            buildCard(
              "Tentang Aplikasi",
              "Smart Inspection adalah aplikasi untuk monitoring dan pencatatan inspeksi 5R secara digital.",
            ),

            /// 🔥 FITUR
            buildCard(
              "Fitur Aplikasi",
              "✔ Monitoring inspeksi realtime\n"
              "✔ Upload foto temuan\n"
              "✔ Export Excel\n"
              "✔ Grafik monitoring\n"
              "✔ Manajemen inspeksi digital",
            ),

            /// 5R
            buildCard(
              "Konsep 5R",
              "Ringkas, Rapi, Resik, Rawat, dan Rajin merupakan metode untuk menjaga kebersihan, kerapihan, dan efisiensi kerja.",
            ),

            /// Versi
            buildCard(
              "Versi Aplikasi",
              "1.0.0",
            ),

            /// 🔥 DEVELOPER
            buildCard(
              "Developer",
              "Dikembangkan oleh Tim PKL Manajemen Informatika\nPoliteknik Negeri Lampung\n2026",
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}