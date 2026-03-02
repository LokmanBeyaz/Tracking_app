import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Örnek Bildirim Verileri
    final List<Map<String, dynamic>> notifications = [
      {
        "title": "Fiyat Düştü! 🎉",
        "message": "Takip ettiğin 'Kablosuz Kulaklık' hedef fiyatının altına indi.",
        "time": "5 dk önce",
        "icon": Icons.arrow_downward,
        "color": Colors.green,
        "isRead": false,
      },
      {
        "title": "Hoş Geldin!",
        "message": "Fiyat takip uygulamasına kayıt olduğun için teşekkürler.",
        "time": "2 gün önce",
        "icon": Icons.waving_hand,
        "color": const Color(0xFF4E6AFF),
        "isRead": true,
      }
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text("Bildirimler", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  Text("Henüz bildiriminiz yok.", style: GoogleFonts.poppins(color: Colors.grey)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: notif["isRead"] 
                        ? Theme.of(context).cardColor 
                        : (isDarkMode ? const Color(0xFF4E6AFF).withOpacity(0.1) : Colors.blue.shade50),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: notif["isRead"] ? Colors.transparent : const Color(0xFF4E6AFF).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: notif["color"].withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(notif["icon"], color: notif["color"], size: 20),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(notif["title"], style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text(notif["message"], style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                            const SizedBox(height: 8),
                            Text(notif["time"], style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
    );
  }
}