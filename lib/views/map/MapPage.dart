
import 'package:bite_feed/models/RestaurantModel.dart';
import 'package:bite_feed/views/map/MapComponent.dart';
import 'package:flutter/material.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final TextEditingController _searchController =
  TextEditingController();

  List<RestaurantModel> _restaurants = [];

  RestaurantModel? _selectedRestaurant;

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Filter restaurants by name
  List<RestaurantModel> get _searchResults {
    if (_searchQuery.trim().isEmpty) {
      return [];
    }

    return _restaurants
        .where(
          (restaurant) => restaurant.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase().trim()),
    )
        .take(6)
        .toList();
  }

  // Select restaurant and send it to MapComponent
  void _selectRestaurant(RestaurantModel restaurant) {
    setState(() {
      _selectedRestaurant = restaurant;
      _searchController.text = restaurant.name;
      _searchQuery = '';
    });

    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Explore', style: theme.textTheme.headlineMedium),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              const MapComponent(),
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: const TextField(
                      decoration: InputDecoration(
                        hintText: 'Search restaurants...',
                        prefixIcon: Icon(Icons.search),
                        suffixIcon: Icon(Icons.tune),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
