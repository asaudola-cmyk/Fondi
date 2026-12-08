# ==============================================================================
# Fondi 0.0.01 Programming Language (ফন্দি ০.০.০১) — Root Makefile
# Self-hosted native toolchain build, bootstrap, test, and packaging targets
# ==============================================================================

SHELL := /bin/bash
.PHONY: all bootstrap build test clean install uninstall update release unikernel windows

all: bootstrap build

# Bootstrap Stage-3 Modular Compiler from canonical genesis seed
bootstrap:
	@mkdir -p bin dist
	@if [ ! -x bin/fondic ]; then \
		echo "[bootstrap] building Stage-3 Fondi compiler from seed..."; \
		chmod +x src/boot/fondi-seed 2>/dev/null || true; \
		if [ -f src/boot/fondi-seed ]; then \
			src/boot/fondi-seed src/compiler/driver_cli.fd bin/fondic_stage1 && \
			chmod +x bin/fondic_stage1 && \
			./bin/fondic_stage1 src/compiler/driver_cli.fd -O2 -o bin/fondic && \
			chmod +x bin/fondic && \
			rm -f bin/fondic_stage1 || exit 1; \
		elif [ -f src/boot/fondi-seed.b64 ]; then \
			(base64 -d src/boot/fondi-seed.b64 > bin/fondic_seed 2>/dev/null || \
			 base64 --decode src/boot/fondi-seed.b64 > bin/fondic_seed 2>/dev/null || \
			 base64 -D src/boot/fondi-seed.b64 > bin/fondic_seed 2>/dev/null) && \
			chmod +x bin/fondic_seed && \
			./bin/fondic_seed src/compiler/driver_cli.fd -O2 -o bin/fondic && \
			chmod +x bin/fondic && \
			rm -f bin/fondic_seed || exit 1; \
		fi; \
		echo "[ok] compiler bootstrapped: bin/fondic"; \
	fi

# Build developer toolchain using native compiler
build: bootstrap
	@echo "[build] building Fondi 0.0.01 core developer toolchain..."
	@mkdir -p dist dist/vscode
	@if [ -d editors/vscode ] && command -v zip >/dev/null 2>&1; then \
		rm -rf /tmp/fondi_vsix_stage dist/fondi-language-0.0.1.vsix dist/vscode/fondi-language-0.0.1.vsix && \
		mkdir -p /tmp/fondi_vsix_stage/extension && \
		cp -a editors/vscode/. /tmp/fondi_vsix_stage/extension/ && \
		printf '%s\n' '<?xml version="1.0" encoding="utf-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension=".json" ContentType="application/json"/><Default Extension=".vsixmanifest" ContentType="text/xml"/><Default Extension=".js" ContentType="application/javascript"/><Default Extension=".ts" ContentType="text/plain"/><Default Extension=".md" ContentType="text/markdown"/><Default Extension=".png" ContentType="image/png"/><Default Extension=".svg" ContentType="image/svg+xml"/><Default Extension=".woff" ContentType="font/woff"/></Types>' > '/tmp/fondi_vsix_stage/[Content_Types].xml' && \
		printf '%s\n' '<?xml version="1.0" encoding="utf-8"?><PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011"><Metadata><Identity Language="en-US" Id="fondi-language" Version="0.0.1" Publisher="fondi-lang"/><DisplayName>Fondi Programming Language (ফন্দি)</DisplayName><Description xml:space="preserve">Language support for Fondi 0.0.01 (bilingual English &amp; Bengali native systems language)</Description><Tags>fondi,bengali,compiler,kavach</Tags><Categories>Programming Languages,Snippets</Categories><Icon>extension/icons/icon.png</Icon></Metadata><Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation><Dependencies/><Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/><Asset Type="Microsoft.VisualStudio.Services.Icons.Default" Path="extension/icons/icon.png" Addressable="true"/></Assets></PackageManifest>' > /tmp/fondi_vsix_stage/extension.vsixmanifest && \
		(cd /tmp/fondi_vsix_stage && zip -rq "$(CURDIR)/dist/fondi-language-0.0.1.vsix" '[Content_Types].xml' extension.vsixmanifest extension) && \
		cp -f dist/fondi-language-0.0.1.vsix dist/vscode/fondi-language-0.0.1.vsix && \
		rm -rf /tmp/fondi_vsix_stage; \
	fi
	@./bin/fondic src/tools/fondi.fd -O2 -o bin/fondi && chmod +x bin/fondi
	@./bin/fondic src/tools/fondi_pkg.fd -O2 -o bin/fondi-pkg && chmod +x bin/fondi-pkg
	@./bin/fondic src/tools/fondi_lsp.fd -O2 -o bin/fondi-lsp && chmod +x bin/fondi-lsp
	@./bin/fondic src/tools/fondi_dbg.fd -O2 -o bin/fondi-dbg && chmod +x bin/fondi-dbg
	@./bin/fondic src/tools/fondi_fmt.fd --kavach -O2 -o bin/fondi-fmt && chmod +x bin/fondi-fmt
	@./bin/fondic src/tools/fondi_convert.fd -O2 -o bin/fondi-convert && chmod +x bin/fondi-convert
	@./bin/fondic src/tools/fondi_doc.fd --kavach -O2 -o bin/fondi-doc && chmod +x bin/fondi-doc
	@./bin/fondic src/tools/fondi_repl.fd -O2 -o bin/fondi-repl && chmod +x bin/fondi-repl
	@./bin/fondic src/tools/fondi_migrate.fd -O2 -o bin/fondi-migrate && chmod +x bin/fondi-migrate
	@./bin/fondic src/tools/fondi_inspect.fd --kavach -O2 -o bin/fondi-inspect && chmod +x bin/fondi-inspect
	@./bin/fondic src/tools/fondi_os.fd -O2 -o bin/fondi-os && chmod +x bin/fondi-os
	@./bin/fondic src/tools/fondi_build.fd -O2 -o bin/fondi-build && chmod +x bin/fondi-build
	@./bin/fondic tests/run_tests.fd -O2 -o bin/fondi-test && chmod +x bin/fondi-test
	@echo "Native Fondi 0.0.01 developer toolchain built in bin/"

# Build bare-metal Multiboot2 unikernel image
unikernel: build
	@echo "Building Multiboot2 unikernel image..."
	@./bin/fondi-os
	@echo "Unikernel image ready at dist/fondi_kernel.bin"

# Build Windows PE32+ native release binaries (all 14 tools)
windows: build
	@echo "Building Windows PE32+ binaries (all 14 tools)..."
	@mkdir -p dist
	@./bin/fondic src/compiler/driver_cli.fd --target windows -o dist/fondic.exe
	@./bin/fondic src/tools/fondi.fd --target windows -o dist/fondi.exe
	@./bin/fondic src/tools/fondi_pkg.fd --target windows -o dist/fondi-pkg.exe
	@./bin/fondic src/tools/fondi_lsp.fd --target windows -o dist/fondi-lsp.exe
	@./bin/fondic src/tools/fondi_dbg.fd --target windows -o dist/fondi-dbg.exe
	@./bin/fondic src/tools/fondi_fmt.fd --target windows -o dist/fondi-fmt.exe
	@./bin/fondic src/tools/fondi_doc.fd --target windows -o dist/fondi-doc.exe
	@./bin/fondic src/tools/fondi_repl.fd --target windows -o dist/fondi-repl.exe
	@./bin/fondic src/tools/fondi_inspect.fd --target windows -o dist/fondi-inspect.exe
	@./bin/fondic src/tools/fondi_build.fd --target windows -o dist/fondi-build.exe
	@./bin/fondic tests/run_tests.fd --target windows -o dist/fondi-test.exe
	@./bin/fondic src/tools/fondi_convert.fd --target windows -o dist/fondi-convert.exe
	@./bin/fondic src/tools/fondi_migrate.fd --target windows -o dist/fondi-migrate.exe
	@./bin/fondic src/tools/fondi_os.fd --target windows -o dist/fondi-os.exe
	@rm -f dist/fondi-0.0.01-windows-x86_64.zip
	@zip -q -r dist/fondi-0.0.01-windows-x86_64.zip dist/*.exe install.ps1 README.md LICENSE utso/ examples/ fondi.toml fondi.lock
	@echo "Windows PE32+ binaries (14 tools) and archive created in dist/"

# Package standalone pre-built release archive for Linux x86_64 and Windows
release: build unikernel windows
	@echo "Packaging standalone release distribution..."
	@mkdir -p dist
	@tar -czf dist/fondi-0.0.01-linux-x86_64.tar.gz bin/ utso/ examples/ install.sh LICENSE README.md fondi.toml fondi.lock
	@echo "Standalone release archive created: dist/fondi-0.0.01-linux-x86_64.tar.gz"

# Run full regression test suite (229 tests)
test: bootstrap
	@echo "Running Fondi 0.0.01 regression test suite..."
	@if [ -x bin/fondi ]; then \
		./bin/fondi test; \
	elif [ -x bin/fondi-test ]; then \
		./bin/fondi-test; \
	else \
		./bin/fondic tests/run_tests.fd -O2 -o bin/fondi-test && chmod +x bin/fondi-test && ./bin/fondi-test; \
	fi

# Install toolchain into user's environment (~/.local/bin)
install:
	@./install.sh

# Update toolchain from repository
update:
	@echo "[update] pulling Fondi repository..."
	@git pull origin main
	@$(MAKE) build
	@echo "[ok] Fondi updated and rebuilt."

# Uninstall toolchain from user's environment
uninstall:
	@./install.sh --uninstall

# Clean generated binaries and build artifacts
clean:
	@rm -rf bin/ dist/ build/ *.bin /tmp/fondi_tst_*
	@echo "[clean] removed build artifacts."
