const WHITBY_PLACE_ID = '51b4a104f598bd53c059cccf1601a9f64540f00101f90186c1240000000000c00206920306576869746279';

export default {
	async fetch(request, env, ctx) {
		if (request.method === 'OPTIONS') {
			return new Response(null, {
				headers: {
					'Access-Control-Allow-Origin': '*',
					'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
					'Access-Control-Allow-Headers': 'Content-Type',
				},
			});
		}

		if (!env.EXTERNAL_API_KEY) {
			return new Response(JSON.stringify({ error: 'Missing EXTERNAL_API_KEY' }), {
				status: 500,
				headers: { 'Content-Type': 'application/json' },
			});
		}
		try {
			const url = new URL(request.url);
			const forceRefresh = url.searchParams.get('refresh') === 'true';

			if (!forceRefresh) {
				const cachedJson = await env.RESTAURANTS.get('restaurants:whitby');
				if (cachedJson) {
					return new Response(cachedJson, {
						status: 200,
						headers: {
							'Content-Type': 'application/json',
							'Access-Control-Allow-Origin': '*',
							'X-Cache': 'HIT',
						},
					});
				}
			}
			// 1. FETCH up to 500 restaurants in Whitby
			const geoHost = 'api.' + 'geoapify.com';
			const geoUrl = `https://${geoHost}/v2/places?categories=catering.restaurant&filter=place:${WHITBY_PLACE_ID}&limit=500&apiKey=${env.EXTERNAL_API_KEY}`;

			const apiResponse = await fetch(geoUrl);
			if (!apiResponse.ok) {
				const errText = await apiResponse.text();
				return new Response(JSON.stringify({ error: `Geoapify error: ${apiResponse.status}`, details: errText }), {
					status: 502,
					headers: { 'Content-Type': 'application/json' },
				});
			}

			const rawData = await apiResponse.json();

			// 2. PROCESS & CLEAN Geoapify features
			const restaurants = (rawData.features || [])
				.filter((f) => f.properties?.place_id)
				.map((feature) => {
					const props = feature.properties;
					return {
						id: props.place_id,
						name: props.name || 'Unnamed Restaurant',
						city: props.city || 'Whitby',
						address: props.formatted || '',
						cuisine: props.catering?.cuisine || 'General',
						lat: Number(props.lat || 0),
						lon: Number(props.lon || 0),
					};
				});
			const payload = JSON.stringify(
				{
					city: 'Whitby',
					totalFetched: restaurants.length,
					restaurants,
				},
				null,
				2,
			);

			await env.RESTAURANTS.put('restaurants:whitby', payload);
			// 3. RETURN summary + list to caller
			return new Response(
				JSON.stringify({
					city: 'Whitby',
					totalFetched: restaurants.length,
					restaurants,
				}),
				{
					status: 200,
					headers: {
						'Content-Type': 'application/json',
						'Access-Control-Allow-Origin': '*',
					},
				},
			);
		} catch (err) {
			return new Response(JSON.stringify({ error: err.message }), {
				status: 500,
				headers: { 'Content-Type': 'application/json' },
			});
		}
	},
};
