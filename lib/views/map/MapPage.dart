import 'package:bite_feed/models/restaurant_model.dart';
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

  // Receive restaurant list from MapComponent
  void _onRestaurantsLoaded(List<RestaurantModel> restaurants) {
    if (!mounted) return;

    setState(() {
      _restaurants = restaurants;
    });

    debugPrint('Restaurants received: ${restaurants.length}');
  }

  // Select restaurant and send it to MapComponent
  void _selectRestaurant(RestaurantModel restaurant) {
    debugPrint('Selected: ${restaurant.name}');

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
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Explore',
          style: theme.textTheme.headlineMedium,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Map component
              MapComponent(
                selectedRestaurant: _selectedRestaurant,
                onRestaurantsLoaded: _onRestaurantsLoaded,
              ),

              // Search bar and suggestions
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 420,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Material(
                          elevation: 5,
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          child: TextField(
                            controller: _searchController,
                            style: theme.textTheme.bodyLarge,
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                            },
                            decoration: InputDecoration(
                              hintText: 'Search restaurants...',
                              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: colors.primary,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  Icons.close,
                                  color: colors.onSurfaceVariant,
                                ),
                                onPressed: () {
                                  _searchController.clear();

                                  setState(() {
                                    _searchQuery = '';
                                    _selectedRestaurant = null;
                                  });
                                },
                              ),
                              filled: true,
                              fillColor: colors.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: colors.outlineVariant,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: colors.primary,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Search results
                        if (_searchQuery.trim().isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: colors.outlineVariant,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.shadow.withOpacity(0.12),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: _searchResults.isEmpty
                                ? Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'No restaurants found',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            )
                                : ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              physics:
                              const NeverScrollableScrollPhysics(),
                              itemCount: _searchResults.length,
                              separatorBuilder: (_, __) => Divider(
                                height: 1,
                                color: colors.outlineVariant,
                              ),
                              itemBuilder: (context, index) {
                                final restaurant =
                                _searchResults[index];

                                return ListTile(
                                  leading: Icon(
                                    Icons.restaurant,
                                    color: colors.primary,
                                  ),
                                  title: Text(
                                    restaurant.name,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  subtitle: Text(
                                    restaurant.cuisine,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}