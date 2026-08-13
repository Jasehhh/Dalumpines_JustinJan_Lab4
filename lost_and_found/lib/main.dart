import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    home: LostAndFoundScreen(),
    debugShowCheckedModeBanner: false,
  ));
}

class Item {
  String type; 
  String description;
  String location;

  Item(this.type, this.description, this.location);
}

class LostAndFoundScreen extends StatefulWidget {
  const LostAndFoundScreen({super.key});

  @override
  State<LostAndFoundScreen> createState() => _LostAndFoundScreenState();
}

class _LostAndFoundScreenState extends State<LostAndFoundScreen> {
  
  List<Item> items = [];

  final _formKey = GlobalKey<FormState>();
  TextEditingController typeController = TextEditingController();
  TextEditingController descController = TextEditingController();
  TextEditingController locController = TextEditingController();
  String _selectedType = 'Lost';


  void showForm(int? index) {
    if (index != null) {
      _selectedType = items[index].type;
      descController.text = items[index].description;
      locController.text = items[index].location;

    } else {
      _selectedType = 'Lost';
      descController.clear();
      locController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(index == null ? "Add New Item" : "Edit Item"),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
          
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'Lost', child: Text('Lost')),
                    DropdownMenuItem(value: 'Found', child: Text('Found')),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _selectedType = value);
                  },
                  validator: (value) {
                    if (value == null || (value != 'Lost' && value != 'Found')) {
                      return 'Please select Lost or Found';
                    }
                    return null;
                  },
                ),

                TextFormField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: "Description"),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Please enter a description";
                    return null;
                  },
                ),
  
                TextFormField(
                  controller: locController,
                  decoration: const InputDecoration(labelText: "Location"),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Please enter a location";
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
         
                if (_formKey.currentState!.validate()) {
                  
                  setState(() {
                    if (index == null) {
                      // CREATE OPERATION
                      items.add(Item(
                        _selectedType,
                        descController.text,
                        locController.text,
                      ));
                    } else {
                  
                      items[index].type = _selectedType;
                      items[index].description = descController.text;
                      items[index].location = locController.text;
                    }
                  });
                  
                  Navigator.pop(context); 
                }
              },
              child: const Text("Save"),
            )
          ],
        );
      },
    );
  }


  void confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Are you sure?"),
          content: const Text("Please confirm this item has been returned to its owner before deleting."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  
                  items.removeAt(index);
                });
                Navigator.pop(context);
              },
              child: const Text("Yes, Remove It", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lost & Found 🗑️"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.white,

      body: items.isEmpty
          ? const Center(child: Text("The board is empty. No items right now!"))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                bool isLost = items[index].type == "Lost";

                return Card(
                  color: isLost ? Colors.red[100] : Colors.green[100],
                  child: ListTile(
                    title: Text(items[index].description, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("Location: ${items[index].location}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => showForm(index), 
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => confirmDelete(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      
      floatingActionButton: FloatingActionButton(
        onPressed: () => showForm(null), 
        child: const Icon(Icons.add),
      ),
    );
  }
}