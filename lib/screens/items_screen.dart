import 'package:findback/data/items.dart';
import 'package:findback/models/item.dart';
import 'package:findback/screens/item_detail_screen.dart';
import 'package:findback/screens/report_screen.dart';
import 'package:findback/services/item_storage.dart';
import 'package:findback/widgets/delete_reason_dialog.dart';
import 'package:findback/widgets/status_badge.dart';
import 'package:flutter/material.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  List<Item> _items = [];
  bool _isLoading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final savedItems = await ItemStorage.loadItems();

      if (!mounted) return;

      setState(() {
        _items = savedItems ?? List.of(sampleItems);
        _isLoading = false;
        _loadFailed = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadFailed = true;
      });

      _showMessage('Failed to load items');
    }
  }

  Future<void> _pendingSave = Future<void>.value();

  Future<bool> _saveItems() async {
    final snapshot = List<Item>.of(_items);

    final save = _pendingSave.then((_) => ItemStorage.saveItems(snapshot));

    _pendingSave = save.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );

    try {
      await save;
      return true;
    } catch (e) {
      if (mounted) {
        _showMessage('Failed to save items');
      }
      return false;
    }
  }

  void _showMessage(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: action,
          // Close by itself even when it has an Undo button
          persist: false,
          duration: const Duration(seconds: 4),
        ),
      );
  }

  // pen the form and put the new item at the top of the list
  Future<void> _addItem() async {
    final newItem = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => const ReportScreen()),
    );

    // null means the user closed the form without saving
    if (newItem == null || !mounted) return;

    setState(() => _items.insert(0, newItem));

    final saved = await _saveItems();

    if (mounted && saved) {
      _showMessage('Report saved');
    }
  }

  // Open the detail screen, which could hands back an updated or deleted result
  Future<void> _openItem(Item item) async {
    final result = await Navigator.push<ItemDetailResult>(
      context,
      MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
    );

    if (result == null || !mounted) return;

    final index = _items.indexOf(item);
    if (index == -1) return;

    // Delete button in the detail screen: same steps as swipe to delete
    if (result.isDeleted) {
      await _deleteItem(
        item,
        result.deleteReason!,
        // Undo brings back the latest version, including any edits
        restoreAs: result.updatedItem,
      );
      return;
    }

    //  Replaces the old item list with the updated version and saves the changes
    if (result.updatedItem != null) {
      setState(() => _items[index] = result.updatedItem!);

      final saved = await _saveItems();

      if (mounted && saved) {
        _showMessage('Changes saved');
      }
    }
  }

  // Reasons picked in the swipe dialog, waiting for the swipe to finish
  final Map<Item, String> _swipeReasons = {};

  // Swipe to delete: ask for a reason first. Cancel slides the item back.
  Future<bool> _confirmSwipeDelete(Item item) async {
    final reason = await showDeleteReasonDialog(context, item.name);
    if (reason == null) return false;

    _swipeReasons[item] = reason;
    return true;
  }

  // The one delete procedure, used by both swipe and the detail screen:
  // remove, save, then show the reason with Undo
  Future<void> _deleteItem(Item item, String reason, {Item? restoreAs}) async {
    final index = _items.indexOf(item);
    if (index == -1) return;

    final restored = restoreAs ?? item;

    setState(() => _items.removeAt(index));

    final saved = await _saveItems();

    if (!mounted || !saved) return;

    _showMessage(
      '${restored.name} deleted ($reason)',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () async {
          if (!mounted) return;

          setState(() {
            _items.insert(index.clamp(0, _items.length), restored);
          });

          await _saveItems();
        },
      ),
    );
  }

  Widget _buildStat(String label, int count, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_loadFailed) {
      return Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              setState(() => _isLoading = true);
              _loadItems();
            },
            child: const Text('Retry loading items'),
          ),
        ),
      );
    }
    // Statistics
    final lostItems = _items.where((item) => item.status == 'Lost').length;
    final foundItems = _items.where((item) => item.status == 'Found').length;
    final returnedItems = _items
        .where((item) => item.status == 'Returned')
        .length;

    // Search and filter
    final shown = _items.where((item) {
      final matchesFilter =
          _selectedFilter == 'All' || item.status == _selectedFilter;

      final query = _searchQuery.toLowerCase();

      final matchesSearch =
          item.name.toLowerCase().contains(query) ||
          item.location.toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
           Image.asset(
              'assets/findback_logo.png',
              width: 56,
              height: 56,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            const Text(
              'FindBack',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search items or locations...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // Filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: ['All', 'Lost', 'Found', 'Returned'].map((filter) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: FilterChip(
                    label: Text(filter),
                    selected: _selectedFilter == filter,
                    onSelected: (value) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ), // Statistics card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 8,
                ),
                child: Row(
                  children: [
                    _buildStat('Lost', lostItems, Colors.grey),
                    _buildStat('Found', foundItems, Colors.blue),
                    _buildStat('Returned', returnedItems, Colors.green),
                  ],
                ),
              ),
            ),
          ),

          // List header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    'Reported Items (${_items.length})',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  'Swipe left to delete',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // Items list with reusable status badge
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No items found'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 90),  
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final item = shown[index];

                      return Dismissible(
                        key: ObjectKey(item),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => _confirmSwipeDelete(item),
                        onDismissed: (_) => _deleteItem(
                          item,
                          _swipeReasons.remove(item) ?? 'No reason',
                        ),
                        background: Container(
                          color: Theme.of(context).colorScheme.error,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.onError,
                          ),
                        ),
                        child: ListTile(
                          tileColor: index.isOdd
                              ? Colors.black.withValues(alpha: 0.03)
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                            child: Icon(
                              Icons.inventory_2_outlined,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                          ),
                          title: Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${item.location} · ${item.date}'),
                          trailing: StatusBadge(status: item.status),
                          onTap: () => _openItem(item),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // Report item button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: const Text('Report Item'),
      ),
    );
  }
}
