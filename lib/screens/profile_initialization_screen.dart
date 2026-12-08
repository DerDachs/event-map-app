import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';
import '../data/models/profile.dart';
import '../utils/avatars.dart';
import 'package:market_mates/l10n/l10n.dart';

class ProfileInitializationScreen extends ConsumerStatefulWidget {
  final String uid; // Pass the user's UID to link the profile
  final String email; // Display or pre-fill email

  ProfileInitializationScreen({required this.uid, required this.email});

  @override
  _ProfileInitializationScreenState createState() => _ProfileInitializationScreenState();
}

class _ProfileInitializationScreenState extends ConsumerState<ProfileInitializationScreen> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  String? selectedAvatar;

  List<String> get avatars => avatarAssets;

  @override
  Widget build(BuildContext context) {
    final userProfileNotifier = ref.read(userProfileProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.profileSetupTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.profileSetupIntro,
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: context.l10n.nameLabel),
            ),
            SizedBox(height: 20),
            Text(
              context.l10n.chooseAvatar,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: avatars.length,
                itemBuilder: (context, index) {
                  final avatar = avatars[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedAvatar = avatar;
                      });
                    },
                    // Round like everywhere else; the chosen one gets a red ring.
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selectedAvatar == avatar
                              ? Theme.of(context).colorScheme.primary
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: ClipOval(child: Image.asset(avatar, fit: BoxFit.cover)),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty || selectedAvatar == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.profileSetupMissing)),
                  );
                  return;
                }

                try {
                  // Create a UserProfile object with the provided details
                  final profile = UserProfile(
                    uid: widget.uid,
                    email: widget.email,
                    name: nameController.text.trim(),
                    age: int.tryParse(ageController.text),
                    profilePicture: selectedAvatar,
                    role: "user",
                  );

                  // Save the profile to Firestore
                  await userProfileNotifier.saveUserProfile(profile);

                  // The start screen switches to home by itself; close
                  // anything pushed on top of it.
                  if (context.mounted) Navigator.of(context).popUntil((route) => route.isFirst);
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.saveFailed('$e'))),
                  );
                }
              },
              child: Text(context.l10n.profileSetupStart),
            ),
          ],
        ),
      ),
    );
  }
}