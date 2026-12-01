# Fondi VS Code Extension (v0.0.01)

Syntax highlighting, code snippets, file icons, and Language Server (`fondi-lsp`) integration for Fondi (`.fd`, `.ফন্দি`, `.fondi`) files.

## Features

- Bilingual Fondi 0.0.01 syntax highlighting (`zone`/`ছক`, `table`/`সারণি`, `uses`/`ক্ষমতা`, `where`/`শর্ত`, `flow`/`ধারা`, `@extern`, Bengali primitives `পূর্ণ৬৪`/`দশমিক৬৪`/`পাঠ্য`/`যুক্তি`, and Kavach capabilities `Io`/`Fs`/`Net`/`Clock`/`Process`/`Env`/`Abi`/`Silicon`/`Random`)
- String interpolation (`"{name}"`) and Bengali Unicode numeral (`০`–`৯`) highlighting
- Bracket matching, auto-closing pairs, and language snippets
- Integration with `fondi-lsp`, `fondi-fmt`, `fondi-inspect`, and `fondic`

## Installation

### From Packaged VSIX

```bash
code --install-extension dist/fondi-language-0.0.1.vsix
```

### Manual Local Install

```bash
mkdir -p ~/.vscode/extensions/fondi-language-0.0.1
cp -r editors/vscode/* ~/.vscode/extensions/fondi-language-0.0.1/
```

Reload VS Code (`Ctrl+Shift+P` -> `Developer: Reload Window`).
