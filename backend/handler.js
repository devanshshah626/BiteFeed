import { PlacesError } from './places.js';

export function createHandler({ verify, places, origins = [] }) {
  return async (request, response) => {
    response.setHeader('Content-Type', 'application/json');
    response.setHeader('Cache-Control', 'no-store');
    response.setHeader('Vary', 'Origin');
    const origin = request.headers.origin;
    if (origins.includes(origin)) {
      response.setHeader('Access-Control-Allow-Origin', origin);
      response.setHeader('Access-Control-Allow-Headers', 'Authorization');
      response.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
    }
    const send = (status, body) => {
      response.statusCode = status;
      response.end(body === undefined ? undefined : JSON.stringify(body));
    };
    if (request.method === 'OPTIONS') return send(origins.includes(origin) ? 204 : 403);
    if (request.method !== 'GET') return send(405, { error: 'Method unavailable' });
    let url;
    try {
      url = new URL(request.url, 'http://localhost');
    } catch {
      return send(400, { error: 'Invalid URL' });
    }
    if (url.pathname === '/health') return send(200, { ok: true });
    const detail = /^\/places\/([A-Za-z0-9_-]{1,256})$/.exec(url.pathname);
    if (!detail && url.pathname !== '/places') return send(404, { error: 'Unknown endpoint' });
    const token = /^Bearer (\S+)$/.exec(request.headers.authorization ?? '')?.[1];
    if (!token) return send(401, { error: 'Sign-in required' });
    try {
      await verify(token);
    } catch {
      return send(401, { error: 'Invalid session' });
    }

    try {
      if (detail) return send(200, await places.details(detail[1]));
      const query = (url.searchParams.get('q') ?? '').trim();
      const lat = Number(url.searchParams.get('lat'));
      const lng = Number(url.searchParams.get('lng'));
      if (!url.searchParams.get('lat') || !url.searchParams.get('lng') ||
          !Number.isFinite(lat) || !Number.isFinite(lng) ||
          Math.abs(lat) > 90 || Math.abs(lng) > 180 || query.length > 160) {
        return send(400, { error: 'Invalid search' });
      }
      if (query && url.searchParams.get('area') === 'true') {
        const center = await places.area(query);
        return send(200, center ? await places.search('', center.lat, center.lng) : []);
      }
      return send(200, await places.search(query, lat, lng));
    } catch (error) {
      send(error instanceof PlacesError ? error.status : 502, { error: 'Restaurant data unavailable' });
    }
  };
}
