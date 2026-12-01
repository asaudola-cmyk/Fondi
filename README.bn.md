# ফন্দি ০.০.০১ (Fondi 0.0.01)

[![CI](https://github.com/asaudola-cmyk/Fondi/actions/workflows/fondi-ci.yml/badge.svg)](https://github.com/asaudola-cmyk/Fondi/actions/workflows/fondi-ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[English](README.md) | বাংলা (Bengali)

**ফন্দি (Fondi 0.0.01)** হলো একটি সেলফ-হোস্টেড, স্ট্যাটিক্যালি কম্পাইল্ড দ্বিভাষিক (বাংলা ও ইংরেজি) সিস্টেমস প্রোগ্রামিং ভাষা—যার কোর রিপোজিটরি **Lean Core আর্কিটেকচার** (Rust/Go মডেল) অনুসরণ করে। এর কম্পাইলার (`fondic`), রানটাইম, ৩-স্তরের স্ট্যান্ডার্ড লাইব্রেরি (`utso/{core,alloc,std}` + `utso/`) এবং ডেভেলপার টুলচেইন (`fondi`, `fondi-pkg`, LSP, ফরম্যাটার, ডিবাগার, ডক, REPL, ইন্সপেক্টর) সম্পূর্ণ ফন্দিতেই লেখা এবং **০% C, ০% libc, ০% LLVM ও ০% Python** ছাড়াই সরাসরি নেটিভ মেশিন কোড তৈরি করে।

## Lean Core ৪টি মূল স্তম্ভ

১. **কম্পাইলার (`src/compiler/` → `fondic`)**: বাংলা ও ইংরেজি `.fd`/`.fd` ফ্রন্টএন্ড, Zone-Escape মালিকানা যাচাই, গাণিতিক রিফাইনমেন্ট প্রুভার (`--prove`), ট্রানজিটিভ **Kavach** সক্ষমতা গ্রাফ (`uses [Io, Fs, Net, ...]` — `--kavach`), ইউনিফায়েড SSA IR, বাউন্ডেড E-Graph অপ্টিমাইজার, Chaitin-Briggs গ্রাফ-কালারিং রেজিস্টার অ্যালোকেটর, Merkle `.fdg` ক্যাশ এবং Linux Static-PIE ELF64 (`ET_DYN`, `0 RWE`), ARM64, RISC-V 64, Windows PE32+ (High-Entropy ASLR + `.reloc`), macOS Mach-O ও WASM ব্যাকএন্ড।
২. **ফ্রিস্ট্যান্ডিং রানটাইম (`src/runtime/`)**: সরাসরি কার্নেল সিসকল, জোন/স্ল্যাব মেমরি ও থ্রেড/ফাইবার এক্সিকিউশন।
৩. **৩-স্তরের স্ট্যান্ডার্ড লাইব্রেরি (`utso/`)**: `utso/core/` (`option`, `result`, `math`, `slice`, `atomic`, `simd`), `utso/alloc/` (`zone`, `pool`, `string_sso`, `map_swiss`, `table`) এবং `utso/std/` (`blake3`, `argon2id`, `deflate`, `flow`, `ring_io`, `io`, `fs`, `net`, `crypto`, `json`, `toml`, `testing`, `bench` সহ ৩২টি `.fd` মডিউল)।
৪. **ডেভেলপার টুলচেইন (`src/tools/`)**: `fondi`, `fondi-pkg` (বিকেন্দ্রীকৃত প্যাকেজ ও `fondi.lock` ক্যাপাবিলিটি ম্যানেজার), `fondi-fmt`, `fondi-lsp`, `fondi-dbg`, `fondi-doc`, `fondi-repl` ও `fondi-inspect`।

## দ্রুত উদাহরণ (`.fd`)

```fondi
import "core/option"

type Port = i64 where self >= 1 and self <= 65535

fn main() -> i64 uses [Io]
    p: Port = 443
    val = some_i64(p * 2)
    say "ফন্দি ০.০.০১ (Fondi) পোর্ট*২ = " + str(opt_i64_unwrap_or(val, 0))
    return 0
end
```

```bash
./bin/fondi run examples/01_hello_bilingual.fd
./bin/fondi prove examples/04_refinement_types_and_proof.fd
./bin/fondi check examples/03_kavach_capabilities.fd
```

## বিল্ড, টেস্ট ও ইনস্টল

```bash
git clone https://github.com/asaudola-cmyk/Fondi.git
cd fondi
make
./bin/fondi test                 # ২২১টি রিগ্রেশন টেস্ট
./bin/fondi-pkg verify-lock fondi.lock
./install.sh
```

## পরিমাপকৃত বেঞ্চমার্ক (`./bin/fondi bench --quick`)

| ওয়ার্কলোড | ফলাফল (Linux x86_64) | নোট |
|---|---|---|
| SoA `TableI64` স্ক্যান (`2048` সারি × `256` পাস) | `61 M rows/s` (`8,511 µs`) | `CLOCK_MONOTONIC` পরিমাপ |
| খাঁটি BLAKE3-256 (`128` × `256 B` ব্লক) | `7 MB/s` (`4,633 µs`) | RFC/KAT ভেরিফায়েড |
| `SwissMap` লুকআপ (`4,096` প্রোব) | `12,645 K ops/s` (`323 µs`) | ওপেন-অ্যাড্রেসড + রিহ্যাশ |
| `Zone` বাম্প/রিওয়াইন্ড (`4,000` অ্যালোক) | `20,878 K allocs/s` (`191 µs`) | রিওয়াইন্ড শেষে `0 B` অবশিষ্ট |

## লাইসেন্স

MIT License — বিস্তারিত [LICENSE](LICENSE) ফাইলে।
