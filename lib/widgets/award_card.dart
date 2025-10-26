import 'dart:io';
import 'package:flutter/material.dart';
import '../models/award.dart';
import '../screens/add_edit_award_screen.dart';

class AwardCard extends StatelessWidget {
  final Award award;
  const AwardCard({super.key, required this.award});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: award.imagePath != null &&
                award.imagePath!.isNotEmpty &&
                File(award.imagePath!).existsSync()
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(award.imagePath!),
                  width: 55,
                  height: 55,
                  fit: BoxFit.cover,
                ),
              )
            : const Icon(
                Icons.emoji_events,
                color: Colors.amber,
                size: 42,
              ),

        title: Text(
          award.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          "${award.organization}\n${award.date}",
          style: const TextStyle(height: 1.5),
        ),
        trailing: Text(
          award.category,
          style: TextStyle(
            color: Colors.indigo.shade400,
            fontWeight: FontWeight.bold,
          ),
        ),

        
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEditAwardScreen(award: award),
            ),
          );
        },

        
        onLongPress: () {
          if (award.imagePath != null &&
              award.imagePath!.isNotEmpty &&
              File(award.imagePath!).existsSync()) {
            showDialog(
              context: context,
              builder: (context) => Dialog(
                backgroundColor: Colors.transparent,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(award.imagePath!),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
