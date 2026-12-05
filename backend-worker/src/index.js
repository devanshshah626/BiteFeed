const CITIES = [
	{
		name: 'Whitby',
		placeId: '51b4a104f598bd53c059cccf1601a9f64540f00101f90186c1240000000000c00206920306576869746279',
	},
	{
		name: 'Oshawa',
		placeId: '51f09189b4ebb753c059c650614c44f84540f00101f901b417050000000000c002069203064f7368617761',
	},
];

export default {
	async fetch(request, env, ctx) {
		const corsHeaders = {
			'Access-Control-Allow-Origin': '*',
			'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
			'Access-Control-Allow-Headers': 'Content-Type',
		};

		const jsonHeaders = {
			...corsHeaders,
			'Content-Type': 'application/json',
		};

		if (request.method === 'OPTIONS') {
			return new Response(null, { headers: corsHeaders });
		}

		if (request.method !== 'GET') {
			return new Response(JSON.stringify({ error: 'Method not allowed' }), { status: 405, headers: jsonHeaders });
		}

		if (!env.EXTERNAL_API_KEY) {
			return new Response(JSON.stringify({ error: 'Missing EXTERNAL_API_KEY' }), { status: 500, headers: jsonHeaders });
		}

		if (!env.RESTAURANTS) {
			return new Response(JSON.stringify({ error: 'Missing RESTAURANTS KV binding' }), { status: 500, headers: jsonHeaders });
		}

		try {
			const url = new URL(request.url);
			const forceRefresh = url.searchParams.get('refresh') === 'true';

			// Check cache
			if (!forceRefresh) {
				const cachedJson = await env.RESTAURANTS.get('restaurants:all');

				if (cachedJson) {
					return new Response(cachedJson, {
						status: 200,
						headers: {
							...jsonHeaders,
							'X-Cache': 'HIT',
						},
					});
				}
			}

			// Fetch restaurants for each city
			const cityResults = await Promise.all(
				CITIES.map(async (city) => {
					const geoUrl = new URL('https://api.geoapify.com/v2/places');

					geoUrl.searchParams.set('categories', 'catering.restaurant');
					geoUrl.searchParams.set('filter', `place:${city.placeId}`);
					geoUrl.searchParams.set('limit', '500');
					geoUrl.searchParams.set('apiKey', env.EXTERNAL_API_KEY);

					const response = await fetch(geoUrl);

					if (!response.ok) {
						const errorBody = await response.text();

						throw new Error(`Geoapify error for ${city.name}: ${response.status} - ${errorBody}`);
					}

					const data = await response.json();

					const restaurants = (data.features || [])
						.filter((feature) => feature.properties?.place_id)
						.map((feature) => {
							const props = feature.properties;

							return {
								id: props.place_id,
								name: props.name || 'Unnamed Restaurant',
								city: city.name,
								address: props.formatted || '',
								cuisine: props.catering?.cuisine || props.catering_cuisine || 'General',
								lat: Number(props.lat || 0),
								lon: Number(props.lon || 0),
							};
						});

					return {
						city: city.name,
						total: restaurants.length,
						restaurants,
					};
				}),
			);

			// Combine results
			const restaurants = cityResults.flatMap((cityResult) => cityResult.restaurants);

			// Remove duplicates by ID
			const uniqueRestaurants = [...new Map(restaurants.map((restaurant) => [restaurant.id, restaurant])).values()];

			// Build response
			const result = {
				cities: CITIES.map((city) => city.name),
				cityCounts: cityResults.map((cityResult) => ({
					city: cityResult.city,
					total: cityResult.total,
				})),
				totalFetched: uniqueRestaurants.length,
				restaurants: uniqueRestaurants,
			};

			const payload = JSON.stringify(result, null, 2);

			// Cache combined result
			await env.RESTAURANTS.put('restaurants:all', payload);

			return new Response(payload, {
				status: 200,
				headers: {
					...jsonHeaders,
					'X-Cache': 'MISS',
				},
			});
		} catch (err) {
			return new Response(JSON.stringify({ error: err.message }), { status: 500, headers: jsonHeaders });
		}
	},
};
