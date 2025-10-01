import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  // Controllers
  final TextEditingController idController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController genderController = TextEditingController();

  // CREATE Student
  Future<void> addStudent() async {
    await FirebaseFirestore.instance.collection('students').add({
      'id_number': idController.text,
      'name': nameController.text,
      'age': ageController.text,
      'address': addressController.text,
      'gender': genderController.text,
    });

    idController.clear();
    nameController.clear();
    ageController.clear();
    addressController.clear();
    genderController.clear();
  }

  // UPDATE Student
  Future<void> updateStudent(String docId, Map<String, dynamic> newData) async {
    await FirebaseFirestore.instance.collection('students').doc(docId).update(newData);
  }

  // DELETE Student
  Future<void> deleteStudent(String docId) async {
    await FirebaseFirestore.instance.collection('students').doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Record System"),
      ),
      body: Column(
        children: [
          // Input fields
          TextField(controller: idController, decoration: const InputDecoration(hintText: "ID Number")),
          TextField(controller: nameController, decoration: const InputDecoration(hintText: "Name")),
          TextField(controller: ageController, decoration: const InputDecoration(hintText: "Age")),
          TextField(controller: addressController, decoration: const InputDecoration(hintText: "Address")),
          TextField(controller: genderController, decoration: const InputDecoration(hintText: "Gender")),

          ElevatedButton(
            onPressed: addStudent,
            child: const Text("Add Student"),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('students').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Center(child: Text("No students found"));
                }

                return ListView(
                  children: docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return ListTile(
                      title: Text("${data['name']} (ID: ${data['id_number']})"),
                      subtitle: Text("Age: ${data['age']} | Gender: ${data['gender']} | Address: ${data['address']}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Edit
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              final idCtrl = TextEditingController(text: data['id_number']);
                              final nameCtrl = TextEditingController(text: data['name']);
                              final ageCtrl = TextEditingController(text: data['age']);
                              final addressCtrl = TextEditingController(text: data['address']);
                              final genderCtrl = TextEditingController(text: data['gender']);

                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text("Update Student"),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextField(controller: idCtrl, decoration: const InputDecoration(hintText: "ID Number")),
                                      TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: "Name")),
                                      TextField(controller: ageCtrl, decoration: const InputDecoration(hintText: "Age")),
                                      TextField(controller: addressCtrl, decoration: const InputDecoration(hintText: "Address")),
                                      TextField(controller: genderCtrl, decoration: const InputDecoration(hintText: "Gender")),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        updateStudent(doc.id, {
                                          'id_number': idCtrl.text,
                                          'name': nameCtrl.text,
                                          'age': ageCtrl.text,
                                          'address': addressCtrl.text,
                                          'gender': genderCtrl.text,
                                        });
                                        Navigator.pop(context);
                                      },
                                      child: const Text("Save"),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          // Delete
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => deleteStudent(doc.id),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
