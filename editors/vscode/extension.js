// ==============================================================================
// FONDI 0.0.01 LANGUAGE VS CODE EXTENSION (editors/vscode/extension.js)
// Bilingual LSP Client & Language Feature Engine
// Zero-Dependency Node.js Implementation
// ==============================================================================

'use strict';

const vscode = require('vscode');
const cp = require('child_process');
const path = require('path');
const fs = require('fs');

const SUPPORTED_LANGUAGES = ['fondi'];
const FILE_EXT_REGEX = /\.(fd|fondi|ফন্দি|lp|fondi|ফন্দি)$/;

// ─── Bilingual Built-in Knowledge Base ────────────────────────────────────────
// WHY: Immediate offline fallback ensuring documentation & autocomplete even
// when native fondi-lsp is recompiling or running in headless containers.

const BILINGUAL_DOCS = {
  // Fondi 0.0.01 Core & Bengali Primitives
  'zone': { kind: 'Keyword', syntax: 'zone z { ... }', desc: 'Lexical LIFO arena zone: bulk O(1) deterministic reclamation on scope exit (ΔMemory = 0).' },
  'ছক': { kind: 'Keyword', syntax: 'ছক জোন { ... }', desc: 'লেক্সিক্যাল অ্যারেনা জোন (zone সমতুল্য): স্কোপ শেষে স্বয়ংক্রিয়ভাবে মেমরি মুক্ত করে।' },
  'table': { kind: 'Keyword', syntax: 'table Points { x: i64, y: i64 }', desc: 'Fondi 0.0.01 Structure-of-Arrays (SoA) columnar table declaration.' },
  'সারণি': { kind: 'Keyword', syntax: 'সারণি বিন্দু { x: পূর্ণ৬৪, y: পূর্ণ৬৪ }', desc: 'ফন্দি ০.০.০১ কলামার SoA টেবিল (table সমতুল্য)।' },
  'uses': { kind: 'Keyword', syntax: 'fn name(...) -> T uses [Io, Clock]', desc: 'Kavach 2.0 least-privilege capability signature enforced transitively at compile time.' },
  'ক্ষমতা': { kind: 'Keyword', syntax: 'কাজ নাম(...) -> পূর্ণ৬৪ ক্ষমতা [Io]', desc: 'কবচ ২.০ ন্যূনতম-অধিকার সক্ষমতা ঘোষণা (uses সমতুল্য)।' },
  'where': { kind: 'Keyword', syntax: 'type Port = i64 where self >= 1 and self <= 65535', desc: 'Static refinement predicate verified via `fondic --prove` interval solver.' },
  'শর্ত': { kind: 'Keyword', syntax: 'ধরন পোর্ট = পূর্ণ৬৪ শর্ত self >= 1', desc: 'স্ট্যাটিক রিফাইনমেন্ট শর্ত (where সমতুল্য)।' },
  'flow': { kind: 'Keyword', syntax: 'flow { ... }', desc: 'Structured concurrency block paired with `std/flow` channels and task groups.' },
  'ধারা': { kind: 'Keyword', syntax: 'ধারা { ... }', desc: 'স্ট্রাকচার্ড কনকারেন্সি ব্লক (flow সমতুল্য)।' },
  '@extern': { kind: 'Keyword', syntax: '@extern("C") fn sym(...) -> T uses [Abi]', desc: 'External FFI symbol binding guarded by `[Abi]` capability.' },
  'পূর্ণ৬৪': { kind: 'Type', syntax: 'পূর্ণ৬৪', desc: '64-bit signed integer primitive (i64).' },
  'দশমিক৬৪': { kind: 'Type', syntax: 'দশমিক৬৪', desc: '64-bit IEEE-754 floating-point primitive (f64).' },
  'পাঠ্য': { kind: 'Type', syntax: 'পাঠ্য', desc: 'UTF-8 string primitive (str).' },
  'যুক্তি': { kind: 'Type', syntax: 'যুক্তি', desc: 'Boolean primitive (bool).' },

  // Kavach Capabilities
  'Io': { kind: 'Capability', syntax: 'uses [Io]', desc: 'Permits console output (`say`, `print`, `println`, `বলো`).' },
  'Fs': { kind: 'Capability', syntax: 'uses [Fs]', desc: 'Permits filesystem read/write operations (`file_*`, `fs_*`).' },
  'Net': { kind: 'Capability', syntax: 'uses [Net]', desc: 'Permits TCP/UDP/HTTP/TLS/DNS/WebSocket networking.' },
  'Clock': { kind: 'Capability', syntax: 'uses [Clock]', desc: 'Permits monotonic/wall clock reads and sleep (`clock_ms`, `sleep_ms`).' },
  'Process': { kind: 'Capability', syntax: 'uses [Process]', desc: 'Permits child process spawning (`spawn_process`, `proc_*`).' },
  'Env': { kind: 'Capability', syntax: 'uses [Env]', desc: 'Permits environment variable access (`getenv`, `setenv`, `env_*`).' },
  'Abi': { kind: 'Capability', syntax: 'uses [Abi]', desc: 'Permits dynamic C ABI / shared library calls (`@extern`, `dlopen`, `dlsym`).' },
  'Silicon': { kind: 'Capability', syntax: 'uses [Silicon]', desc: 'Permits raw syscalls, inline assembly, MMIO, and lock-level silicon primitives.' },
  'Random': { kind: 'Capability', syntax: 'uses [Random]', desc: 'Permits OS CSPRNG entropy (`csprng_*`, `rand_*`, `sys_getrandom`).' },

  // Bengali Keywords
  'কাজ': { kind: 'Keyword', syntax: 'কাজ নাম(প্যারাম) -> পূর্ণ৬৪', desc: 'ফাংশন সংজ্ঞা (Function Definition)।' },
  'যদি': { kind: 'Keyword', syntax: 'যদি শর্ত', desc: 'শর্তমূলক স্টেটমেন্ট (If condition)।' },
  'নাহলে_যদি': { kind: 'Keyword', syntax: 'নাহলে_যদি শর্ত', desc: 'বিকল্প শর্ত (Else-if branch)।' },
  'নাহলে': { kind: 'Keyword', syntax: 'নাহলে', desc: 'অন্যথায় বিকল্প ব্লক (Else branch)।' },
  'যতক্ষণ': { kind: 'Keyword', syntax: 'যতক্ষণ শর্ত', desc: 'লুপ স্টেটমেন্ট (While loop)।' },
  'গঠন': { kind: 'Keyword', syntax: 'গঠন নাম', desc: 'ইউজার-ডিফাইন্ড ডাটা স্ট্রাকচার (Struct Definition)।' },
  'ফেরত': { kind: 'Keyword', syntax: 'ফেরত মান', desc: 'ফাংশন থেকে মান রিটার্ন করে (Return value)।' },
  'বলো': { kind: 'Keyword', syntax: 'বলো মান', desc: 'কনসোলে টেক্সট বা সংখ্যার আউটপুট প্রদর্শন করে (Print stdout)।' },
  'মিল': { kind: 'Keyword', syntax: 'মিল মান\n  Some(v) => ...\n  None => ...\nশেষ', desc: 'প্যাটার্ন ম্যাচিং সুইচ (Pattern matching switch)।' },
  'মেলাও': { kind: 'Keyword', syntax: 'মেলাও মান ... শেষ', desc: 'বাংলা প্যাটার্ন ম্যাচিং স্টেটমেন্ট (match সমতুল্য)।' },
  'ঘটনা': { kind: 'Keyword', syntax: 'ঘটনা মান:', desc: 'মিল/match ব্লকের নির্দিষ্ট কেস শাখা (case branch)।' },
  'ক্ষেত্র': { kind: 'Keyword', syntax: 'ক্ষেত্র মান:', desc: 'প্যাটার্ন ম্যাচিং কেস শাখা (case branch)।' },
  'চেষ্টা': { kind: 'Keyword', syntax: 'চেষ্টা\n  ...\nধরো ভুল\n  ...', desc: 'স্ট্রাকচার্ড এক্সেপশন হ্যান্ডলিং ব্লক (Structured try/catch unwinding)।' },
  'ধরো': { kind: 'Keyword', syntax: 'ধরো ভুল', desc: 'চেষ্টা (try) ব্লকে নিক্ষিপ্ত ত্রুটি গ্রহণ করে (Catch handler)।' },
  'নিক্ষেপ': { kind: 'Keyword', syntax: 'নিক্ষেপ ত্রুটি', desc: 'চলমান ফ্রেম আনউইন্ড করে এক্সেপশন নিক্ষেপ করে (Throw exception)।' },

  // English Keywords
  'fn': { kind: 'Keyword', syntax: 'fn name(param: i64) -> i64', desc: 'Function definition in Fondi syntax.' },
  'if': { kind: 'Keyword', syntax: 'if condition', desc: 'Conditional branching statement.' },
  'elif': { kind: 'Keyword', syntax: 'elif condition', desc: 'Alternative conditional branch.' },
  'else': { kind: 'Keyword', syntax: 'else', desc: 'Fallback default branch.' },
  'while': { kind: 'Keyword', syntax: 'while condition', desc: 'Repeated execution loop while condition is true.' },
  'struct': { kind: 'Keyword', syntax: 'struct Name { field: i64 }', desc: 'Composite user-defined data type.' },
  'enum': { kind: 'Keyword', syntax: 'enum Option<T> { Some(T), None }', desc: 'Tagged algebraic data type.' },
  'type': { kind: 'Keyword', syntax: 'type Alias = i64 where self >= 0', desc: 'Type alias with optional static refinement predicate.' },
  'return': { kind: 'Keyword', syntax: 'return value', desc: 'Exits function and returns an evaluated expression.' },
  'say': { kind: 'Keyword', syntax: 'say "Hello, {name}!"', desc: 'Outputs text or interpolated expression value to standard output.' },
  'match': { kind: 'Keyword', syntax: 'match expr\n  Some(v) => ...\n  None => ...\nend', desc: 'Pattern matching switch across ADT variants or values.' },
  'case': { kind: 'Keyword', syntax: 'case pattern => ...', desc: 'Pattern branch inside a match block.' },
  'try': { kind: 'Keyword', syntax: 'try ... catch err ... end', desc: 'Structured exception handling block with cross-frame unwinding.' },
  'catch': { kind: 'Keyword', syntax: 'catch err', desc: 'Handles an exception thrown inside the enclosing try block.' },
  'throw': { kind: 'Keyword', syntax: 'throw expr', desc: 'Raises an exception and unwinds caller frames to the nearest try/catch.' },

  // Fondi 0.0.01 3-Tier Standard Library Modules
  'core/option': { kind: 'Module', syntax: 'import "core/option"', desc: 'Fondi Core Tier: Explicit IntOption/StrOption/PtrOption algebraic wrappers.' },
  'alloc/zone': { kind: 'Module', syntax: 'import "alloc/zone"', desc: 'Fondi Alloc Tier: Scoped ZoneAllocator with mark/rewind.' },
  'alloc/table': { kind: 'Module', syntax: 'import "alloc/table"', desc: 'Fondi Alloc Tier: Structure-of-Arrays columnar TableI64.' },
  'alloc/map_swiss': { kind: 'Module', syntax: 'import "alloc/map_swiss"', desc: 'Fondi Alloc Tier: Open-addressed SwissTable hash map (`SwissMap`).' },
  'alloc/string_sso': { kind: 'Module', syntax: 'import "alloc/string_sso"', desc: 'Fondi Alloc Tier: 23-byte inline Small-String Optimization (`SsoString`).' },
  'std/flow': { kind: 'Module', syntax: 'import "std/flow"', desc: 'Fondi Std Tier: Structured concurrency `FlowChan`, `FlowGroup`, and `FlowPool`.' },
  'std/blake3': { kind: 'Module', syntax: 'import "std/blake3"', desc: 'Fondi Std Tier: Official 256-bit BLAKE3 cryptographic hash.' }
};

// ─── Native Fondi LSP Client ─────────────────────────────────────────────
// WHY: Communicates with fondi-lsp over stdin/stdout using
// JSON-RPC 2.0 framed by Content-Length headers.
class FondiLspClient {
  constructor(lspPath, workspaceRoot) {
    this.lspPath = lspPath;
    this.workspaceRoot = workspaceRoot;
    this.process = undefined;
    this.nextId = 1;
    this.pendingRequests = new Map();
    this.notificationHandlers = new Map();
    this.onReadyCallbacks = [];
    this.buffer = Buffer.alloc(0);
    this.isReady = false;
  }

  onNotification(method, handler) {
    this.notificationHandlers.set(method, handler);
  }

  onReady(cb) {
    if (this.isReady) {
      cb();
    } else {
      this.onReadyCallbacks.push(cb);
    }
  }

  start() {
    if (!this.lspPath || !fs.existsSync(this.lspPath)) {
      console.log(`[FondiLsp] Server binary not found at ${this.lspPath}. Using built-in language engine.`);
      return false;
    }

    try {
      this.process = cp.spawn(this.lspPath, [], {
        cwd: this.workspaceRoot,
        stdio: ['pipe', 'pipe', 'pipe']
      });

      this.process.stdout.on('data', (chunk) => this._onData(chunk));
      this.process.stderr.on('data', (chunk) => {
        console.error(`[FondiLsp stderr] ${chunk.toString().trim()}`);
      });

      this.process.on('error', (err) => {
        console.error('[FondiLsp] Failed to start LSP process:', err);
        this.process = undefined;
      });

      this.process.on('close', (code) => {
        console.log(`[FondiLsp] Process exited with code ${code}`);
        this.process = undefined;
        this.isReady = false;
      });

      this.sendRequest('initialize', {
        processId: process.pid,
        rootUri: `file://${this.workspaceRoot}`,
        capabilities: {
          textDocument: {
            synchronization: { didSave: true, dynamicRegistration: true },
            hover: { dynamicRegistration: true },
            completion: { dynamicRegistration: true },
            formatting: { dynamicRegistration: true },
            definition: { dynamicRegistration: true },
            references: { dynamicRegistration: true },
            documentSymbol: { dynamicRegistration: true },
            publishDiagnostics: { relatedInformation: true }
          }
        }
      }).then(() => {
        this.isReady = true;
        this.sendNotification('initialized', {});
        for (const cb of this.onReadyCallbacks) {
          try { cb(); } catch (e) {}
        }
        this.onReadyCallbacks = [];
        console.log(`[FondiLsp] Server initialized (${path.basename(this.lspPath)}).`);
      }).catch((err) => {
        console.error('[FondiLsp] Initialization failed:', err);
      });

      return true;
    } catch (e) {
      console.error('[FondiLsp] Spawn exception:', e);
      return false;
    }
  }

  stop() {
    if (this.process) {
      try {
        this.process.kill();
      } catch (e) {}
      this.process = undefined;
      this.isReady = false;
    }
  }

  sendRequest(method, params) {
    return new Promise((resolve, reject) => {
      if (!this.process || !this.process.stdin.writable) {
        return reject(new Error('LSP process not available'));
      }

      const id = this.nextId++;
      const msgObj = { jsonrpc: '2.0', id, method, params };
      const body = JSON.stringify(msgObj);
      const header = `Content-Length: ${Buffer.byteLength(body, 'utf8')}\r\n\r\n`;

      this.pendingRequests.set(id, { resolve, reject });
      this.process.stdin.write(header + body);

      setTimeout(() => {
        if (this.pendingRequests.has(id)) {
          this.pendingRequests.delete(id);
          reject(new Error(`LSP Request ${method} timed out`));
        }
      }, 3000);
    });
  }

  sendNotification(method, params) {
    if (!this.process || !this.process.stdin.writable) return;
    const msgObj = { jsonrpc: '2.0', method, params };
    const body = JSON.stringify(msgObj);
    const header = `Content-Length: ${Buffer.byteLength(body, 'utf8')}\r\n\r\n`;
    this.process.stdin.write(header + body);
  }

  _onData(chunk) {
    const incoming = Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk, 'utf8');
    this.buffer = Buffer.concat([this.buffer, incoming]);

    while (true) {
      const headerEnd = this.buffer.indexOf('\r\n\r\n');
      if (headerEnd === -1) break;

      const headerText = this.buffer.subarray(0, headerEnd).toString('utf8');
      const match = headerText.match(/Content-Length:\s*(\d+)/i);
      if (!match) {
        this.buffer = this.buffer.subarray(headerEnd + 4);
        continue;
      }

      const contentLength = parseInt(match[1], 10);
      const bodyStart = headerEnd + 4;
      if (this.buffer.length < bodyStart + contentLength) {
        break;
      }

      const bodyText = this.buffer.subarray(bodyStart, bodyStart + contentLength).toString('utf8');
      this.buffer = this.buffer.subarray(bodyStart + contentLength);

      try {
        const json = JSON.parse(bodyText);
        if (json.id !== undefined && json.id !== null && this.pendingRequests.has(json.id)) {
          const { resolve, reject } = this.pendingRequests.get(json.id);
          this.pendingRequests.delete(json.id);
          if (json.error) {
            reject(new Error(json.error.message || 'LSP Error'));
          } else {
            resolve(json.result);
          }
        } else if (json.method && this.notificationHandlers.has(json.method)) {
          const handler = this.notificationHandlers.get(json.method);
          handler(json.params);
        }
      } catch (err) {
        console.error('[FondiLsp] Failed to parse JSON-RPC response:', err);
      }
    }
  }
}

// ─── Binary Resolution (Fondi 0.0.01) ───────────────────────
function resolveToolBinary(workspaceRoot, names, configuredPaths = []) {
  const home = process.env.HOME || '';
  const candidates = [];

  for (const cfgPath of configuredPaths) {
    if (cfgPath && typeof cfgPath === 'string') {
      candidates.push(path.isAbsolute(cfgPath) ? cfgPath : path.join(workspaceRoot, cfgPath));
    }
  }

  for (const name of names) {
    candidates.push(
      path.join(workspaceRoot, 'bin', name),
      path.join(home, '.fondi', 'bin', name),
      path.join(home, '.fondi', 'bin', name),
      `/usr/local/bin/${name}`,
      `/usr/bin/${name}`
    );
  }

  for (const p of candidates) {
    if (fs.existsSync(p)) return p;
  }
  return path.join(workspaceRoot, 'bin', names[0]);
}

function resolveLspBinary(workspaceRoot) {
  const fondiCfg = vscode.workspace.getConfiguration('fondi');
  return resolveToolBinary(
    workspaceRoot,
    ['fondi-lsp'],
    [fondiCfg.get('lsp.path', '')]
  );
}

function resolveFmtBinary(workspaceRoot) {
  return resolveToolBinary(workspaceRoot, ['fondi-fmt']);
}

function resolveCompilerBinary(workspaceRoot) {
  return resolveToolBinary(workspaceRoot, ['fondic']);
}

function isFondiDoc(document) {
  return document && SUPPORTED_LANGUAGES.includes(document.languageId);
}

function isFondiFile(filePath) {
  return /\.(fd|fondi|ফন্দি)$/i.test(filePath || '');
}

// ─── Extension Activation ─────────────────────────────────────────────────────
let lspClient = undefined;
let diagnosticCollection = undefined;

function activate(context) {
  console.log('Fondi 0.0.01 Language Extension activating...');

  const workspaceRoot = vscode.workspace.workspaceFolders && vscode.workspace.workspaceFolders.length > 0
    ? vscode.workspace.workspaceFolders[0].uri.fsPath
    : process.cwd();

  const fondiConfig = vscode.workspace.getConfiguration('fondi');
  const lspEnabled = fondiConfig.get('lsp.enabled', true);

  diagnosticCollection = vscode.languages.createDiagnosticCollection('fondi');
  context.subscriptions.push(diagnosticCollection);

  function toVscodeRange(r) {
    if (!r || !r.start || !r.end) return new vscode.Range(0, 0, 0, 0);
    return new vscode.Range(
      r.start.line || 0,
      r.start.character || 0,
      r.end.line || 0,
      r.end.character || 0
    );
  }

  function mapLspSeverity(sev) {
    if (sev === 2) return vscode.DiagnosticSeverity.Warning;
    if (sev === 3) return vscode.DiagnosticSeverity.Information;
    if (sev === 4) return vscode.DiagnosticSeverity.Hint;
    return vscode.DiagnosticSeverity.Error;
  }

  function sendDidOpen(document) {
    if (!lspClient || !lspClient.isReady || !isFondiDoc(document)) return;
    lspClient.sendNotification('textDocument/didOpen', {
      textDocument: {
        uri: document.uri.toString(),
        languageId: document.languageId,
        version: document.version,
        text: document.getText()
      }
    });
  }

  function sendDidChange(document) {
    if (!lspClient || !lspClient.isReady || !isFondiDoc(document)) return;
    lspClient.sendNotification('textDocument/didChange', {
      textDocument: {
        uri: document.uri.toString(),
        version: document.version
      },
      contentChanges: [{ text: document.getText() }]
    });
  }

  function sendDidClose(document) {
    if (!lspClient || !lspClient.isReady || !isFondiDoc(document)) return;
    lspClient.sendNotification('textDocument/didClose', {
      textDocument: { uri: document.uri.toString() }
    });
  }

  function wireLspClient(client) {
    client.onNotification('textDocument/publishDiagnostics', (params) => {
      if (!params || !params.uri) return;
      const uri = vscode.Uri.parse(params.uri);
      const list = Array.isArray(params.diagnostics) ? params.diagnostics : [];
      const diags = list.map((d) => {
        const diag = new vscode.Diagnostic(toVscodeRange(d.range), d.message || '', mapLspSeverity(d.severity));
        if (d.source) diag.source = d.source;
        return diag;
      });
      diagnosticCollection.set(uri, diags);
    });
    client.onReady(() => {
      vscode.workspace.textDocuments.forEach(sendDidOpen);
    });
  }

  if (lspEnabled) {
    lspClient = new FondiLspClient(resolveLspBinary(workspaceRoot), workspaceRoot);
    wireLspClient(lspClient);
    lspClient.start();
  }

  // 1. Hover Documentation Provider
  context.subscriptions.push(
    vscode.languages.registerHoverProvider(SUPPORTED_LANGUAGES, {
      async provideHover(document, position) {
        const wordRange = document.getWordRangeAtPosition(position, /[@]?[a-zA-Z0-9_\u0980-\u09FF\/\.]+/);
        if (!wordRange) return undefined;
        const word = document.getText(wordRange);

        if (lspClient && lspClient.isReady) {
          try {
            const res = await lspClient.sendRequest('textDocument/hover', {
              textDocument: { uri: document.uri.toString() },
              position: { line: position.line, character: position.character }
            });
            if (res && res.contents) {
              const value = typeof res.contents === 'string' ? res.contents : res.contents.value;
              return new vscode.Hover(new vscode.MarkdownString(value));
            }
          } catch (e) {}
        }

        if (BILINGUAL_DOCS[word]) {
          const item = BILINGUAL_DOCS[word];
          const md = new vscode.MarkdownString();
          md.appendCodeblock(item.syntax, document.languageId);
          md.appendMarkdown(`**${item.kind}** — ${item.desc}\n\n*Fondi 0.0.01*`);
          return new vscode.Hover(md);
        }

        return undefined;
      }
    })
  );

  // 2. Autocomplete Completion Item Provider
  context.subscriptions.push(
    vscode.languages.registerCompletionItemProvider(SUPPORTED_LANGUAGES, {
      async provideCompletionItems(document, position) {
        const items = [];

        if (lspClient && lspClient.isReady) {
          try {
            const res = await lspClient.sendRequest('textDocument/completion', {
              textDocument: { uri: document.uri.toString() },
              position: { line: position.line, character: position.character }
            });
            if (res && Array.isArray(res.items)) {
              return res.items.map(it => {
                const ci = new vscode.CompletionItem(it.label);
                ci.detail = it.detail;
                ci.documentation = new vscode.MarkdownString(it.documentation || '');
                return ci;
              });
            }
          } catch (e) {}
        }

        for (const [key, val] of Object.entries(BILINGUAL_DOCS)) {
          const item = new vscode.CompletionItem(key);
          item.detail = val.syntax;
          item.documentation = new vscode.MarkdownString(val.desc);
          if (val.kind === 'Keyword') {
            item.kind = vscode.CompletionItemKind.Keyword;
          } else if (val.kind === 'Function') {
            item.kind = vscode.CompletionItemKind.Function;
          } else if (val.kind === 'Module') {
            item.kind = vscode.CompletionItemKind.Module;
          } else if (val.kind === 'Type' || val.kind === 'Capability') {
            item.kind = vscode.CompletionItemKind.TypeParameter;
          } else {
            item.kind = vscode.CompletionItemKind.Property;
          }
          items.push(item);
        }

        return items;
      }
    }, '.', '@', '/', '"', '[')
  );

  // 3. Document Formatting Provider (prefers fondi-fmt / canonical)
  context.subscriptions.push(
    vscode.languages.registerDocumentFormattingEditProvider(SUPPORTED_LANGUAGES, {
      provideDocumentFormattingEdits(document) {
        const text = document.getText();
        const fmtPath = resolveFmtBinary(workspaceRoot);
        if (fs.existsSync(fmtPath) && document.uri.scheme === 'file') {
          try {
            const formatted = cp.execFileSync(fmtPath, ['--stdout', document.fileName], {
              cwd: workspaceRoot,
              encoding: 'utf8',
              timeout: 3000
            });
            if (formatted && formatted.length > 0) {
              const fullRange = new vscode.Range(document.positionAt(0), document.positionAt(text.length));
              return [vscode.TextEdit.replace(fullRange, formatted)];
            }
          } catch (e) {}
        }

        const lines = text.split('\n');
        let indentLevel = 0;
        const formatted = [];

        for (let i = 0; i < lines.length; i++) {
          const line = lines[i].trim();
          if (line.length === 0) {
            formatted.push('');
            continue;
          }

          if (line.startsWith('@end') || line === 'end' || line === 'শেষ' || line.startsWith('}') ||
              line.startsWith('নাহলে') || line.startsWith('else') || line.startsWith('elif')) {
            indentLevel = Math.max(0, indentLevel - 1);
          }

          formatted.push('    '.repeat(indentLevel) + line);

          if (line.startsWith('@fn') || line.startsWith('@if') || line.startsWith('@while') || line.startsWith('@struct') ||
              line.startsWith('কাজ ') || line.startsWith('যদি ') || line.startsWith('যতক্ষণ ') || line.startsWith('গঠন ') ||
              line.startsWith('fn ') || line.startsWith('if ') || line.startsWith('while ') || line.startsWith('struct ') ||
              line.startsWith('enum ') || line.startsWith('table ') || line.startsWith('সারণি ') ||
              line.startsWith('zone ') || line.startsWith('ছক ') || line.startsWith('flow ') || line.startsWith('ধারা ') ||
              line.startsWith('match ') || line.startsWith('মিল ') || line.startsWith('মেলাও ') ||
              line.startsWith('নাহলে') || line.startsWith('else') || line.startsWith('elif ') ||
              line.endsWith(':') || line.endsWith('{')) {
            indentLevel++;
          }
        }

        const fullRange = new vscode.Range(
          document.positionAt(0),
          document.positionAt(text.length)
        );
        return [vscode.TextEdit.replace(fullRange, formatted.join('\n'))];
      }
    })
  );

  // 3b. Go-to-Definition Provider
  context.subscriptions.push(
    vscode.languages.registerDefinitionProvider(SUPPORTED_LANGUAGES, {
      async provideDefinition(document, position) {
        if (!lspClient || !lspClient.isReady) return undefined;
        try {
          const res = await lspClient.sendRequest('textDocument/definition', {
            textDocument: { uri: document.uri.toString() },
            position: { line: position.line, character: position.character }
          });
          if (!res) return undefined;
          if (Array.isArray(res)) {
            return res
              .filter((loc) => loc && loc.uri && loc.range)
              .map((loc) => new vscode.Location(vscode.Uri.parse(loc.uri), toVscodeRange(loc.range)));
          }
          if (res.uri && res.range) {
            return new vscode.Location(vscode.Uri.parse(res.uri), toVscodeRange(res.range));
          }
        } catch (e) {}
        return undefined;
      }
    })
  );

  // 3c. Find-All-References Provider
  context.subscriptions.push(
    vscode.languages.registerReferenceProvider(SUPPORTED_LANGUAGES, {
      async provideReferences(document, position, refCtx) {
        if (!lspClient || !lspClient.isReady) return [];
        try {
          const res = await lspClient.sendRequest('textDocument/references', {
            textDocument: { uri: document.uri.toString() },
            position: { line: position.line, character: position.character },
            context: { includeDeclaration: refCtx ? Boolean(refCtx.includeDeclaration) : true }
          });
          if (!Array.isArray(res)) return [];
          return res
            .filter((loc) => loc && loc.uri && loc.range)
            .map((loc) => new vscode.Location(vscode.Uri.parse(loc.uri), toVscodeRange(loc.range)));
        } catch (e) {}
        return [];
      }
    })
  );

  // 3d. Document Symbol Outline Provider
  context.subscriptions.push(
    vscode.languages.registerDocumentSymbolProvider(SUPPORTED_LANGUAGES, {
      async provideDocumentSymbols(document) {
        if (lspClient && lspClient.isReady) {
          try {
            const res = await lspClient.sendRequest('textDocument/documentSymbol', {
              textDocument: { uri: document.uri.toString() }
            });
            if (Array.isArray(res)) {
              return res.map((sym) => {
                const fullRange = toVscodeRange(sym.range);
                const selRange = sym.selectionRange ? toVscodeRange(sym.selectionRange) : fullRange;
                const kind = typeof sym.kind === 'number' ? sym.kind : vscode.SymbolKind.Function;
                return new vscode.DocumentSymbol(sym.name || '', sym.detail || '', kind, fullRange, selRange);
              });
            }
          } catch (e) {}
        }
        const symbols = [];
        const lines = document.getText().split('\n');
        const declRe = /^\s*(?:pub\s+)?(?:async\s+)?(?:@?fn|কাজ|@?struct|গঠন|কাঠামো|enum|trait|table|সারণি)\s+([a-zA-Z_\u0980-\u09FF][a-zA-Z0-9_\u0980-\u09FF]*)/;
        for (let i = 0; i < lines.length; i++) {
          const m = lines[i].match(declRe);
          if (m) {
            const name = m[1];
            const col = lines[i].indexOf(name);
            const fullRange = new vscode.Range(i, 0, i, lines[i].length);
            const selRange = new vscode.Range(i, col, i, col + name.length);
            const isStruct = /(?:struct|গঠন|কাঠামো|table|সারণি)/.test(lines[i]);
            const kind = isStruct ? vscode.SymbolKind.Struct : vscode.SymbolKind.Function;
            symbols.push(new vscode.DocumentSymbol(name, '', kind, fullRange, selRange));
          }
        }
        return symbols;
      }
    })
  );

  // 4. Real-time Syntax Diagnostic Linter & LSP Document Sync
  function validateDocument(document) {
    if (!isFondiDoc(document)) return;
    const diagnostics = [];
    const text = document.getText();
    const lines = text.split('\n');

    const directiveStack = [];

    for (let i = 0; i < lines.length; i++) {
      const line = lines[i].trim();
      if (line.startsWith('//') || line.startsWith('@!') || line.startsWith('#')) continue;

      if (line.startsWith('@fn') || line.startsWith('@if') || line.startsWith('@while') || line.startsWith('@struct')) {
        directiveStack.push({ line: i, tag: line.split(' ')[0] });
      } else if (line.startsWith('@end')) {
        if (directiveStack.length === 0) {
          const range = new vscode.Range(i, 0, i, line.length);
          diagnostics.push(new vscode.Diagnostic(range, 'অপ্রত্যাশিত @end: কোনো উন্মুক্ত ব্লক খুঁজে পাওয়া যায়নি', vscode.DiagnosticSeverity.Error));
        } else {
          directiveStack.pop();
        }
      }
    }

    for (const openBlock of directiveStack) {
      const range = new vscode.Range(openBlock.line, 0, openBlock.line, lines[openBlock.line].length);
      diagnostics.push(new vscode.Diagnostic(range, `অনাবৃত ${openBlock.tag} ব্লক: সমাপ্তির জন্য @end প্রয়োজন`, vscode.DiagnosticSeverity.Error));
    }

    diagnosticCollection.set(document.uri, diagnostics);
  }

  context.subscriptions.push(
    vscode.workspace.onDidOpenTextDocument((doc) => {
      if (!isFondiDoc(doc)) return;
      if (lspClient && lspClient.isReady) {
        sendDidOpen(doc);
      } else {
        validateDocument(doc);
      }
    })
  );
  context.subscriptions.push(
    vscode.workspace.onDidChangeTextDocument((e) => {
      if (!isFondiDoc(e.document)) return;
      if (lspClient && lspClient.isReady) {
        sendDidChange(e.document);
      } else {
        validateDocument(e.document);
      }
    })
  );
  context.subscriptions.push(
    vscode.workspace.onDidCloseTextDocument((doc) => {
      sendDidClose(doc);
      diagnosticCollection.delete(doc.uri);
    })
  );
  vscode.workspace.textDocuments.forEach((doc) => {
    if (!isFondiDoc(doc)) return;
    if (lspClient && lspClient.isReady) {
      sendDidOpen(doc);
    } else {
      validateDocument(doc);
    }
  });

  // 5. Command Handlers (fondi-lsp / fondi-fmt / fondic)
  function getTerminal() {
    return vscode.window.terminals.find(t => t.name === 'Fondi') || vscode.window.createTerminal('Fondi');
  }

  context.subscriptions.push(
    vscode.commands.registerCommand('fondi.restartLsp', () => {
      if (lspClient) lspClient.stop();
      const targetLsp = resolveLspBinary(workspaceRoot);
      lspClient = new FondiLspClient(targetLsp, workspaceRoot);
      wireLspClient(lspClient);
      const ok = lspClient.start();
      vscode.window.showInformationMessage(
        ok ? `Language Server restarted (${path.basename(targetLsp)}).` : 'Using built-in Fondi language engine.'
      );
    })
  );

  context.subscriptions.push(
    vscode.commands.registerCommand('fondi.runFile', () => {
      const editor = vscode.window.activeTextEditor;
      if (!editor) {
        vscode.window.showErrorMessage('কোনো সক্রিয় ফন্দি ফাইল উন্মুক্ত নেই।');
        return;
      }
      const filePath = editor.document.fileName;
      const compiler = resolveCompilerBinary(workspaceRoot);
      const terminal = getTerminal();
      terminal.show();
      if (isFondiFile(filePath) || path.basename(compiler) === 'fondic') {
        const tmpOut = `/tmp/fondi_run_${path.basename(filePath).replace(FILE_EXT_REGEX, '')}`;
        terminal.sendText(`"${compiler}" "${filePath}" -O2 -o "${tmpOut}" && "${tmpOut}" && rm -f "${tmpOut}"`);
      } else {
        terminal.sendText(`./bin/fondi run "${filePath}"`);
      }
    })
  );

  context.subscriptions.push(
    vscode.commands.registerCommand('fondi.buildFile', () => {
      const editor = vscode.window.activeTextEditor;
      if (!editor) {
        vscode.window.showErrorMessage('কোনো সক্রিয় ফন্দি ফাইল উন্মুক্ত নেই।');
        return;
      }
      const filePath = editor.document.fileName;
      const outPath = filePath.replace(FILE_EXT_REGEX, '');
      const compiler = resolveCompilerBinary(workspaceRoot);
      const terminal = getTerminal();
      terminal.show();
      if (path.basename(compiler) === 'fondic') {
        terminal.sendText(`"${compiler}" "${filePath}" -O2 -o "${outPath}"`);
      } else {
        terminal.sendText(`"${compiler}" "${filePath}" "${outPath}"`);
      }
    })
  );

  context.subscriptions.push(
    vscode.commands.registerCommand('fondi.formatFile', () => {
      const editor = vscode.window.activeTextEditor;
      if (!editor) {
        vscode.window.showErrorMessage('কোনো সক্রিয় ফন্দি ফাইল উন্মুক্ত নেই।');
        return;
      }
      const filePath = editor.document.fileName;
      const fmtBin = resolveFmtBinary(workspaceRoot);
      const terminal = getTerminal();
      terminal.show();
      terminal.sendText(`"${fmtBin}" "${filePath}"`);
    })
  );

  context.subscriptions.push(
    vscode.commands.registerCommand('fondi.inspect', () => {
      const editor = vscode.window.activeTextEditor;
      const terminal = getTerminal();
      terminal.show();
      if (editor) {
        terminal.sendText(`./bin/fondi inspect --inspect "${editor.document.fileName}"`);
      } else {
        terminal.sendText(`./bin/fondi inspect`);
      }
    })
  );

  context.subscriptions.push(
    vscode.commands.registerCommand('fondi.kavachCheck', () => {
      const editor = vscode.window.activeTextEditor;
      if (!editor) {
        vscode.window.showErrorMessage('কোনো সক্রিয় ফন্দি ফাইল উন্মুক্ত নেই।');
        return;
      }
      const filePath = editor.document.fileName;
      const outPath = filePath.replace(FILE_EXT_REGEX, '') + '.kavach_chk';
      const compiler = resolveCompilerBinary(workspaceRoot);
      const terminal = getTerminal();
      terminal.show();
      if (path.basename(compiler) === 'fondic') {
        terminal.sendText(`"${compiler}" "${filePath}" --kavach -o "${outPath}" && rm -f "${outPath}"`);
      } else {
        terminal.sendText(`"${compiler}" "${filePath}" "${outPath}" --kavach && rm -f "${outPath}"`);
      }
    })
  );

  context.subscriptions.push(
    vscode.commands.registerCommand('fondi.proveFile', () => {
      const editor = vscode.window.activeTextEditor;
      if (!editor) {
        vscode.window.showErrorMessage('কোনো সক্রিয় ফন্দি ফাইল উন্মুক্ত নেই।');
        return;
      }
      const filePath = editor.document.fileName;
      const outPath = filePath.replace(FILE_EXT_REGEX, '') + '.prove_chk';
      const compiler = resolveCompilerBinary(workspaceRoot);
      const terminal = getTerminal();
      terminal.show();
      terminal.sendText(`"${compiler}" "${filePath}" -O2 --prove -o "${outPath}" && rm -f "${outPath}"`);
    })
  );

  console.log('Fondi 0.0.01 VS Code Extension activated.');
}

function deactivate() {
  if (lspClient) {
    lspClient.stop();
  }
}

module.exports = { activate, deactivate };
