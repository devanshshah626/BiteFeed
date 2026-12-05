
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
    return Scaffold(
      body: Stack(
        children: [
          // Map
          MapComponent(
            selectedRestaurant: _selectedRestaurant,
            onRestaurantsLoaded: (restaurants) {
              setState(() {
                _restaurants = restaurants;
              });
            },
          ),

          // Search bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 55,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 12),

                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                            },
                            decoration: const InputDecoration(
                              hintText: 'Search restaurants...',
                              border: InputBorder.none,
                            ),
                          ),
                        ),

                        if (_searchController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();

                              setState(() {
                                _searchQuery = '';
                                _selectedRestaurant = null;
                              });
                            },
                            child: const Icon(
                              Icons.close,
                              color: Colors.grey,
                            ),
                          )
                        else
                          const Icon(
                            Icons.tune,
                            color: Colors.black87,
                          ),
                      ],
                    ),
                  ),

                  // Search suggestions
                  if (_searchQuery.trim().isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: _searchResults.isEmpty
                          ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'No restaurants found',
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      )
                          : ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        itemCount: _searchResults.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final restaurant =
                          _searchResults[index];

                          return ListTile(
                            leading: const Icon(
                              Icons.restaurant,
                              color: Colors.orange,
                            ),
                            title: Text(restaurant.name),
                            subtitle: Text(restaurant.cuisine),
                            onTap: () {
                              _selectRestaurant(restaurant);
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
