import { readFile } from 'node:fs/promises';
import { before, beforeEach, after, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
  writeBatch,
  runTransaction,
} from 'firebase/firestore';

const projectId = 'demo-cairn-rules';
let testEnv;

before(async () => {
  const rules = await readFile(new URL('../firestore.rules', import.meta.url), 'utf8');
  testEnv = await initializeTestEnvironment({
    projectId,
    firestore: { rules },
  });
});

beforeEach(async () => {
  await testEnv.clearFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

function db(uid) {
  return testEnv.authenticatedContext(uid).firestore();
}

async function seedTeam({ teamId = 'team-1', memberCount = 1, maxMembers = 4 } = {}) {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const firestore = context.firestore();
    await setDoc(doc(firestore, 'teams', teamId), {
      name: 'Cairn Builders',
      creatorId: 'creator',
      status: 'recruiting',
      maxMembers,
      memberCount,
      createdAt: new Date(),
      updatedAt: new Date(),
    });
    await setDoc(doc(firestore, 'teams', teamId, 'members', 'creator'), {
      uid: 'creator',
      role: 'creator',
      memberStatus: 'active',
      joinedAt: new Date(),
    });
  });
}

async function seedPendingRequest(teamId = 'team-1', applicantId = 'applicant') {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'teams', teamId, 'joinRequests', applicantId), {
      applicantId,
      displayName: 'Applicant',
      status: 'pending',
      message: 'I would like to join',
      createdAt: new Date(),
      updatedAt: new Date(),
    });
  });
}

test('creator can create a team and creator membership atomically', async () => {
  const firestore = db('creator');
  const teamRef = doc(firestore, 'teams', 'new-team');
  const memberRef = doc(firestore, 'teams', 'new-team', 'members', 'creator');
  const batch = writeBatch(firestore);

  batch.set(teamRef, {
    name: 'New Team',
    creatorId: 'creator',
    status: 'recruiting',
    maxMembers: 4,
    memberCount: 1,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  });
  batch.set(memberRef, {
    uid: 'creator',
    displayName: 'Creator',
    role: 'creator',
    memberStatus: 'active',
    joinedAt: serverTimestamp(),
  });

  await assertSucceeds(batch.commit());
});

test('applicant can create a pending request for an open team', async () => {
  await seedTeam();
  await assertSucceeds(setDoc(
    doc(db('applicant'), 'teams', 'team-1', 'joinRequests', 'applicant'),
    {
      applicantId: 'applicant',
      displayName: 'Applicant',
      status: 'pending',
      message: 'Please consider me',
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    },
  ));
});

test('creator can approve a request only with membership and capacity updated atomically', async () => {
  await seedTeam();
  await seedPendingRequest();
  const firestore = db('creator');
  const teamRef = doc(firestore, 'teams', 'team-1');
  const memberRef = doc(firestore, 'teams', 'team-1', 'members', 'applicant');
  const requestRef = doc(firestore, 'teams', 'team-1', 'joinRequests', 'applicant');

  await assertSucceeds(runTransaction(firestore, async (transaction) => {
    transaction.set(memberRef, {
      uid: 'applicant',
      displayName: 'Applicant',
      role: 'member',
      memberStatus: 'active',
      joinedAt: serverTimestamp(),
    });
    transaction.update(teamRef, {
      memberCount: 2,
      lastAddedMemberUid: 'applicant',
      updatedAt: serverTimestamp(),
    });
    transaction.update(requestRef, {
      status: 'accepted',
      decisionBy: 'creator',
      decisionAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    });
  }));

  await assertSucceeds(getDoc(doc(db('applicant'), 'teams', 'team-1', 'members', 'applicant')));
});

test('creator cannot increment memberCount without creating a valid member and accepting a request', async () => {
  await seedTeam();
  await assertFails(updateDoc(doc(db('creator'), 'teams', 'team-1'), {
    memberCount: 2,
    lastAddedMemberUid: 'applicant',
    updatedAt: serverTimestamp(),
  }));
});

test('creator cannot accept a request without atomically adding its member', async () => {
  await seedTeam();
  await seedPendingRequest();
  await assertFails(updateDoc(
    doc(db('creator'), 'teams', 'team-1', 'joinRequests', 'applicant'),
    {
      status: 'accepted',
      decisionBy: 'creator',
      decisionAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    },
  ));
});

test('applicant cannot approve their own join request', async () => {
  await seedTeam();
  await seedPendingRequest();
  await assertFails(updateDoc(
    doc(db('applicant'), 'teams', 'team-1', 'joinRequests', 'applicant'),
    {
      status: 'accepted',
      decisionBy: 'applicant',
      decisionAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    },
  ));
});

test('member cannot edit their own membership role or status', async () => {
  await seedTeam();
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'teams', 'team-1', 'members', 'member-1'), {
      uid: 'member-1',
      role: 'member',
      memberStatus: 'active',
      joinedAt: new Date(),
    });
  });
  await assertFails(updateDoc(
    doc(db('member-1'), 'teams', 'team-1', 'members', 'member-1'),
    { role: 'creator' },
  ));
});

test('join request is private to its applicant and team creator', async () => {
  await seedTeam();
  await seedPendingRequest();
  await assertFails(getDoc(
    doc(db('stranger'), 'teams', 'team-1', 'joinRequests', 'applicant'),
  ));
  await assertSucceeds(getDoc(
    doc(db('creator'), 'teams', 'team-1', 'joinRequests', 'applicant'),
  ));
});
