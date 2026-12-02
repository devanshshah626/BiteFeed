const BASE = 'https://places.googleapis.com/v1/places';
const FIELDS = 'id,displayName,formattedAddress,location,regularOpeningHours.weekdayDescriptions';

export class PlacesError extends Error {
  constructor(status) {
    super('Places request failed');
    this.status = status;
  }
}

export function placesClient(apiKey, fetcher = fetch) {
  async function request(url, fieldMask, body) {
    if (!apiKey) throw new PlacesError(503);
    const response = await fetcher(url, {
      method: body ? 'POST' : 'GET',
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': apiKey,
        'X-Goog-FieldMask': fieldMask,
      },
      body: body && JSON.stringify(body),
      signal: AbortSignal.timeout(8000),
    });
    if (!response.ok) throw new PlacesError(response.status === 404 ? 404 : 502);
    return response.json();
  }

  function venue(place) {
    return {
      id: place.id,
      name: place.displayName?.text ?? 'Restaurant',
      address: place.formattedAddress ?? '',
      lat: place.location.latitude,
      lng: place.location.longitude,
      hours: place.regularOpeningHours?.weekdayDescriptions ?? [],
    };
  }

  return {
    async search(text, latitude, longitude) {
      const circle = { center: { latitude, longitude }, radius: 5000 };
      const fields = FIELDS.split(',').map((field) => 'places.' + field).join(',');
      const result = text
        ? await request(BASE + ':searchText', fields, {
            textQuery: text, includedType: 'restaurant', strictTypeFiltering: true,
            locationBias: { circle }, pageSize: 20,
          })
        : await request(BASE + ':searchNearby', fields, {
            includedTypes: ['restaurant'], maxResultCount: 20,
            locationRestriction: { circle }, rankPreference: 'DISTANCE',
          });
      return (result.places ?? []).filter((place) => place.location).map(venue);
    },
    async area(address) {
      if (!apiKey) throw new PlacesError(503);
      const url = new URL('https://maps.googleapis.com/maps/api/geocode/json');
      url.search = new URLSearchParams({ address, key: apiKey });
      const response = await fetcher(url, { signal: AbortSignal.timeout(8000) });
      if (!response.ok) throw new PlacesError(502);
      const result = await response.json();
      if (result.status === 'ZERO_RESULTS') return null;
      if (result.status !== 'OK') throw new PlacesError(502);
      return result.results[0].geometry.location;
    },
    async details(id) {
      return venue(await request(BASE + '/' + encodeURIComponent(id), FIELDS));
    },
  };
}
