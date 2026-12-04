import assert from 'node:assert/strict';

const project = 'demo-bitefeed';
const auth = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:';
const db = 'http://127.0.0.1:8080/v1/projects/' + project + '/databases/(default)/documents';
const run = Date.now();
async function account(index) {
  const credentials = { email: 'test-' + run + '-' + index + '@example.test',
    password: 'emulator-test-test', returnSecureToken: true };
  const params = { method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(credentials) };
  assert.equal((await fetch(auth + 'signUp?key=emulator', params)).status, 200);
  const loggedIn = await fetch(auth + 'signInWithPassword?key=emulator', params);
  assert.equal(loggedIn.status, 200);
  return loggedIn.json();
}

function write(path, fields, user) {
  return fetch(db + path, { method: 'PATCH', headers: {
    'Content-Type': 'application/json', Authorization: 'Bearer ' + user.idToken,
  }, body: JSON.stringify({fields}) });
}
const a = await account(1);
const b = await account(2);
const post = '/posts/smoke-' + run;
const timestampValue = new Date().toISOString();
const fields = {
  userId: { stringValue: a.localId },
  userName: { stringValue: 'Evaluator' },
  restaurant: { stringValue: 'Test Cafe' },
  postBody: { stringValue: 'Good lunch' },
  rating: { integerValue: '4' },
  postDate: { timestampValue },
  reviewDate: { timestampValue },
  placeId: { nullValue: null },
  photo: { nullValue: null },
  likes: { integerValue: '0' },
};

assert.equal((await fetch(db + '/posts')).status, 403);
assert.equal((await write(post, fields, b)).status, 403);
assert.equal((await write(post + '-too-long', { ...fields, postBody: { stringValue: 'a'.repeat(251) } }, a)).status, 403);
assert.equal((await write(post + '-bad-rating', { ...fields, rating: { integerValue: '0' } }, a)).status, 403);
assert.equal((await write(post, fields, a)).status, 200);
assert.equal((await fetch(db + post, { headers: { Authorization: 'Bearer ' + b.idToken } })).status, 200);
assert.equal((await write(post, fields, b)).status, 403);
assert.equal((await write(post + '/likes/' + a.localId, {}, b)).status, 403);
assert.equal((await write(post + '/likes/' + b.localId, {}, b)).status, 200);
const profile = '/users/' + a.localId;
const profileFields = { name: { stringValue: 'Evaluator' }, bio: { stringValue: 'Local diner' } };
assert.equal((await write(profile, profileFields, a)).status, 200);
const namedProfile = { ...profileFields, username: { stringValue: 'Updated diner' } };
assert.equal((await write(profile, namedProfile, a)).status, 200);
assert.equal((await write(profile, { ...namedProfile, bio: { stringValue: 'x'.repeat(201) } }, a)).status, 403);
assert.equal((await write(profile, profileFields, b)).status, 403);
assert.equal((await fetch(db + '/users/' + a.localId, {
  headers: { Authorization: 'Bearer ' + b.idToken },
})).status, 403);
const venuePath = '/communityVenues/smoke-' + run;
const venueFields = {
  ownerId: { stringValue: a.localId },
  name: { stringValue: 'Campus Bistro' },
  address: { stringValue: '2000 Simcoe St N' },
  lat: { doubleValue: 43.945 },
  lng: { doubleValue: -78.895 },
};
assert.equal((await write(venuePath, venueFields, b)).status, 403);
assert.equal((await write(venuePath + '-invalid', {
  ...venueFields, lat: { doubleValue: 91 },
}, a)).status, 403);
assert.equal((await write(venuePath, venueFields, a)).status, 200);

function comment(user) {
  const docName = new URL(db).pathname.split('/v1/')[1] + post + '/comments/smoke';
  return fetch(db + ':commit', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: 'Bearer ' + user.idToken },
    body: JSON.stringify({ writes: [{
      update: { name: docName, fields: {
        author: { stringValue: 'Diner' },
        authorId: { stringValue: a.localId },
        body: { stringValue: 'Thanks for the tip.' },
      } },
      updateTransforms: [{ fieldPath: 'createdAt', setToServerValue: 'REQUEST_TIME' }],
    }] }),
  });
}
assert.equal((await comment(b)).status, 403);
assert.equal((await comment(a)).status, 200);
assert.equal((await fetch(db + post + '/comments/smoke', {
  headers: { Authorization: 'Bearer ' + b.idToken },
})).status, 200);
console.log('Firebase emulator checks passed for reviews, likes, profiles, comments and restaurant submissions.');
