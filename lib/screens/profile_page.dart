import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final user = FirebaseAuth.instance.currentUser;

  String name = "Student";
  String avatarType = "male"; // male / female / gallery
  String? imagePath;

  bool isEditingName = false;

  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // ================= LOAD PROFILE (UID BASED) =================
  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = user!.uid;

    setState(() {
      name = prefs.getString('profile_name_$uid') ??
          user?.displayName ??
          "Student";

      avatarType = prefs.getString('profile_avatar_$uid') ?? "male";
      imagePath = prefs.getString('profile_image_$uid');
      _nameController.text = name;
    });
  }

  // ================= SAVE PROFILE (UID BASED) =================
  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = user!.uid;

    await prefs.setString('profile_name_$uid', name);
    await prefs.setString('profile_avatar_$uid', avatarType);

    if (imagePath != null) {
      await prefs.setString('profile_image_$uid', imagePath!);
    }
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final XFile? picked =
    await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        imagePath = picked.path;
        avatarType = "gallery";
      });
      _saveProfile();
    }
  }

  // ================= AVATAR OPTIONS =================
  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Choose Profile Picture",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        avatarType = "male";
                        imagePath = null;
                      });
                      _saveProfile();
                      Navigator.pop(context);
                    },
                    child: const CircleAvatar(
                      radius: 40,
                      backgroundImage:
                      AssetImage('assets/avatars/male.png'),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        avatarType = "female";
                        imagePath = null;
                      });
                      _saveProfile();
                      Navigator.pop(context);
                    },
                    child: const CircleAvatar(
                      radius: 40,
                      backgroundImage:
                      AssetImage('assets/avatars/female.png'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Choose from Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  ImageProvider _getAvatarImage() {
    if (avatarType == "gallery" && imagePath != null) {
      return FileImage(File(imagePath!));
    }
    if (avatarType == "female") {
      return const AssetImage('assets/avatars/female.png');
    }
    return const AssetImage('assets/avatars/male.png');
  }

  @override
  Widget build(BuildContext context) {
    final email = user?.email ?? "";

    return Scaffold(
      backgroundColor: const Color(0xFF6A5AE0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6A5AE0),
        elevation: 0,
        title: const Text("Profile"),
        centerTitle: true,
      ),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: _showAvatarOptions,
                child: CircleAvatar(
                  radius: 42,
                  backgroundImage: _getAvatarImage(),
                ),
              ),

              const SizedBox(height: 10),
              const Text(
                "Tap to change photo",
                style: TextStyle(color: Colors.black45, fontSize: 12),
              ),

              const SizedBox(height: 16),

              // ===== NAME (CENTER + EDIT ICON) =====
              SizedBox(
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (!isEditingName)
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    else
                      SizedBox(
                        width: 200,
                        child: TextField(
                          controller: _nameController,
                          autofocus: true,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding:
                            EdgeInsets.symmetric(vertical: 6),
                          ),
                          onChanged: (val) => name = val,
                        ),
                      ),

                    Positioned(
                      right: 0,
                      child: IconButton(
                        icon: Icon(
                          isEditingName ? Icons.check : Icons.edit,
                          size: 20,
                          color: Colors.black54,
                        ),
                        onPressed: () {
                          setState(() {
                            if (isEditingName) {
                              _saveProfile();
                            }
                            isEditingName = !isEditingName;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              Text(
                email,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text(
                    "Logout",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginPage(),
                      ),
                          (route) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
