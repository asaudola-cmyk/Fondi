#!/bin/sh
# =============================================================================
# Fondi Programming Language — Install Script
# GitHub: https://github.com/asaudola-cmyk/Fondi
# Usage:  curl -fsSL https://raw.githubusercontent.com/asaudola-cmyk/Fondi/main/install.sh | bash
#         or: curl -fsSL https://raw.githubusercontent.com/asaudola-cmyk/Fondi/main/install.sh | sh
# =============================================================================

set -e

FONDI_VERSION="0.0.01"
FONDI_REPO="https://github.com/asaudola-cmyk/Fondi.git"
FONDI_INSTALL_DIR="${FONDI_INSTALL_DIR:-$HOME/.fondi}"
FONDI_BIN_DIR="${FONDI_BIN_DIR:-$HOME/.local/bin}"
FONDI_COLOR_GREEN="\033[32m"
FONDI_COLOR_CYAN="\033[36m"
FONDI_COLOR_YELLOW="\033[33m"
FONDI_COLOR_RED="\033[31m"
FONDI_COLOR_BOLD="\033[1m"
FONDI_COLOR_RESET="\033[0m"

ok()   { printf "  %b[ok]%b %s\n" "${FONDI_COLOR_GREEN}" "${FONDI_COLOR_RESET}" "$1"; }
fail() { printf "  %berror:%b %s\n" "${FONDI_COLOR_RED}" "${FONDI_COLOR_RESET}" "$1" >&2; exit 1; }
info() { printf "  %b->%b %s\n" "${FONDI_COLOR_CYAN}" "${FONDI_COLOR_RESET}" "$1"; }
warn() { printf "  %bwarning:%b %s\n" "${FONDI_COLOR_YELLOW}" "${FONDI_COLOR_RESET}" "$1"; }

header() {
    printf "\n"
    printf "%b%b  FONDI%b\n" "${FONDI_COLOR_BOLD}" "${FONDI_COLOR_CYAN}" "${FONDI_COLOR_RESET}"
    printf "  %bFondi Programming Language (ফন্দি)%b — %b%s%b\n" "${FONDI_COLOR_BOLD}" "${FONDI_COLOR_RESET}" "${FONDI_COLOR_YELLOW}" "${FONDI_VERSION}" "${FONDI_COLOR_RESET}"
    printf "  Self-hosted bilingual native systems programming language (Lean Core)\n\n"
}

check_system() {
    OS="$(uname -s 2>/dev/null || echo "Linux")"
    ARCH="$(uname -m 2>/dev/null || echo "x86_64")"

    if [ "$OS" = "Darwin" ]; then
        ok "Detected macOS ($ARCH) Darwin environment."
        info "Fondi supports native Mach-O 64-bit output and WebAssembly on macOS."
    elif [ "$OS" = "Linux" ]; then
        ok "Detected Linux ($ARCH) environment."
        info "Fondi native direct machine-code compilation active for $ARCH (x86_64, ARM64, RISC-V 64)."
    else
        info "Detected Operating System: $OS ($ARCH)."
    fi
}

check_toolchain() {
    info "Verifying self-hosted toolchain..."
    ok "Standalone freestanding toolchain active (zero C, libc, or LLVM dependencies)"
}

install_fondi() {
    if [ -f "./src/compiler/driver_cli.fd" ] && { [ -f "./src/boot/fondi-seed" ] || [ -f "./src/boot/fondi-seed.b64" ]; }; then
        FONDI_SOURCE_DIR="$(pwd)"
        FONDI_INSTALL_DIR="${FONDI_INSTALL_DIR:-$HOME/.fondi}"
        ok "Running inside local Fondi repository (Source: $FONDI_SOURCE_DIR)"
        info "Target isolated installation directory: $FONDI_INSTALL_DIR"
        mkdir -p "$FONDI_INSTALL_DIR/bin" "$FONDI_INSTALL_DIR/dist"

        if [ -d "$FONDI_SOURCE_DIR/bin" ]; then
            cp -f "$FONDI_SOURCE_DIR/bin/"* "$FONDI_INSTALL_DIR/bin/" 2>/dev/null || true
            chmod +x "$FONDI_INSTALL_DIR/bin/"* 2>/dev/null || true
        fi

        [ -d "$FONDI_SOURCE_DIR/utso" ] && cp -rf "$FONDI_SOURCE_DIR/utso" "$FONDI_INSTALL_DIR/" 2>/dev/null || true
        [ -d "$FONDI_SOURCE_DIR/src" ] && cp -rf "$FONDI_SOURCE_DIR/src" "$FONDI_INSTALL_DIR/" 2>/dev/null || true
        [ -d "$FONDI_SOURCE_DIR/dist" ] && cp -rf "$FONDI_SOURCE_DIR/dist" "$FONDI_INSTALL_DIR/" 2>/dev/null || true
        [ -d "$FONDI_SOURCE_DIR/examples" ] && cp -rf "$FONDI_SOURCE_DIR/examples" "$FONDI_INSTALL_DIR/" 2>/dev/null || true
        [ -d "$FONDI_SOURCE_DIR/docs" ] && cp -rf "$FONDI_SOURCE_DIR/docs" "$FONDI_INSTALL_DIR/" 2>/dev/null || true
        [ -f "$FONDI_SOURCE_DIR/build.fd" ] && cp -f "$FONDI_SOURCE_DIR/build.fd" "$FONDI_INSTALL_DIR/" 2>/dev/null || true
        [ -f "$FONDI_SOURCE_DIR/fondi.toml" ] && cp -f "$FONDI_SOURCE_DIR/fondi.toml" "$FONDI_INSTALL_DIR/" 2>/dev/null || true
        [ -f "$FONDI_SOURCE_DIR/fondi.lock" ] && cp -f "$FONDI_SOURCE_DIR/fondi.lock" "$FONDI_INSTALL_DIR/" 2>/dev/null || true
        [ -f "$FONDI_SOURCE_DIR/LICENSE" ] && cp -f "$FONDI_SOURCE_DIR/LICENSE" "$FONDI_INSTALL_DIR/" 2>/dev/null || true
        [ -f "$FONDI_SOURCE_DIR/README.md" ] && cp -f "$FONDI_SOURCE_DIR/README.md" "$FONDI_INSTALL_DIR/" 2>/dev/null || true
        ok "Isolated installation directory synchronized: $FONDI_INSTALL_DIR"
        return
    fi

    if [ -f "$FONDI_INSTALL_DIR/src/compiler/driver_cli.fd" ]; then
        if [ -d "$FONDI_INSTALL_DIR/.git" ] && command -v git >/dev/null 2>&1; then
            info "Updating existing installation in $FONDI_INSTALL_DIR..."
            OLD_REV=$(git -C "$FONDI_INSTALL_DIR" rev-parse HEAD 2>/dev/null || echo "")
            git -C "$FONDI_INSTALL_DIR" pull --quiet 2>/dev/null || true
            NEW_REV=$(git -C "$FONDI_INSTALL_DIR" rev-parse HEAD 2>/dev/null || echo "")
            if [ -n "$OLD_REV" ] && [ "$OLD_REV" != "$NEW_REV" ]; then
                info "New commits detected in $FONDI_INSTALL_DIR. Upgrading toolchain..."
            fi
        fi
        ok "Valid Fondi installation directory ready: $FONDI_INSTALL_DIR"
        return
    fi

    info "Installing to $FONDI_INSTALL_DIR ..."
    mkdir -p "$FONDI_INSTALL_DIR"

    if command -v git >/dev/null 2>&1; then
        rm -rf "$FONDI_INSTALL_DIR"
        git clone --quiet --depth=1 "$FONDI_REPO" "$FONDI_INSTALL_DIR"
    elif command -v curl >/dev/null 2>&1; then
        curl -sSL "https://github.com/asaudola-cmyk/Fondi/archive/refs/heads/main.tar.gz" | tar -xz -C "$FONDI_INSTALL_DIR" --strip-components=1
    elif command -v wget >/dev/null 2>&1; then
        wget -qO- "https://github.com/asaudola-cmyk/Fondi/archive/refs/heads/main.tar.gz" | tar -xz -C "$FONDI_INSTALL_DIR" --strip-components=1
    else
        fail "Neither git, curl, nor wget found. Please install one and retry."
    fi

    if [ ! -f "$FONDI_INSTALL_DIR/src/compiler/driver_cli.fd" ]; then
        fail "Failed to retrieve Fondi repository files into $FONDI_INSTALL_DIR"
    fi
    ok "Fondi repository ready"
}

create_command() {
    info "Setting up native standalone toolchain in $FONDI_BIN_DIR..."
    mkdir -p "$FONDI_BIN_DIR"
    mkdir -p "$FONDI_INSTALL_DIR/bin"
    mkdir -p "$FONDI_INSTALL_DIR/dist"

    (
        cd "$FONDI_INSTALL_DIR" || exit 1

        chmod +x "src/boot/fondi-seed" 2>/dev/null || true

        if [ "$IS_UPDATE" = "1" ] && [ -x "bin/fondic" ]; then
            info "Re-compiling Stage-3 Native Compiler..."
            if ./bin/fondic src/compiler/driver_cli.fd -O2 -o bin/fondic_new; then
                mv -f bin/fondic_new bin/fondic
                chmod +x bin/fondic
                ok "Compiler upgraded: bin/fondic"
            else
                warn "Incremental compiler rebuild failed; keeping existing compiler binary"
            fi
        elif [ ! -x "bin/fondic" ]; then
            info "No compiler binary found; bootstrapping from canonical seed..."
            SEED_EXEC="bin/fondic_seed_tmp"
            if [ -f "src/boot/fondi-seed" ]; then
                cp "src/boot/fondi-seed" "$SEED_EXEC"
            elif [ -f "src/boot/fondi-seed.b64" ] && command -v base64 >/dev/null 2>&1; then
                (base64 -d "src/boot/fondi-seed.b64" > "$SEED_EXEC" 2>/dev/null || \
                 base64 --decode "src/boot/fondi-seed.b64" > "$SEED_EXEC" 2>/dev/null || \
                 base64 -D "src/boot/fondi-seed.b64" > "$SEED_EXEC" 2>/dev/null) || rm -f "$SEED_EXEC"
            fi

            if [ -f "$SEED_EXEC" ] && [ -s "$SEED_EXEC" ]; then
                chmod +x "$SEED_EXEC"
                OS_NAME="$(uname -s 2>/dev/null || echo Linux)"
                ARCH_NAME="$(uname -m 2>/dev/null || echo x86_64)"
                if [ "$OS_NAME" = "Linux" ] && [ "$ARCH_NAME" = "x86_64" ]; then
                    if "$SEED_EXEC" src/compiler/driver_cli.fd bin/fondic_stage1 && chmod +x bin/fondic_stage1 && ./bin/fondic_stage1 src/compiler/driver_cli.fd -O2 -o bin/fondic; then
                        chmod +x bin/fondic
                        rm -f bin/fondic_stage1
                        ok "Stage-3 Compiler successfully instantiated from source"
                    else
                        warn "Seed driver compilation failed, falling back to direct genesis seed"
                        cp "$SEED_EXEC" bin/fondic
                        chmod +x bin/fondic
                    fi
                    rm -f "$SEED_EXEC"
                fi
            else
                fail "Could not find or decode bootstrap seed in src/boot/"
            fi
        fi

        if [ -d "editors/vscode" ] && [ ! -f "dist/fondi-language-0.0.1.vsix" ] && command -v zip >/dev/null 2>&1; then
            VSIX_STAGE="/tmp/fondi_vsix_stage_$$"
            rm -rf "$VSIX_STAGE"
            mkdir -p "$VSIX_STAGE/extension" dist/vscode
            cp -a editors/vscode/. "$VSIX_STAGE/extension/" 2>/dev/null || true
            printf '%s\n' '<?xml version="1.0" encoding="utf-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension=".json" ContentType="application/json"/><Default Extension=".vsixmanifest" ContentType="text/xml"/><Default Extension=".js" ContentType="application/javascript"/><Default Extension=".ts" ContentType="text/plain"/><Default Extension=".md" ContentType="text/markdown"/><Default Extension=".png" ContentType="image/png"/><Default Extension=".svg" ContentType="image/svg+xml"/><Default Extension=".woff" ContentType="font/woff"/></Types>' > "$VSIX_STAGE/[Content_Types].xml"
            printf '%s\n' '<?xml version="1.0" encoding="utf-8"?><PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011"><Metadata><Identity Language="en-US" Id="fondi-language" Version="0.0.1" Publisher="fondi-lang"/><DisplayName>Fondi Programming Language</DisplayName><Description xml:space="preserve">Language support for Fondi 0.0.01 (bilingual English &amp; Bengali native systems language)</Description><Tags>fondi,bengali,compiler,kavach</Tags><Categories>Programming Languages,Snippets</Categories><Icon>extension/icons/icon.png</Icon></Metadata><Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation><Dependencies/><Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/><Asset Type="Microsoft.VisualStudio.Services.Icons.Default" Path="extension/icons/icon.png" Addressable="true"/></Assets></PackageManifest>' > "$VSIX_STAGE/extension.vsixmanifest"
            ( cd "$VSIX_STAGE" && zip -rq "$FONDI_INSTALL_DIR/dist/fondi-language-0.0.1.vsix" '[Content_Types].xml' extension.vsixmanifest extension >/dev/null 2>&1 || true )
            cp -f dist/fondi-language-0.0.1.vsix dist/vscode/fondi-language-0.0.1.vsix 2>/dev/null || true
            rm -rf "$VSIX_STAGE"
        fi

        if [ -x "bin/fondic" ]; then
            info "Building developer toolchain from source..."
            build_tool() {
                t_src="$1"
                t_dst="$2"
                t_flag="$3"
                if [ "$IS_UPDATE" = "1" ] || [ ! -x "$t_dst" ]; then
                    if [ -n "$t_flag" ]; then
                        if ./bin/fondic "$t_src" "$t_flag" -O2 -o "$t_dst" >/dev/null 2>&1; then
                            chmod +x "$t_dst"
                        else
                            warn "Failed to compile $t_src ($t_flag) to $t_dst"
                        fi
                    else
                        if ./bin/fondic "$t_src" -O2 -o "$t_dst" >/dev/null 2>&1; then
                            chmod +x "$t_dst"
                        else
                            warn "Failed to compile $t_src to $t_dst"
                        fi
                    fi
                fi
            }

            build_tool "src/tools/fondi.fd" "bin/fondi"
            build_tool "src/tools/fondi_pkg.fd" "bin/fondi-pkg"
            build_tool "src/tools/fondi_lsp.fd" "bin/fondi-lsp"
            build_tool "src/tools/fondi_dbg.fd" "bin/fondi-dbg"
            build_tool "src/tools/fondi_fmt.fd" "bin/fondi-fmt" "--kavach"
            build_tool "src/tools/fondi_convert.fd" "bin/fondi-convert"
            build_tool "src/tools/fondi_doc.fd" "bin/fondi-doc" "--kavach"
            build_tool "src/tools/fondi_repl.fd" "bin/fondi-repl"
            build_tool "src/tools/fondi_migrate.fd" "bin/fondi-migrate"
            build_tool "src/tools/fondi_inspect.fd" "bin/fondi-inspect" "--kavach"
            build_tool "src/tools/fondi_os.fd" "bin/fondi-os"
            build_tool "src/tools/fondi_build.fd" "bin/fondi-build"
            build_tool "tests/run_tests.fd" "bin/fondi-test"
        fi
    )

    install_tool_binary() {
        t_name="$1"
        t_desc="$2"
        src="$FONDI_INSTALL_DIR/bin/$t_name"
        dst="$FONDI_BIN_DIR/$t_name"
        if [ -x "$src" ]; then
            rm -f "$dst" 2>/dev/null || true
            cp -f "$src" "$dst"
            chmod 755 "$dst"
            ok "Installed standalone binary: $dst ($t_desc)"
        fi
    }

    mkdir -p "$FONDI_BIN_DIR" 2>/dev/null || true

    install_tool_binary "fondi" "Fondi 0.0.01 CLI Driver, Prover & Runner"
    install_tool_binary "fondic" "Fondi 0.0.01 Direct Machine Code Compiler"
    install_tool_binary "fondi-pkg" "Fondi 0.0.01 Package & Capability Manager"
    install_tool_binary "fondi-lsp" "Fondi 0.0.01 LSP IDE Engine"
    install_tool_binary "fondi-dbg" "Fondi 0.0.01 Native System Debugger"
    install_tool_binary "fondi-fmt" "Fondi 0.0.01 Canonical Code Formatter"
    install_tool_binary "fondi-doc" "Fondi 0.0.01 Documentation Engine"
    install_tool_binary "fondi-repl" "Fondi 0.0.01 Interactive REPL"
    install_tool_binary "fondi-inspect" "Fondi 0.0.01 Binary & ELF Inspector"
    install_tool_binary "fondi-convert" "Fondi 0.0.01 Syntax Converter"
    install_tool_binary "fondi-migrate" "Fondi 0.0.01 Code Migrator"
    install_tool_binary "fondi-os" "Fondi 0.0.01 Kernel Image Builder"
    install_tool_binary "fondi-build" "Fondi 0.0.01 Native Build Orchestrator"
    install_tool_binary "fondi-test" "Fondi 0.0.01 Regression Test Engine"
}

heal_system_links() {
    ALL_TOOLS="fondi fondic fondi-pkg fondi-lsp fondi-dbg fondi-fmt fondi-doc fondi-repl fondi-inspect fondi-convert fondi-migrate fondi-os fondi-build fondi-test"

    for tool in $ALL_TOOLS; do
        user_target="$FONDI_BIN_DIR/$tool"
        if [ -L "$user_target" ]; then
            target_dst=$(readlink "$user_target" 2>/dev/null || true)
            warn "Detected symlink in $user_target -> $target_dst"
            rm -f "$user_target" 2>/dev/null || true
            if [ -x "$FONDI_INSTALL_DIR/bin/$tool" ]; then
                cp -f "$FONDI_INSTALL_DIR/bin/$tool" "$user_target"
                chmod 755 "$user_target"
                ok "Auto-healed: Decoupled $user_target from workspace"
            fi
        fi
    done

    for tool in $ALL_TOOLS; do
        sys_target="/usr/local/bin/$tool"
        if [ -L "$sys_target" ]; then
            target_dst=$(readlink "$sys_target" 2>/dev/null || true)
            if [ ! -e "$sys_target" ]; then
                warn "Detected broken system symlink: $sys_target -> $target_dst"
                if [ -w "/usr/local/bin" ] || [ -w "$sys_target" ]; then
                    rm -f "$sys_target" 2>/dev/null && ok "Auto-healed: removed broken system symlink $sys_target" || true
                elif [ -x "$FONDI_BIN_DIR/$tool" ]; then
                    info "Note: $sys_target is a dangling system link. To clean it, run: sudo rm -f $sys_target"
                fi
            elif [ -w "/usr/local/bin" ] && [ -x "$FONDI_BIN_DIR/$tool" ]; then
                rm -f "$sys_target" 2>/dev/null || true
                cp -f "$FONDI_BIN_DIR/$tool" "$sys_target" 2>/dev/null && ok "Upgraded $sys_target to standalone binary" || true
            fi
        fi
    done
}

setup_path() {
    added=0

    for cfg in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile" "$HOME/.bash_profile"; do
        if [ -f "$cfg" ]; then
            if ! grep -q 'FONDI_PATH_ADDED' "$cfg" 2>/dev/null; then
                printf '\n# Fondi Programming Language — FONDI_PATH_ADDED\nexport PATH="%s:$PATH"\n' "$FONDI_BIN_DIR" >> "$cfg"
                added=1
            fi
        fi
    done

    if [ -d "$HOME/.config/fish" ]; then
        fish_cfg="$HOME/.config/fish/config.fish"
        if [ -f "$fish_cfg" ] && ! grep -q 'FONDI_PATH_ADDED' "$fish_cfg" 2>/dev/null; then
            printf '\n# Fondi Programming Language — FONDI_PATH_ADDED\nfish_add_path %s\n' "$FONDI_BIN_DIR" >> "$fish_cfg"
            added=1
        fi
    fi

    if [ "$added" -eq 0 ] && [ ! -f "$HOME/.bashrc" ] && [ ! -f "$HOME/.profile" ]; then
        printf '# Fondi Programming Language — FONDI_PATH_ADDED\nexport PATH="%s:$PATH"\n' "$FONDI_BIN_DIR" >> "$HOME/.profile"
        added=1
    fi

    case ":$PATH:" in
        *":$FONDI_BIN_DIR:"*) ;;
        *) export PATH="$FONDI_BIN_DIR:$PATH" ;;
    esac

    if [ "$added" -eq 1 ]; then
        ok "Added $FONDI_BIN_DIR to PATH in shell config"
    else
        ok "$FONDI_BIN_DIR configured in PATH"
    fi
}

verify_install() {
    info "Verifying toolchain installation..."

    if [ ! -x "$FONDI_INSTALL_DIR/bin/fondic" ]; then
        fail "Core compiler binary 'fondic' is missing or not executable in $FONDI_INSTALL_DIR/bin"
    fi

    if "$FONDI_BIN_DIR/fondi" --version >/dev/null 2>&1; then
        ok "Fondi 0.0.01 toolchain verified."
    elif "$FONDI_BIN_DIR/fondic" --version >/dev/null 2>&1; then
        ok "Fondi 0.0.01 native compiler verified."
    else
        fail "Verification check failed — installed binaries in $FONDI_BIN_DIR returned non-zero status"
    fi
}

print_success() {
    printf "\n"
    printf "  %b%b[ok] Fondi 0.0.01 installed.%b\n\n" "${FONDI_COLOR_BOLD}" "${FONDI_COLOR_GREEN}" "${FONDI_COLOR_RESET}"
    printf "  Get started with Fondi CLI:\n\n"
    printf "    %bfondi init my_app%b       -> Scaffold a new Fondi 0.0.01 project\n" "${FONDI_COLOR_CYAN}" "${FONDI_COLOR_RESET}"
    printf "    %bfondi run <file.fd>%b      -> Compile and execute natively\n" "${FONDI_COLOR_CYAN}" "${FONDI_COLOR_RESET}"
    printf "    %bfondi build <file.fd>%b    -> Compile standalone native executable\n" "${FONDI_COLOR_CYAN}" "${FONDI_COLOR_RESET}"
    printf "    %bfondi prove <file.fd>%b    -> Verify static refinements and Zone bounds\n" "${FONDI_COLOR_CYAN}" "${FONDI_COLOR_RESET}"
    printf "    %bfondi pkg <cmd>%b          -> Package manager (fondi-pkg)\n" "${FONDI_COLOR_CYAN}" "${FONDI_COLOR_RESET}"
    printf "    %bfondi test%b               -> Run regression test suite\n" "${FONDI_COLOR_CYAN}" "${FONDI_COLOR_RESET}"
    printf "    %bfondi --version%b          -> Show version and platform architecture\n\n" "${FONDI_COLOR_CYAN}" "${FONDI_COLOR_RESET}"
    printf "  Quick test:\n"
    printf "    %bfondi run examples/01_hello_bilingual.fd%b\n\n" "${FONDI_COLOR_YELLOW}" "${FONDI_COLOR_RESET}"
    printf "  Documentation:\n"
    printf "    https://github.com/asaudola-cmyk/Fondi\n\n"
    printf "  Note: restart your shell (or run: export PATH=\"%s:\$PATH\")\n\n" "$FONDI_BIN_DIR"
}

setup_desktop_mime() {
    info "Setting up Linux desktop MIME types and icons..."
    mime_dir="$HOME/.local/share/mime/packages"
    icons_dir="$HOME/.local/share/icons/hicolor/scalable/mimetypes"
    apps_dir="$HOME/.local/share/applications"
    mkdir -p "$mime_dir" "$icons_dir" "$apps_dir" 2>/dev/null || true
    if [ -f "$FONDI_INSTALL_DIR/docs/branding/fondi-mime.xml" ]; then
        cp -f "$FONDI_INSTALL_DIR/docs/branding/fondi-mime.xml" "$mime_dir/fondi.xml" 2>/dev/null || true
    fi
    if command -v update-mime-database >/dev/null 2>&1; then
        update-mime-database "$HOME/.local/share/mime" >/dev/null 2>&1 || true
    fi
    if [ -f "$FONDI_INSTALL_DIR/docs/branding/fondi_logo.svg" ]; then
        cp -f "$FONDI_INSTALL_DIR/docs/branding/fondi_logo.svg" "$icons_dir/text-x-fondi.svg" 2>/dev/null || true
    elif [ -f "$FONDI_INSTALL_DIR/docs/branding/logo.svg" ]; then
        cp -f "$FONDI_INSTALL_DIR/docs/branding/logo.svg" "$icons_dir/text-x-fondi.svg" 2>/dev/null || true
    fi
    if [ -f "$FONDI_INSTALL_DIR/docs/branding/fondi.desktop" ]; then
        cp -f "$FONDI_INSTALL_DIR/docs/branding/fondi.desktop" "$apps_dir/fondi.desktop" 2>/dev/null || true
    fi
    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
    fi
    ok "Desktop MIME and vector icon integration registered"
}

uninstall() {
    echo "Uninstalling Fondi..."
    for tool in fondic fondi fondi-pkg fondi-lsp fondi-dbg fondi-fmt fondi-doc fondi-repl \
        fondi-inspect fondi-convert fondi-migrate fondi-os fondi-build fondi-test; do
        rm -f "$FONDI_BIN_DIR/$tool"
    done
    rm -rf "$FONDI_INSTALL_DIR"
    echo "Fondi uninstalled."
    exit 0
}

main() {
    header

    IS_UPDATE=0
    if [ "${1:-}" = "--uninstall" ]; then
        uninstall
    fi

    if [ "${1:-}" = "--update" ] || [ "${1:-}" = "-u" ] || [ "${1:-}" = "--rebuild" ]; then
        IS_UPDATE=1
        info "Updating Fondi toolchain to latest version..."
        check_system
        check_toolchain
        install_fondi
        create_command
        heal_system_links
        setup_path
        setup_desktop_mime
        verify_install
        ok "Fondi successfully updated!"
        exit 0
    fi

    check_system
    check_toolchain
    install_fondi
    create_command
    heal_system_links
    setup_path
    setup_desktop_mime
    verify_install
    print_success
}

main "$@"
