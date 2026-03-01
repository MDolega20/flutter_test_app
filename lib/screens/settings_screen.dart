import 'package:flutter/material.dart';
import 'package:mindful_app/data/sp_helper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController txtName = TextEditingController();
  final List<String> _images = ["Country", "Lake", "Mountain", "Sea"];
  String _selectedImage = "Lake";

  @override
  void initState() {
    super.initState();
    getSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: txtName,
              decoration: InputDecoration(hintText: "Enter your name"),
            ),
            DropdownButton<String>(
              value: _selectedImage,
              items: _images.map((String value) {
                return DropdownMenuItem(
                  value: value,
                  child: Text(value)
                );
              }).toList(), 
              onChanged: (newValue) {
                setState(() {
                  _selectedImage = newValue ?? "Lake";
                });
              }
            )
        ],),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          saveSettings().then((value){
            String messages = value ? "The settings are saved!": "Error while saving the settings";
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(messages),
                duration: Duration(seconds: 3),
              )
            );
          });
        },
        child: Icon(Icons.save),
        ),
    );
  }

  Future<bool> saveSettings() async {
      final SPHelper helper = SPHelper();
      return await helper.setSettings(txtName.text, _selectedImage);
    }

  Future<void> getSettings() async {
    final SPHelper helper = SPHelper();
    Map<String, String> settings = await helper.getSettings();
    txtName.text = settings["name"] ?? "";
    _selectedImage = settings["image"] ?? "Lake";
    setState(() {
      
    });
  }
}