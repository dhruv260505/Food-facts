import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Allergies')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select items you are allergic to:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: provider.availableAllergies.length,
                itemBuilder: (context, index) {
                  final allergy = provider.availableAllergies[index];
                  final isSelected = provider.userAllergies.contains(allergy.toLowerCase());

                  return CheckboxListTile(
                    title: Text(allergy),
                    value: isSelected,
                    activeColor: Colors.green,
                    onChanged: (bool? value) {
                      provider.toggleAllergy(allergy);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}