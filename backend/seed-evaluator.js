import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

const { FIREBASE_PROJECT_ID, EVALUATOR_EMAIL, EVALUATOR_PASSWORD } = process.env;
if (!FIREBASE_PROJECT_ID || !EVALUATOR_EMAIL || !EVALUATOR_PASSWORD || EVALUATOR_PASSWORD.length < 8) {
  throw new Error('Set FIREBASE_PROJECT_ID, EVALUATOR_EMAIL and a password of at least eight characters.');
}

initializeApp({ projectId: FIREBASE_PROJECT_ID });
const auth = getAuth();
try {
  await auth.createUser({
    email: EVALUATOR_EMAIL, password: EVALUATOR_PASSWORD, displayName: 'BiteFeed Evaluator',
  });
  console.log('Evaluator account created.');
} catch (error) {
  if (error.code !== 'auth/email-already-exists') throw error;
  console.log('Evaluator account already exists. Its credentials were preserved.');
}
