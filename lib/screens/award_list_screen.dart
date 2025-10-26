import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/award_provider.dart';
import '../widgets/award_card.dart';
import 'add_edit_award_screen.dart';

class AwardListScreen extends StatelessWidget {
  const AwardListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final awardProvider = Provider.of<AwardProvider>(context);
    final awards = awardProvider.awards;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Awards 🏆'),
        centerTitle: true,
      ),
      body: awards.isEmpty
          ? const Center(
              child: Text(
                'No Awards Yet!\nAdd your first achievement below 👇',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: awards.length,
              itemBuilder: (context, index) {
                final award = awards[index];

                return Dismissible(
                  key: Key(award.id.toString()),
                  direction: DismissDirection.endToStart, 
                  background: Container(
                    color: Colors.redAccent,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white, size: 28),
                  ),
                  confirmDismiss: (direction) async {
                    
                    return await showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Award'),
                        content: const Text(
                          'Are you sure you want to delete this award?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                            ),
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                  onDismissed: (direction) async {
                    await awardProvider.deleteAward(award.id!);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${award.title} deleted'),
                        action: SnackBarAction(
                          label: 'UNDO',
                          onPressed: () async {
                            await awardProvider.addAward(award);
                          },
                        ),
                      ),
                    );
                  },
                  child: AwardCard(award: award),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditAwardScreen()),
          );
        },
        label: const Text('Add Award'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
