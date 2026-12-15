// Runs or syntax-checks Lua files with fengari (Lua 5.3 written in JavaScript),
// so the tests need nothing but Node. WoW runs Lua 5.1: keep the addon to the
// common subset (no goto, no integer division, no utf8 library).
//
// Usage:
//   node tools/run-lua.js check [file.lua ...]   syntax check (default: every
//                                                .lua in the root and tests/)
//   node tools/run-lua.js run file.lua ...       run each file; a test fails by
//                                                erroring or calling os.exit(non-zero)
const fs = require('fs');
const path = require('path');
const { lua, lauxlib, lualib, to_luastring, to_jsstring } = require('fengari');

const [, , mode, ...args] = process.argv;
if (mode !== 'check' && mode !== 'run') {
  console.error('usage: node tools/run-lua.js check [file.lua ...] | run file.lua ...');
  process.exit(2);
}

const root = path.resolve(__dirname, '..');
let files = args;
if (mode === 'check' && files.length === 0) {
  for (const dir of [root, path.join(root, 'tests')]) {
    for (const name of fs.readdirSync(dir).sort()) {
      if (name.endsWith('.lua')) files.push(path.relative(root, path.join(dir, name)));
    }
  }
}
if (files.length === 0) {
  console.error('no Lua files given');
  process.exit(2);
}

// Tests end with os.exit(code). Turn that into an error carrying the code, so
// one process can run several test files.
const EXIT_SHIM = `
  os.exit = function(code)
    if code == nil or code == true then code = 0 elseif code == false then code = 1 end
    error({ exitCode = code }, 0)
  end
`;

function exitCodeOf(L) {
  if (lua.lua_type(L, -1) !== lua.LUA_TTABLE) return null;
  lua.lua_getfield(L, -1, to_luastring('exitCode'));
  const code = lua.lua_isnumber(L, -1) ? lua.lua_tonumber(L, -1) : null;
  lua.lua_pop(L, 1);
  return code;
}

// fengari's io library cannot read files, so tests get the addon's file
// lists as globals instead:
//   TOC_FILES       the .lua lines of the root's .toc file, in load order
//   ROOT_LUA_FILES  every .lua file in the root, sorted
//   TEXTURE_FILES   every file in Textures/, sorted
function tocFiles() {
  const tocs = fs.readdirSync(root).filter((name) => name.endsWith('.toc'));
  if (tocs.length !== 1) throw new Error(`expected one .toc file in the root, found ${tocs.length}`);
  return fs.readFileSync(path.join(root, tocs[0]), 'utf8').split(/\r?\n/)
    .map((line) => line.trim())
    .filter((line) => line.endsWith('.lua') && !line.startsWith('#'));
}

function setStringList(L, name, list) {
  lua.lua_createtable(L, list.length, 0);
  list.forEach((item, i) => {
    lua.lua_pushstring(L, to_luastring(item));
    lua.lua_rawseti(L, -2, i + 1);
  });
  lua.lua_setglobal(L, to_luastring(name));
}

process.chdir(root); // tests load the addon with paths relative to the root
let failed = 0;
for (const file of files) {
  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  let status;
  if (mode === 'check') {
    status = lauxlib.luaL_loadfile(L, to_luastring(file));
  } else {
    lauxlib.luaL_dostring(L, to_luastring(EXIT_SHIM));
    setStringList(L, 'TOC_FILES', tocFiles());
    setStringList(L, 'ROOT_LUA_FILES', fs.readdirSync(root).filter((name) => name.endsWith('.lua')).sort());
    setStringList(L, 'TEXTURE_FILES', fs.readdirSync(path.join(root, 'Textures')).sort());
    status = lauxlib.luaL_dofile(L, to_luastring(file));
  }

  if (status === lua.LUA_OK) {
    console.log(`ok    ${file}`);
    continue;
  }
  const code = exitCodeOf(L);
  if (code === 0) {
    console.log(`ok    ${file}`);
  } else if (code !== null) {
    failed++;
    console.log(`FAIL  ${file} (exit ${code})`);
  } else {
    failed++;
    const message = lua.lua_tostring(L, -1);
    console.log(`FAIL  ${file}: ${message ? to_jsstring(message) : 'error'}`);
  }
}
process.exit(failed > 0 ? 1 : 0);
