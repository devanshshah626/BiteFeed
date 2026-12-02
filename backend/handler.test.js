import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import test from 'node:test';
import { createHandler } from './handler.js';
import { placesClient } from './places.js';

test('checks authentication, coordinates, preflight and maps Places responses', async (t) => {
  const outbound = [];
  const place = {
    id: 'example', displayName: { text: 'Test Cafe' }, formattedAddress: 'Main Street',
    location: { latitude: 43, longitude: -79 },
    regularOpeningHours: { weekdayDescriptions: ['Monday: Open'] },
  };
  const places = placesClient('fake-key', async (url, options) => {
    const address = new URL(url);
    outbound.push([address, options]);
    if (address.pathname.endsWith('/geocode/json')) {
      return Response.json({ status: 'OK', results: [{ geometry: { location: { lat: 45, lng: -75 } } }] });
    }
    return Response.json(address.pathname.endsWith('/example') ? place : { places: [place] });
  });
  const server = createServer(createHandler({
    verify: async (token) => { if (token !== 'verified') throw new Error('Invalid'); },
    places,
    origins: ['https://app.example'],
  }));
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  t.after(() => server.close());
  const root = 'http://127.0.0.1:' + server.address().port;
  const route = root + '/places?lat=43&lng=-79';
  const headers = { Authorization: 'Bearer verified', Origin: 'https://app.example' };
  assert.equal((await fetch(root + '/health')).status, 200);
  assert.equal((await fetch(route)).status, 401);
  assert.equal((await fetch(route, { headers: { Authorization: 'Bearer wrong' } })).status, 401);
  assert.equal((await fetch(root + '/places?lat=181&lng=-79', { headers })).status, 400);
  assert.equal((await fetch(route, { method: 'OPTIONS', headers })).status, 204);
  assert.equal(outbound.length, 0);

  const response = await fetch(route, { headers });
  assert.equal(response.headers.get('access-control-allow-origin'), 'https://app.example');
  assert.deepEqual(await response.json(), [{
    id: 'example', name: 'Test Cafe', address: 'Main Street', lat: 43, lng: -79,
    hours: ['Monday: Open'],
  }]);
  assert.equal(outbound.length, 1);
  assert.match(outbound[0][0].pathname, /:searchNearby$/);
  assert.equal(JSON.parse(outbound[0][1].body).rankPreference, 'DISTANCE');
  await fetch(route + '&q=ramen', { headers });
  assert.match(outbound[1][0].pathname, /:searchText$/);

  const area = await fetch(route + '&q=Ottawa&area=true', { headers });
  assert.equal(area.status, 200);
  assert.equal(outbound[2][0].searchParams.get('address'), 'Ottawa');
  assert.deepEqual(JSON.parse(outbound[3][1].body).locationRestriction.circle.center,
    { latitude: 45, longitude: -75 });

  const details = await fetch(root + '/places/example', { headers });
  assert.equal(details.status, 200);
  assert.equal((await details.json()).id, 'example');
  assert.equal((await fetch(root + '/places/example')).status, 401);
});
