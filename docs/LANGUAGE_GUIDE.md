# Fondi Language Guide (ফন্দি ভাষার গাইড)

Fondi 0.0.01 supports canonical `.fd` syntax as well as English, Bengali, and `@`-directive `.fd` syntax. All forms lower into the same AST and compile directly to native machine code.

## 1. Hello World (`.fd`)

English:

```fondi
import "core/option"

fn main() -> i64 uses [Io]
    val = some_i64(42)
    say "Hello from Fondi 0.0.01: " + str(opt_i64_unwrap_or(val, 0))
    return 0
end
```

Bengali (বাংলা):

```fondi
কাজ প্রধান() -> পূর্ণ৬৪ ক্ষমতা [Io]
    বলো "হ্যালো ফন্দি ০.০.০১!"
    ফেরত ০
end
```

Compile and run:

```bash
./bin/fondi run examples/01_hello_bilingual.fd

# Or compile directly with fondic:
./bin/fondic examples/01_hello_bilingual.fd -O2 -o hello
./hello
```

## 2. Core Types & Literals

- **Signed integers (`i64` / `পূর্ণ৬৪`)**: `42`, `-10`, `০`, `৪২`, `0xFF` (Bengali digits `০`–`৯` parse identically to `0`–`9`).
- **Floating-point (`f64` / `দশমিক৬৪`)**: `3.14`, `0.5`.
- **Strings (`str` / `পাঠ্য`)**: UTF-8 strings with interpolation `"value={x}"`.
- **Booleans (`bool` / `যুক্তি`)**: `true` / `সত্য` (`1`), `false` / `মিথ্যা` (`0`).
- **Refined Types (`where` / `শর্ত`)**:

```fondi
type Port = i64 where self >= 1 and self <= 65535
```

Verify static refinements at compile time:

```bash
./bin/fondi prove examples/04_refinement_types_and_proof.fd
```

## 3. Control Flow & Pattern Matching

```fondi
fn classify(x: i64) -> i64 uses [Io]
    if x > 10
        say "greater"
    elif x == 10
        say "equal"
    else
        say "smaller"
    end
    return x
end
```

- Loops: `while cond ... end` (`যতক্ষণ ...`) and `for` / `defer` (LIFO cleanup on function return).
- Pattern matching: `match expr` (`মিল` / `মেলাও`) with `case` (`ঘটনা` / `ক্ষেত্র`).
- Structured exceptions: `try ... catch err ... end` (`চেষ্টা ... ধরো ...`) with `throw` (`নিক্ষেপ`).

## 4. Structs, Zones & Columnar Tables

```fondi
struct Point
    x: i64
    y: i64
end

table Metrics
    ts: i64
    val: i64
end
```

Use scoped `zone` blocks (`utso/alloc/zone.fd`) for deterministic LIFO scratch allocations checked by the compiler's zone-escape analyzer.

## 5. Capabilities & Kavach (`uses` / `--kavach`)

Declare required side effects on functions:

```fondi
fn log_value(v: i64) -> i64 uses [Io]
    say str(v)
    return v
end
```

Run full typecheck + zone-escape + capability audit:

```bash
./bin/fondi check examples/03_kavach_capabilities.fd
```

With `--kavach`, direct hardware operations (`syscall`, `mem_write`, `mem_read`) must reside in `silicon_*` or `সিলিকন_*` functions. External C/object symbols require `extern fn ...` and `uses [Abi]`.

## 6. Modules & Multi-File Incremental Builds

Import from the 3-tier standard library (`utso/core`, `utso/alloc`, `utso/std`) or `utso/`:

```fondi
import "core/option"
import "alloc/map_swiss"
import "std/blake3"
```

Incremental single-file or multi-module object builds:

```bash
./bin/fondi build -i app.fd -o app -O2
./bin/fondi build mod_a.fd mod_b.fd -o app
```

## 7. Cross-Compilation Targets

```bash
# Linux x86_64 Static-PIE ELF64 (default)
./bin/fondic app.fd -O2 -o app

# Windows x86_64 PE32+ / macOS Mach-O 64
./bin/fondic app.fd -o app.exe --target=windows
./bin/fondic app.fd -o app_macos --target=macos

# ARM64 / RISC-V 64 / WebAssembly / Object (.o)
./bin/fondic app.fd -o app_arm64 --target=arm64
./bin/fondic app.fd -o app_rv64 --target=riscv64
./bin/fondic app.fd -o app.wasm --target=wasm
./bin/fondic mod.fd --emit=obj -o mod.o
```

## 8. Bilingual Keyword Quick Reference

| Concept | English | Bengali | Directive |
|---|---|---|---|
| Function | `fn` | `ফাংশন` / `কাজ` | `@fn` ... `@end` |
| Struct | `struct` | `গঠন` / `কাঠামো` | `@struct` ... `@end` |
| Return | `return` | `ফেরত` | `return` |
| If / Else | `if` / `else` | `যদি` / `নাহলে` / `নতুবা` | `@if` / `@else` / `@end` |
| While | `while` | `যতক্ষণ` | `@while` ... `@end` |
| Break / Continue | `break` / `continue` | `থামো` / `চলো` | `break` / `continue` |
| Print | `say` / `println` | `বলো` / `দেখাও` | `say` / `println` |
| Import | `import` / `include` | `আমদানি` / `অন্তর্ভুক্ত` | `import` / `include` |
| Capability / Refined | `uses` / `where` | `ক্ষমতা` / `শর্ত` | `uses` / `where` |
| Zone / Table | `zone` / `table` | `ছক` / `সারণি` | `zone` / `table` |
| True / False | `true` / `false` | `সত্য` / `মিথ্যা` | `1` / `0` |
