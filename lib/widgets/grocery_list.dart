import 'package:flutter/material.dart';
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
  final List<GroceryItem> _groceryItems = [...groceryItems];

  void _addItem(context) async {
    final newItem = await Navigator.of(context).push<GroceryItem>(
      MaterialPageRoute(builder: (context) => const NewItem()),
    );
    if (newItem != null) {
      setState(() {
        _groceryItems.add(newItem);
      });
    }
  }

  // New method to handle item deletion
  void _removeItem(GroceryItem item) {
    setState(() {
      _groceryItems.remove(item);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget content = const Center(
      child: Text('No items added yet.'),
    );
    if(_groceryItems.isNotEmpty){
      ListView.builder(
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
