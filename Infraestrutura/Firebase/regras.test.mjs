import { before, after, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, collection, getDoc, getDocs, setDoc, deleteDoc, serverTimestamp, Timestamp, Bytes } from 'firebase/firestore';

assert.ok(process.env.FIRESTORE_EMULATOR_HOST, 'Execute somente pelo emulador, nunca contra produção.');
const projectId = 'demo-apoisvamo-sync';
let env;
const ativo = (extra = {}) => ({ schema: 1, revision: 1, payload: '{}', avatar: Bytes.fromUint8Array(new Uint8Array()), status: 'active', updatedAt: serverTimestamp(), expiresAt: null, ...extra });
const excluido = (extra = {}) => ativo({ revision: 0, payload: '', status: 'deleted', expiresAt: Timestamp.fromMillis(Date.now() + 48 * 3600 * 1000), ...extra });
const banco = (uid, verified = true) => env.authenticatedContext(uid, { email: `${uid}@example.invalid`, email_verified: verified }).firestore();
const ref = (db, uid = 'A') => doc(db, 'usuarios', uid);
const seed = async () => env.withSecurityRulesDisabled(async ctx => setDoc(ref(ctx.firestore()), ativo()));

before(async () => { env = await initializeTestEnvironment({ projectId, firestore: { rules: readFileSync('firestore.rules', 'utf8') } }); });
beforeEach(async () => { await env.clearFirestore(); });
after(async () => { await env.cleanup(); });

test('sem autenticação não lê nem grava dados pessoais', async () => {
  const db = env.unauthenticatedContext().firestore();
  await assertFails(getDoc(ref(db)));
  await assertFails(setDoc(ref(db), ativo()));
});
test('conta B não lê, grava ou exclui dados de A', async () => {
  await seed(); const db = banco('B');
  await assertFails(getDoc(ref(db)));
  await assertFails(setDoc(ref(db), ativo({ revision: 2 })));
  await assertFails(setDoc(ref(db), excluido()));
});
test('titular verificado cria, lê e atualiza com revisão crescente', async () => {
  const db = banco('A');
  await assertSucceeds(setDoc(ref(db), ativo()));
  await assertSucceeds(getDoc(ref(db)));
  await assertSucceeds(setDoc(ref(db), ativo({ revision: 2, payload: '{"alterado":true}' })));
  await assertFails(setDoc(ref(db), ativo({ revision: 2 })));
});
test('conta não verificada não cria nem atualiza conteúdo ativo', async () => {
  const db = banco('A', false);
  await assertFails(setDoc(ref(db), ativo()));
  await seed();
  await assertFails(setDoc(ref(db), ativo({ revision: 2 })));
});
test('não há listagem de usuários, nem mesmo pelo próprio titular', async () => {
  await seed();
  await assertFails(getDocs(collection(banco('A'), 'usuarios')));
});
test('catálogo e caminhos não previstos são fechados para o cliente', async () => {
  const db = banco('A');
  await assertFails(setDoc(doc(db, 'lugares', 'marco'), { nome: 'Alteração' }));
  await assertFails(getDoc(doc(db, 'outros', 'registro')));
  await assertFails(setDoc(doc(db, 'usuarios', 'A', 'privado', 'registro'), { valor: true }));
});
test('campos adicionais, schema incorreto e horário inventado são rejeitados', async () => {
  const db = banco('A');
  await assertFails(setDoc(ref(db), ativo({ admin: true })));
  await assertFails(setDoc(ref(db), ativo({ schema: 2 })));
  await assertFails(setDoc(ref(db), ativo({ updatedAt: Timestamp.fromMillis(0) })));
  await assertFails(setDoc(ref(db), ativo({ revision: 1.5 })));
});
test('limites do conteúdo e avatar são aplicados no servidor', async () => {
  const db = banco('A');
  await assertFails(setDoc(ref(db), ativo({ payload: 'x'.repeat(600001) })));
  await assertFails(setDoc(ref(db), ativo({ avatar: Bytes.fromUint8Array(new Uint8Array(200001)) })));
});
test('remoção física pelo cliente é negada para preservar a barreira de exclusão', async () => {
  await seed(); await assertFails(deleteDoc(ref(banco('A'))));
});
test('titular pode excluir mesmo sem verificação, sem deixar conteúdo pessoal na barreira', async () => {
  await seed(); const db = banco('A', false);
  await assertSucceeds(getDoc(ref(db)));
  await assertSucceeds(setDoc(ref(db), excluido()));
  const dados = (await getDoc(ref(db))).data();
  assert.equal(dados.payload, ''); assert.equal(dados.avatar.toUint8Array().length, 0);
});
test('conta em exclusão não pode ser recriada ou reativada por outro aparelho', async () => {
  const db = banco('A');
  await assertSucceeds(setDoc(ref(db), excluido()));
  await assertFails(setDoc(ref(db), ativo()));
  await assertFails(setDoc(ref(db), ativo({ revision: 2 })));
  await assertFails(setDoc(ref(db), excluido({ payload: 'dados restantes' })));
});
test('prazo da barreira não pode ser reduzido nem indefinido pelo cliente', async () => {
  const db = banco('A');
  await assertFails(setDoc(ref(db), excluido({ expiresAt: Timestamp.now() })));
  await assertFails(setDoc(ref(db), excluido({ expiresAt: Timestamp.fromMillis(Date.now() + 72 * 3600 * 1000) })));
});
