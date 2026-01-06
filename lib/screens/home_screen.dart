import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/menu_item.dart';
import '../widgets/menu_item_card.dart';
import 'favorites_screen.dart';
import 'item_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _dbService = DatabaseService();
  List<MenuItem> _allItems = [];
  List<MenuItem> _displayItems = [];
  List<String> _categories = ['All'];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _showHotOnly = false;
  bool _showIcedOnly = false;
  bool _showFavoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final items = await _dbService.getAllMenuItems();
    final categories = await _dbService.getCategories();
    
    setState(() {
      _allItems = items;
      _categories = ['All', ...categories];
      _applyFilters();
    });
  }

  void _applyFilters() {
    List<MenuItem> filtered = List.from(_allItems);

    //FOR SEARCH
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((item) {
        return item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               item.description.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // FILTER BY CATEGORY
    if (_selectedCategory != 'All') {
      filtered = filtered.where((item) => item.category == _selectedCategory).toList();
    }

    // HOT OR COLD
    if (_showHotOnly) {
      filtered = filtered.where((item) => item.isHot).toList();
    }
    if (_showIcedOnly) {
      filtered = filtered.where((item) => item.isIced).toList();
    }

    // FAVORITE OR NO
    if (_showFavoritesOnly) {
      filtered = filtered.where((item) => item.isFavorite).toList();
    }

    setState(() {
      _displayItems = filtered;
    });
  }

  Future<void> _toggleFavorite(MenuItem item) async {
    final newFavoriteStatus = !item.isFavorite;
    await _dbService.updateFavorite(item.id, newFavoriteStatus);
    
    setState(() {
      final index = _allItems.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        _allItems[index] = _allItems[index].copyWith(isFavorite: newFavoriteStatus);
      }
      _applyFilters();
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = 'All';
      _searchQuery = '';
      _showHotOnly = false;
      _showIcedOnly = false;
      _showFavoritesOnly = false;
      _applyFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BrewView Menu'),
        backgroundColor: const Color(0xFF6F4E37),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FavoritesScreen(
                    dbService: _dbService,
                    onFavoriteToggle: _toggleFavorite,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
     
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search drinks, pastries...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _applyFilters();
                });
              },
            ),
          ),

    
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                        _applyFilters();
                      });
                    },
                    selectedColor: const Color(0xFF6F4E37),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                );
              },
            ),
          ),

          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('Hot'),
                  selected: _showHotOnly,
                  onSelected: (selected) {
                    setState(() {
                      _showHotOnly = selected;
                      if (selected) _showIcedOnly = false;
                      _applyFilters();
                    });
                  },
                ),
                FilterChip(
                  label: const Text('Iced'),
                  selected: _showIcedOnly,
                  onSelected: (selected) {
                    setState(() {
                      _showIcedOnly = selected;
                      if (selected) _showHotOnly = false;
                      _applyFilters();
                    });
                  },
                ),
                FilterChip(
                  label: const Text('Favorites'),
                  selected: _showFavoritesOnly,
                  onSelected: (selected) {
                    setState(() {
                      _showFavoritesOnly = selected;
                      _applyFilters();
                    });
                  },
                ),
                if (_selectedCategory != 'All' || 
                    _searchQuery.isNotEmpty || 
                    _showHotOnly || 
                    _showIcedOnly || 
                    _showFavoritesOnly)
                  FilterChip(
                    label: const Text('Clear All'),
                    selected: false,
                    onSelected: (_) {
                      _clearFilters();
                    },
                    backgroundColor: Colors.grey[200],
                    labelStyle: const TextStyle(color: Colors.black),
                  ),
              ],
            ),
          ),

          
          Expanded(
            child: _displayItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.coffee_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No items found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _clearFilters,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6F4E37),
                          ),
                          child: const Text(
                            'Clear Filters',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16.0,
                      mainAxisSpacing: 16.0,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: _displayItems.length,
                    itemBuilder: (context, index) {
                      final item = _displayItems[index];
                      return MenuItemCard(
                        item: item,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ItemDetailScreen(
                                item: item,
                                onFavoriteToggle: () => _toggleFavorite(item),
                              ),
                            ),
                          );
                        },
                        onFavoriteToggle: () => _toggleFavorite(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}