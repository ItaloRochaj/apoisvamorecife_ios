import { test, after } from 'node:test';
import assert from 'node:assert/strict';
import { initializeApp, deleteApp } from 'firebase/app';
import {
  getAuth, connectAuthEmulator, createUserWithEmailAndPassword, updateProfile,
  sendEmailVerification, applyActionCode, reload, signOut, signInWithEmailAndPassword,
  sendPasswordResetEmail, verifyPasswordResetCode, confirmPasswordReset,
  reauthenticateWithCredential, EmailAuthProvider, deleteUser
} from 'firebase/auth';

// Endpoints fixos locais e projeto demo: esta suíte nunca usa a configuração de produção.
const projectId = 'demo-apoisvamo-qa';
const endpoint = 'http://127.0.0.1:9099';
const app = initializeApp({ projectId, apiKey: 'fake-api-key' }, 'integracao-local-' + Date.now());
const auth = getAuth(app);
connectAuthEmulator(auth, endpoint, { disableWarnings: true });
const emailA = `qa.automacao.a.${Date.now()}@example.invalid`;
const emailB = `qa.automacao.b.${Date.now()}@example.invalid`;
const senha = 'RecifeTeste!2026';
const novaSenha = 'RecifeNova!2026';
let a, b;

async function codigo(email, tipo) {
  const response = await fetch(`${endpoint}/emulator/v1/projects/${projectId}/oobCodes`);
  assert.equal(response.status, 200);
  const dados = await response.json();
  const item = dados.oobCodes.filter(x => x.email === email && x.requestType === tipo).at(-1);
  assert.ok(item, `Código local ${tipo} não encontrado`);
  return item.oobCode;
}

test('fluxo local completo de cadastro, confirmação, recuperação e exclusão', async t => {
  await t.test('cadastro cria conta não verificada e salva nome', async () => {
    const resultado = await createUserWithEmailAndPassword(auth, emailA, senha);
    a = resultado.user;
    await updateProfile(a, { displayName: 'Pessoa A Automação QA' });
    assert.equal(a.emailVerified, false);
    assert.equal(a.displayName, 'Pessoa A Automação QA');
  });
  await t.test('cadastro duplicado é rejeitado', async () => {
    await assert.rejects(createUserWithEmailAndPassword(auth, emailA, senha), e => e.code === 'auth/email-already-in-use');
  });
  await t.test('confirmação local é emitida, aplicada e recarregada', async () => {
    await sendEmailVerification(a);
    const oobCode = await codigo(emailA, 'VERIFY_EMAIL');
    await applyActionCode(auth, oobCode);
    await reload(a);
    assert.equal(a.emailVerified, true);
  });
  await t.test('saída e novo login preservam identidade e confirmação', async () => {
    const uid = a.uid;
    await signOut(auth);
    assert.equal(auth.currentUser, null);
    const resultado = await signInWithEmailAndPassword(auth, emailA, senha);
    a = resultado.user;
    assert.equal(a.uid, uid);
    assert.equal(a.emailVerified, true);
  });
  await t.test('recuperação local permite definir senha nova', async () => {
    await sendPasswordResetEmail(auth, emailA);
    const oobCode = await codigo(emailA, 'PASSWORD_RESET');
    assert.equal(await verifyPasswordResetCode(auth, oobCode), emailA);
    await confirmPasswordReset(auth, oobCode, novaSenha);
    await signOut(auth);
    await assert.rejects(signInWithEmailAndPassword(auth, emailA, senha));
    a = (await signInWithEmailAndPassword(auth, emailA, novaSenha)).user;
    assert.equal(a.email, emailA);
    await assert.rejects(confirmPasswordReset(auth, oobCode, novaSenha), e => e.code === 'auth/invalid-action-code');
  });
  await t.test('conta B tem UID diferente e troca de login não mistura identidade', async () => {
    const uidA = a.uid;
    b = (await createUserWithEmailAndPassword(auth, emailB, senha)).user;
    assert.notEqual(b.uid, uidA);
    await signOut(auth);
    a = (await signInWithEmailAndPassword(auth, emailA, novaSenha)).user;
    assert.equal(a.uid, uidA);
  });
  await t.test('senha incorreta não autoriza reautenticação para exclusão', async () => {
    await assert.rejects(reauthenticateWithCredential(a, EmailAuthProvider.credential(emailA, senha)));
    await reload(a);
    assert.equal(a.email, emailA);
  });
  await t.test('exclusão após reautenticação remove A e preserva B', async () => {
    await reauthenticateWithCredential(a, EmailAuthProvider.credential(emailA, novaSenha));
    await deleteUser(a);
    assert.equal(auth.currentUser, null);
    await assert.rejects(signInWithEmailAndPassword(auth, emailA, novaSenha));
    b = (await signInWithEmailAndPassword(auth, emailB, senha)).user;
    assert.equal(b.email, emailB);
    await deleteUser(b);
  });
});

after(async () => { await deleteApp(app); });
