import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shopping_list/data/categories.dart';
import 'package:shopping_list/data/dummy_items.dart';
import 'package:shopping_list/widgets/new_item.dart';
import 'package:shopping_list/models/grocery_item.dart';

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<GroceryList> createState() => _GroceryListState();
}

class _GroceryListState extends State<GroceryList> {
  // Initialize with a copy of the dummy items so new additions and deletions work
  List<GroceryItem> _groceryItems = [...groceryItems];
  var _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    final url = Uri.https(
      'flutter-prep-e74d6-default-rtdb.firebaseio.com',
      'shopping-list.json',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode >= 400) {
        setState(() {
          _error = 'Failed to fetch data. Please try again later';
        });
      }

      if (response.body == 'null') {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final Map<String, dynamic> listData = json.decode(response.body);
      final List<GroceryItem> loadedItems = [];
      for (final item in listData.entries) {
        final category = categories.entries.firstWhere(
          (catItem) => catItem.value.name == item.value['category'].value,
        );
        loadedItems.add(
          GroceryItem(
            id: item.key,
            name: item.value['name'],
            quantity: item.value['quantity'],
            category: category.value,
          ),
        );
      }

      setState(() {
        _groceryItems = loadedItems;
        _isLoading = false;
        // _groceryItems.clear();
        // _groceryItems.addAll(loadedItems);
      });
    } catch(error){
      setState(() {
          _error = 'Something went wrong. Please try again later';
        });
    }
    
  }

  void _addItem(context) async {
    final newItem = await Navigator.of(context).push<GroceryItem>(
      MaterialPageRoute(builder: (context) => const NewItem()),
    );

    if (newItem == null) {
      return;
    }

    setState(() {
      _groceryItems.add(newItem);
    });
  }

  // New method to handle item deletion
  void _removeItem(GroceryItem item) async {
    final index = _groceryItems.indexOf(item);
    setState(() {
      _groceryItems.remove(item);
    });

    final url = Uri.https(
      'flutter-prep-e74d6-default-rtdb.firebaseio.com',
      'shopping-list/${item.id}.json',
    );

    final response = await http.delete(url);

    if (response.statusCode >= 400) {
      setState(() {
        _groceryItems.insert(index, item);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content = const Center(child: Text('No items added yet.'));

    if (_isLoading) {
      content = const Center(child: CircularProgressIndicator());
    }
    if (_groceryItems.isNotEmpty) {
      content = ListView.builder(
        itemCount: _groceryItems.length, // Changed to use _groceryItems
        itemBuilder: (context, index) => Dismissible(
          key: ValueKey(_groceryItems[index].id), // Unique key for each item
          direction: DismissDirection.endToStart, // Swipe from right to left
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) {
            final removedItem = _groceryItems[index];
            _removeItem(removedItem); // Remove the item
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${removedItem.name} removed'),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () {
                    setState(() {
                      _groceryItems.insert(
                        index,
                        removedItem,
                      ); // Restore if undone
                    });
                  },
                ),
              ),
            );
          },
          child: ListTile(
            title: Text(
              _groceryItems[index].name,
            ), // Changed to use _groceryItems
            leading: CircleAvatar(
              backgroundColor: _groceryItems[index]
                  .category
                  .color, // Changed to use _groceryItems
            ),
            trailing: Text(
              _groceryItems[index].quantity.toString(),
            ), // Changed to use _groceryItems
          ),
        ),
      );
    }

    if (_error != null) {
      content = Center(child: Text(_error!));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Grocery List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _addItem(context),
          ),
        ],
      ),
      body: content,
    );
  }
}
