import { createServer } from 'node:http';
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { createHandler } from './handler.js';
import { placesClient } from './places.js';

initializeApp({ projectId: process.env.FIREBASE_PROJECT_ID });
const handler = createHandler({
  verify: (token) => getAuth().verifyIdToken(token),
  places: placesClient(process.env.GOOGLE_PLACES_API_KEY),
  origins: (process.env.ALLOWED_ORIGINS ?? '').split(',').map((origin) => origin.trim()).filter(Boolean),
});
createServer(handler).listen(Number(process.env.PORT ?? 3000), '0.0.0.0');
