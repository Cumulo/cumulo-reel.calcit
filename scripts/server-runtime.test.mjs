import assert from 'node:assert/strict';
import { execFileSync, spawn } from 'node:child_process';
import { once } from 'node:events';
import { copyFile, mkdir, mkdtemp, readFile, readdir, rm, symlink } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import test from 'node:test';
import WebSocket from 'ws';

const projectRoot = fileURLToPath(new URL('../', import.meta.url));
const sharedTests = join(projectRoot, '.calcit/calcit-tests');
const replayDefinitions = (snapshot, ...filters) => execFileSync(process.execPath, [
  join(sharedTests, 'scripts/run-core-tests.mjs'), '--snapshot', snapshot,
  '--entry', 'server', '--backend', 'native,js',
  '--exclusions', join(sharedTests, 'scripts/core-tests-exclusions.cirru'),
  '--support-matrix', join(sharedTests, 'docs/installation/wasm-support.md'), ...filters,
], { cwd: projectRoot, stdio: 'inherit', timeout: 120000 });

test('component Map reads preserve host rejection, cursor identity and nil-state fallback', async () => {
  const login = await import('../js-out/cumulo-reel.app.comp.login.mjs');
  const container = await import('../js-out/cumulo-reel.app.comp.container.mjs');
  const protocol = await import('../js-out/cumulo-reel.app.protocol.mjs');
  const $tag = name => Symbol.for(`:${name}`);
  const invalidMaps = [null, undefined, false, 7, 'invalid', [], {}];
  for (const value of invalidMaps) assert.throws(() => login.comp_login(value), /map|Does not support `&get` on this type|Cannot read properties of|is not a function/i);

  const cursor = [$tag('login'), 'panel', 7];
  const states = new Map([[$tag('cursor'), cursor], [$tag('extra'), 'preserved']]);
  const inputs = [];
  const visit = node => {
    if (!node || typeof node !== 'object') return;
    if (node.tag === 'component') {
      const tree = node.fields[0].tree;
      if (tree && tree.tag === 'some') visit(tree.fields[0]);
      return;
    }
    if (node.tag === 'element') {
      const el = node.fields[0];
      if (el.name === $tag('input')) inputs.push(el);
      for (const pair of el.children ?? []) {
        const child = pair.node;
        if (child && child.tag === 'some') visit(child.fields[0]);
      }
    }
  };
  const compTree = comp => {
    assert.equal(comp.tree.tag, 'some');
    return comp.tree.fields[0];
  };
  visit(compTree(login.comp_login(states)));
  assert.equal(inputs.length, 2);
  const inputValues = () => inputs.map(input => {
    const found = (input.attrs ?? []).find(pair => pair[0] === $tag('value'));
    return found ? found[1] : undefined;
  });
  assert.deepEqual(inputValues(), ['', '']);
  const data = new Map([[$tag('username'), 'seed-user'], [$tag('password'), 'seed-password']]);
  inputs.length = 0;
  const statesWithData = new Map([...states, [$tag('data'), data]]);
  visit(compTree(login.comp_login(statesWithData)));
  assert.equal(inputs.length, 2);
  assert.deepEqual(inputValues(), ['seed-user', 'seed-password']);

  const action = protocol.parse_client_action(':: :states ([] :login) ({})');
  assert.equal(action.tag, 'err');
  assert.equal(action.fields[0], 'Unknown client operation',
    'local state operations must never become accepted wire operations');
  const noneStore = Object.freeze({ __enum: 'calcit.core/Option', tag: 'none', fields: [] });
  assert.doesNotThrow(() => container.comp_container(7, noneStore), 'the offline branch does not inspect states');
});

test('protocol definition tests replay on native and fresh generated JS', async () => {
  const project = fileURLToPath(new URL('../', import.meta.url));
  const fixture = await mkdtemp(join(tmpdir(), 'cumulo-reel-protocol-'));
  const snapshot = join(fixture, 'calcit.cirru');
  const binary = process.env.CALCIT_BIN ?? 'calcit';
  const run = (...args) => execFileSync(binary, [snapshot, ...args], {
    cwd: project, encoding: 'utf8', timeout: 60000, stdio: 'pipe',
  });
  try {
    await copyFile(join(project, 'calcit.cirru'), snapshot);
    await copyFile(join(project, 'deps.cirru'), join(fixture, 'deps.cirru'));
    await symlink(join(project, '.calcit'), join(fixture, '.calcit'), 'dir');
    await symlink(join(project, 'node_modules'), join(fixture, 'node_modules'), 'dir');
    const defaultOutput = join(fixture, 'default-entry-out');
    run('--emit-path', defaultOutput);
    assert.ok((await readFile(join(defaultOutput, 'cumulo-reel.app.client.mjs'))).length > 0,
      'the default command must compile the browser entry without requiring a js subcommand');
    const targets = ['apply-server-patch', 'receive-server-patch!', 'parse-client-action', 'decode-open', 'decode-field']
      .map((name) => `cumulo-reel.app.protocol/${name}`);
    const tests = targets.flatMap((target) => {
      const response = JSON.parse(run('query', 'def', target, '--format', 'json'));
      return response.data.tests.filter((definition) => definition.tags.includes('protocol'));
    });
    const names = new Set(tests.map((definition) => definition.name));
    for (const name of ['restores-initial-edn-snapshot', 'restores-incremental-edn-patch',
      'publishes-valid-edn-snapshot', 'rejects-partially-applied-invalid-patch', 'rejects-invalid-operation-payload',
      'accepts-anonymous-sign-up', 'rejects-extra-and-missing-action-payload',
      'preserves-opaque-router-data', 'preserves-number-result-type', 'preserves-typed-map-value',
      'preserves-nullable-map-value', 'rejects-missing-field', 'keeps-decoder-error-context']) {
      assert.ok(names.has(name), `Missing shared protocol contract: ${name}`);
    }
    replayDefinitions(snapshot, '--tag', 'protocol');

    // The same helper must reject a decoder whose input contradicts the Map value type.
    const probe = (value) => ['defn', 'field-decoder-type-probe', [],
      ['decode-field', ['{}', [':name', value]], ':name', 'string-only-field-decoder'], '&unit'];
    const apply = operations => {
      const args = ['edit', 'transaction', '--code', JSON.stringify(operations), '--format', 'json'];
      const preview = JSON.parse(run(...args, '--dry-run'));
      run(...args, '--expect-revision', preview.scoped_revision);
    };
    apply([
      ['edit', 'def', 'cumulo-reel.app.protocol/string-only-field-decoder', '--input-format', 'json-ast', '--code',
        JSON.stringify(['defn', 'string-only-field-decoder', ['value'], ['Result', ':ok', 'value']])],
      ['edit', 'schema', 'cumulo-reel.app.protocol/string-only-field-decoder', '--input-format', 'cirru', '--code',
        "quote $ :: 'Fn $ {} (:args $ [] 'String) (:return $ :: 'Result 'String 'String)"],
      ['edit', 'def', 'cumulo-reel.app.protocol/field-decoder-type-probe', '--input-format', 'json-ast', '--code', JSON.stringify(probe('|Ada'))],
      ['edit', 'schema', 'cumulo-reel.app.protocol/field-decoder-type-probe', '--input-format', 'cirru', '--code',
        "quote $ :: 'Fn $ {} (:args $ []) (:return 'Unit)"],
    ]);
    const checkProbe = () => run('--entry', 'server', '--init-fn', 'cumulo-reel.app.protocol/field-decoder-type-probe',
      '--reload-fn', 'cumulo-reel.app.protocol/field-decoder-type-probe', '--check-only');
    checkProbe();
    apply([['edit', 'def', 'cumulo-reel.app.protocol/field-decoder-type-probe', '--overwrite',
      '--input-format', 'json-ast', '--code', JSON.stringify(probe('41'))]]);
    assert.throws(checkProbe, (error) => {
      const diagnostic = `${error.stdout ?? ''}\n${error.stderr ?? ''}`;
      assert.match(diagnostic, /decode-field/);
      assert.match(diagnostic, /string/i);
      assert.match(diagnostic, /number/i);
      return true;
    });
  } finally {
    await rm(fixture, { recursive: true, force: true });
  }
});


test('partition chains replay original atomicity contracts on fresh generated JS', async () => {
  const project = fileURLToPath(new URL('../', import.meta.url));
  const fixtureRoot = join(project, '.calcit');
  await mkdir(fixtureRoot, { recursive: true });
  const fixture = await mkdtemp(join(fixtureRoot, 'partition-apply-'));
  const snapshot = join(fixture, 'calcit.cirru');
  const binary = process.env.CALCIT_BIN ?? 'calcit';
  const run = (...args) => execFileSync(binary, [snapshot, ...args], {
    cwd: project, encoding: 'utf8', timeout: 60000, stdio: 'pipe',
  });
  const original = await readFile(join(project, 'calcit.cirru'));
  try {
    await copyFile(join(project, 'calcit.cirru'), snapshot);
    await copyFile(join(project, 'deps.cirru'), join(fixture, 'deps.cirru'));
    await symlink(join(project, '.calcit'), join(fixture, '.calcit'), 'dir');
    await symlink(join(project, 'node_modules'), join(fixture, 'node_modules'), 'dir');
    run('docs', 'agents', '--contract');
    const response = JSON.parse(run('query', 'def', 'cumulo-reel.partition/apply-partition-deltas', '--format', 'json'));
    const tests = response.data.tests.filter(definition => definition.tags.includes('partition'));
    for (const name of ['atomic-chain-application', 'late-failure-and-final-only-decode']) {
      assert.ok(tests.some(definition => definition.name === name), `Missing partition contract: ${name}`);
    }
    replayDefinitions(snapshot, '--target', 'cumulo-reel.partition/apply-partition-deltas', '--tag', 'partition');

    // Replay the attached display and wire-boundary contracts without changing their ASTs.
    const memberTargets = ['member-display-name', 'decode-member-names']
      .map(name => `cumulo-reel.app.comp.profile/${name}`);
    const memberTests = memberTargets.flatMap(target =>
      JSON.parse(run('query', 'def', target, '--format', 'json')).data.tests);
    assert.equal(memberTests.length, 7, 'Expected every member display and wire-boundary case');
    replayDefinitions(snapshot, ...memberTargets.flatMap(target => ['--target', target]));
  } finally {
    await rm(fixture, { recursive: true, force: true });
    assert.deepEqual(await readFile(join(project, 'calcit.cirru')), original);
  }
});

import {
  each_$x_ as eachClient,
  send_$x_ as send,
  serve_$x_ as serve,
  server_options as serverOptions,
} from '../js-server-out/cumulo-reel.app.server-ws.mjs';
import * as serverCore from '../js-server-out/calcit.core.mjs';

async function waitFor(predicate, label) {
  for (let attempt = 0; attempt < 100; attempt += 1) {
    if (predicate()) return;
    await new Promise((resolve) => setTimeout(resolve, 10));
  }
  assert.fail(`Timed out waiting for ${label}`);
}

test('bare reconnect dispatch creates a local WebSocket client', () => {
  const source = `
    import assert from 'node:assert/strict';
    import * as c from './js-out/calcit.core.mjs';
    const url = new URL('http://127.0.0.1/');
    globalThis.location = {
      href: url.href, origin: url.origin, protocol: url.protocol, host: url.host,
      hostname: url.hostname, port: url.port, pathname: url.pathname, search: url.search, hash: url.hash,
      assign() {}, replace() {}, reload() {},
    };
    globalThis.document = {
      visibilityState: 'visible', querySelector: () => ({}),
      createElement: () => ({ getContext: () => ({}) }),
      addEventListener() {}, removeEventListener() {},
    };
    globalThis.window = {
      innerWidth: 1024, innerHeight: 768, devicePixelRatio: 1,
      document: globalThis.document, location: globalThis.location,
      onbeforeunload() {}, matchMedia: () => ({ matches: false, addEventListener() {}, removeEventListener() {} }),
      addEventListener() {}, removeEventListener() {}, postMessage() {}, open: () => null,
    };
    let opened = 0;
    globalThis.WebSocket = class {
      readyState = 0;
      onopen = null; onclose = null; onerror = null; onmessage = null;
      constructor() { opened += 1; }
      send() { assert.fail('reconnect must not send a wire operation'); }
      close() {}
    };
    const client = await import('./js-out/cumulo-reel.app.client.mjs');
    client.dispatch_op$bang(Object.freeze({ __enum: 'cumulo-reel.schema/Op', tag: 'effect/connect', fields: [] }));
    assert.equal(opened, 1);
    const ws = await import('./js-out/ws-edn.client.mjs');
    const active = ws._$starglobal_client.value;
    if (active && active.tag === 'some') ws.client_close$bang(active.fields[0]);
  `;
  execFileSync(process.execPath, ['--input-type=module', '-e', source], { cwd: projectRoot, timeout: 5000 });
});

test('WebSocket adapter handles text, binary, broadcast, disconnect, and reconnect', async (context) => {
  assert.deepEqual(serverOptions(0, serverCore.nil__GT_option(null)), { port: 0 },
    'an omitted bind address must preserve the original host-default options');
  assert.deepEqual(serverOptions(0, serverCore.nil__GT_option('127.0.0.1')), { port: 0, host: '127.0.0.1' });
  assert.throws(() => serverOptions(0, serverCore.nil__GT_option('')),
    error => error.message === 'WSS_BIND_ADDRESS must not be empty');
  const previousBind = process.env.WSS_BIND_ADDRESS;
  context.after(() => {
    if (previousBind === undefined) delete process.env.WSS_BIND_ADDRESS;
    else process.env.WSS_BIND_ADDRESS = previousBind;
  });
  if (process.env.CI === 'true') {
    // Exercise the default listener only on the isolated CI runner, never on a developer machine.
    delete process.env.WSS_BIND_ADDRESS;
    const defaultServer = serve(0, () => {});
    try {
      await once(defaultServer, 'listening');
      assert.equal(defaultServer.options.host, null, 'serve must retain ws port-only default options');
      assert.ok(['::', '0.0.0.0'].includes(defaultServer.address().address),
        'an absent environment variable must keep the original host-default listener');
      console.info('CI-only absent WSS_BIND_ADDRESS integration passed');
    } finally {
      await new Promise(resolve => defaultServer.close(resolve));
    }
  } else {
    console.info('Default wildcard listener integration is CI-only; local configuration assertions ran above');
  }
  process.env.WSS_BIND_ADDRESS = '127.0.0.1';
  const events = [];
  const formatEvent = (event) => {
    if (event && typeof event === 'object' && typeof event.tag === 'string' && Array.isArray(event.fields)) {
      const rendered = event.fields.map((f) => (typeof f === 'string' ? `|${f}` : String(f))).join(' ');
      return `(:${event.tag}${rendered ? ' ' + rendered : ''})`;
    }
    return String(event);
  };
  const server = serve(0, (event) => events.push(formatEvent(event)));
  const sockets = [];
  try {
    await once(server, 'listening');
    assert.equal(server.address().address, '127.0.0.1', 'the actual socket must bind only to loopback');
    const url = `ws://127.0.0.1:${server.address().port}`;
    const first = new WebSocket(url);
    sockets.push(first);
    const received = [];
    first.on('message', (value) => received.push(String(value)));
    await once(first, 'open');
    await waitFor(() => events.some((event) => event.includes(':connect 1)')), 'first connection');

    first.send('hello');
    await waitFor(() => events.some((event) => event.includes(':message 1 |hello)')), 'text message');
    first.send(Buffer.from([1, 2, 3]));
    await waitFor(() => events.some((event) => event.includes(':blob 1)')), 'binary message');

    const active = [];
    eachClient((sid) => {
      active.push(sid);
      send(sid, 'broadcast');
    });
    assert.deepEqual(active, [1]);
    await waitFor(() => received.includes('broadcast'), 'broadcast');

    first.close();
    await once(first, 'close');
    await waitFor(() => events.some((event) => event.includes(':disconnect 1)')), 'first disconnect');
    const afterClose = [];
    eachClient((sid) => afterClose.push(sid));
    assert.deepEqual(afterClose, []);

    const second = new WebSocket(url);
    sockets.push(second);
    await once(second, 'open');
    await waitFor(() => events.some((event) => event.includes(':connect 2)')), 'reconnection');
    second.close();
    await once(second, 'close');
    await waitFor(() => events.some((event) => event.includes(':disconnect 2)')), 'second disconnect');
    assert.equal(events.filter((event) => event.includes(':disconnect 1)')).length, 1);
    assert.equal(events.filter((event) => event.includes(':disconnect 2)')).length, 1);
  } finally {
    for (const socket of sockets) socket.terminate();
    await new Promise((resolve) => server.close(resolve));
  }
});

test('WebSocket bind failure exits with a nonzero status', async () => {
  const adapterUrl = new URL('../js-server-out/cumulo-reel.app.server-ws.mjs', import.meta.url).href;
  const source = `
    import { once } from 'node:events';
    import { serve_$x_ } from ${JSON.stringify(adapterUrl)};
    const first = serve_$x_(0, () => {});
    await once(first, 'listening');
    serve_$x_(first.address().port, () => {});
  `;
  const result = await new Promise((resolve, reject) => {
    const child = spawn(process.execPath, ['--input-type=module', '-e', source], {
      stdio: ['ignore', 'ignore', 'pipe'],
      env: { ...process.env, WSS_BIND_ADDRESS: '127.0.0.1' },
    });
    let stderr = '';
    child.stderr.setEncoding('utf8');
    child.stderr.on('data', (chunk) => { stderr += chunk; });
    child.on('error', reject);
    const timeout = setTimeout(() => child.kill('SIGKILL'), 5000);
    child.on('close', (code, signal) => {
      clearTimeout(timeout);
      resolve({ code, signal, stderr });
    });
  });
  assert.equal(result.signal, null, result.stderr);
  assert.equal(result.code, 1, result.stderr);
  assert.match(result.stderr, /WebSocket-server-error:/);
});

test('server persistence writes storage and a dated backup', async () => {
  const originalCwd = process.cwd();
  const temporaryDir = await mkdtemp(join(tmpdir(), 'cumulo-reel-persist-'));
  try {
    process.chdir(temporaryDir);
    const { persist_db_$x_: persist, dispatch_$x_: dispatch } = await import('../js-server-out/cumulo-reel.app.server.mjs');
    const { parse_cirru_edn: parse } = await import('@calcit/procs');
    assert.equal(dispatch(parse(':: :session/connect'), 71), undefined, 'state-changing dispatch must return Unit, not the new ReelState');
    assert.equal(dispatch(parse(':: :effect/persist'), 71), undefined, 'the persistence branch must also return Unit');
    assert.equal(persist(), undefined);
    const storage = await readFile('storage.cirru', 'utf8');
    assert.match(storage, /Database/);
    const months = await readdir('backups');
    assert.equal(months.length, 1);
    const files = await readdir(join('backups', months[0]));
    assert.equal(files.length, 1);
    assert.equal(await readFile(join('backups', months[0], files[0]), 'utf8'), storage);
  } finally {
    process.chdir(originalCwd);
    await rm(temporaryDir, { recursive: true, force: true });
  }
});

test('server entry unwraps the configured port and persists on SIGINT', async () => {
  const temporaryDir = await mkdtemp(join(tmpdir(), 'cumulo-reel-entry-'));
  const entryUrl = new URL('../js-server-out/cumulo-reel.app.server.mjs', import.meta.url).href;
  const child = spawn(process.execPath, ['--input-type=module', '-e',
    `const app = await import(${JSON.stringify(entryUrl)}); app.main_$x_(); process.stdout.write('server-entry-ready\\n');`], {
    cwd: temporaryDir,
    env: { ...process.env, mode: 'release', port: '0', WSS_BIND_ADDRESS: '127.0.0.1' },
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  let stdout = '';
  let stderr = '';
  child.stdout.setEncoding('utf8');
  child.stderr.setEncoding('utf8');
  child.stdout.on('data', (chunk) => { stdout += chunk; });
  child.stderr.on('data', (chunk) => { stderr += chunk; });
  const closed = once(child, 'close');
  const timeout = setTimeout(() => child.kill('SIGKILL'), 5000);
  try {
    await waitFor(() => stdout.includes('Server started on port:0'), 'server entry startup');
    // The startup log precedes SIGINT handler registration; wait for main! to return.
    await waitFor(() => stdout.includes('server-entry-ready\n'), 'server entry signal handler readiness');
    child.kill('SIGINT');
    const [code, signal] = await closed;
    assert.equal(signal, null, stderr);
    assert.equal(code, 0, stderr);
    assert.match(await readFile(join(temporaryDir, 'storage.cirru'), 'utf8'), /Database/);
    assert.doesNotMatch(stderr, /expected 0 params|ERR_INVALID_ARG_VALUE/);
  } finally {
    clearTimeout(timeout);
    if (child.exitCode === null && child.signalCode === null) child.kill('SIGKILL');
    await closed;
    await rm(temporaryDir, { recursive: true, force: true });
  }
});
