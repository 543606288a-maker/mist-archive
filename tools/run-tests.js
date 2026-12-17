/*
 * 本地测试运行脚本（Node.js）
 * ------------------------------------------------------------
 * 作用：用 DevEco Studio 自带的 TypeScript 编译器把 entry/src/main/ets 下的纯逻辑层
 * （model / data / engine / service，排除依赖 @kit.ArkData 的 PreferencesSaveStore）
 * 与 entry/src/test 下的 Hypium 用例源码转译为 CommonJS，然后在 Node 中通过一个
 * 轻量 Hypium 兼容层执行，用于在没有模拟器/真机的环境下验证核心业务逻辑。
 *
 * 真实的 Hypium 用例文件位于 entry/src/test/*.test.ets，可在 DevEco Studio 中直接运行；
 * 本脚本执行的就是同一份测试源码，不会改动任何断言。
 *
 * 用法：node tools/run-tests.js
 */
const fs = require('fs');
const path = require('path');
const Module = require('module');

const ROOT = path.resolve(__dirname, '..');
const ENTRY_MAIN = path.join(ROOT, 'entry', 'src', 'main', 'ets');
const ENTRY_TEST = path.join(ROOT, 'entry', 'src', 'test');
const OUT = path.join(ROOT, '.test-run');

function findTypeScript() {
  const candidates = [
    process.env.TS_PATH,
    process.env.DEVECO_SDK_HOME
      ? path.join(process.env.DEVECO_SDK_HOME, 'default', 'openharmony', 'ets', 'build-tools', 'ets-loader', 'node_modules', 'typescript')
      : null,
    'C:\\Program Files\\Huawei\\DevEco Studio\\sdk\\default\\openharmony\\ets\\build-tools\\ets-loader\\node_modules\\typescript',
    path.join(ROOT, 'node_modules', 'typescript')
  ].filter((p) => p && fs.existsSync(p));
  if (candidates.length === 0) {
    throw new Error('未找到 TypeScript 编译器，请设置 TS_PATH 或 DEVECO_SDK_HOME');
  }
  return require(candidates[0]);
}

function listFiles(dir, suffix) {
  let result = [];
  if (!fs.existsSync(dir)) {
    return result;
  }
  for (const name of fs.readdirSync(dir)) {
    const full = path.join(dir, name);
    const stat = fs.statSync(full);
    if (stat.isDirectory()) {
      result = result.concat(listFiles(full, suffix));
    } else if (name.endsWith(suffix)) {
      result.push(full);
    }
  }
  return result;
}

const ts = findTypeScript();

function transpile(srcFile, dstFile) {
  const source = fs.readFileSync(srcFile, 'utf8');
  const output = ts.transpileModule(source, {
    fileName: srcFile.replace(/\.ets$/, '.ts'),
    compilerOptions: {
      target: ts.ScriptTarget.ES2019,
      module: ts.ModuleKind.CommonJS,
      esModuleInterop: true,
      removeComments: false
    }
  });
  fs.mkdirSync(path.dirname(dstFile), { recursive: true });
  fs.writeFileSync(dstFile, output.outputText, 'utf8');
}

function prepare() {
  fs.rmSync(OUT, { recursive: true, force: true });
  // 1. 仅转译不依赖 @kit 的纯逻辑源码
  const coreDirs = ['model', 'data', 'engine', 'service'];
  for (const dir of coreDirs) {
    for (const file of listFiles(path.join(ENTRY_MAIN, dir), '.ets')) {
      if (file.endsWith('PreferencesSaveStore.ets')) {
        continue;
      }
      const rel = path.relative(ENTRY_MAIN, file).replace(/\.ets$/, '.js');
      transpile(file, path.join(OUT, 'entry', 'src', 'main', 'ets', rel));
    }
  }
  // 2. 转译测试源码（同一份 Hypium 用例）
  for (const file of listFiles(ENTRY_TEST, '.ets')) {
    const rel = path.relative(ENTRY_TEST, file).replace(/\.ets$/, '.js');
    transpile(file, path.join(OUT, 'entry', 'src', 'test', rel));
  }
  // 3. 写入轻量 Hypium 兼容层
  const hypiumDir = path.join(OUT, 'node_modules', '@ohos', 'hypium');
  fs.mkdirSync(hypiumDir, { recursive: true });
  fs.writeFileSync(path.join(hypiumDir, 'package.json'), JSON.stringify({ name: '@ohos/hypium', version: '1.0.21-shim', main: 'index.js' }));
  fs.writeFileSync(path.join(hypiumDir, 'index.js'), `
const tests = globalThis.__mistTests || (globalThis.__mistTests = []);
let currentSuite = '';
function describe(name, fn) {
  const prev = currentSuite;
  currentSuite = name;
  fn();
  currentSuite = prev;
}
function it(name, flag, fn) {
  tests.push({ suite: currentSuite, name, fn: fn || flag });
}
class AssertionError extends Error {}
function expect(actual) {
  return {
    assertEqual(expected) {
      if (actual !== expected) throw new AssertionError('期望 ' + JSON.stringify(expected) + '，实际 ' + JSON.stringify(actual));
    },
    assertNotEqual(expected) {
      if (actual === expected) throw new AssertionError('不应等于 ' + JSON.stringify(expected));
    },
    assertTrue() {
      if (actual !== true) throw new AssertionError('期望 true，实际 ' + JSON.stringify(actual));
    },
    assertFalse() {
      if (actual !== false) throw new AssertionError('期望 false，实际 ' + JSON.stringify(actual));
    },
    assertContain(sub) {
      const ok = typeof actual === 'string' ? actual.includes(sub) : Array.isArray(actual) && actual.includes(sub);
      if (!ok) throw new AssertionError('期望包含 ' + JSON.stringify(sub) + '，实际 ' + JSON.stringify(actual));
    },
    assertUndefined() {
      if (actual !== undefined) throw new AssertionError('期望 undefined，实际 ' + JSON.stringify(actual));
    }
  };
}
function noop() {}
module.exports = { describe, it, expect, beforeAll: noop, beforeEach: noop, afterEach: noop, afterAll: noop, beforeItSpecified: noop, afterItSpecified: noop };
`);
}

function runTest(test) {
  return new Promise((resolve, reject) => {
    let settled = false;
    const finish = (err) => {
      if (settled) return;
      settled = true;
      clearTimeout(timer);
      if (err) reject(err); else resolve();
    };
    const timer = setTimeout(() => finish(new Error('测试超时（5000ms）')), 5000);
    try {
      if (test.fn.length >= 1) {
        const maybe = test.fn((err) => finish(err instanceof Error ? err : (err ? new Error(String(err)) : null)));
        if (maybe && typeof maybe.then === 'function') {
          maybe.then(() => finish(), (e) => finish(e));
        }
      } else {
        const maybe = test.fn();
        if (maybe && typeof maybe.then === 'function') {
          maybe.then(() => finish(), (e) => finish(e));
        } else {
          finish();
        }
      }
    } catch (e) {
      finish(e);
    }
  });
}

async function main() {
  prepare();
  globalThis.__mistTests = [];
  const listModule = require(path.join(OUT, 'entry', 'src', 'test', 'List.test.js'));
  (listModule.default || listModule)();
  const tests = globalThis.__mistTests;
  let passed = 0;
  let failed = 0;
  let lastSuite = '';
  const startedAt = Date.now();
  console.log('迷雾档案 · 核心逻辑自动化测试（Hypium 用例源码 / Node 校验执行）');
  console.log('用例目录：entry/src/test    运行时间：' + new Date().toISOString());
  console.log('------------------------------------------------------------');
  for (const test of tests) {
    if (test.suite !== lastSuite) {
      lastSuite = test.suite;
      console.log('[' + lastSuite + ']');
    }
    try {
      const t0 = Date.now();
      await runTest(test);
      passed++;
      console.log('  ✓ ' + test.name + '  (' + (Date.now() - t0) + 'ms)');
    } catch (e) {
      failed++;
      console.log('  ✗ ' + test.name + '  ->  ' + (e && e.message ? e.message : String(e)));
      if (process.env.DEBUG_TESTS === '1' && e && e.stack) {
        console.log(e.stack.split('\n').slice(0, 5).map((line) => '      ' + line).join('\n'));
      }
    }
  }
  console.log('------------------------------------------------------------');
  console.log('总计：' + tests.length + ' 条    通过：' + passed + '    失败：' + failed + '    耗时：' + (Date.now() - startedAt) + 'ms');
  if (failed > 0) {
    process.exitCode = 1;
  }
}

main().catch((e) => {
  console.error('运行器异常：', e);
  process.exitCode = 1;
});