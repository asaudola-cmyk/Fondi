# ফন্দি ০.০.০১ (`Fondi 0.0.01`) — সংরক্ষণশীল ক্ষেত্র-কলন (CMC) ও উত্তর-১৯৭০ স্বতন্ত্র কম্পিউটিং মহাপরিকল্পনা

> **স্থায়ী ভার্সন লক:** `0.0.01` *(ব্যবহারকারী পরিবর্তন না বলা পর্যন্ত অপরিবর্তিত; কোনো গিট ট্যাগ বা GitHub Release নয়)*  
> **সার্বভৌম নীতি:** `০% C` · `০% libc` · `০% LLVM` · `০% GCC/Clang` · `০% GNU as/ld` · `০% Python` · `০% Stub/Fake`  
> **বুটস্ট্র্যাপ ও নিরাপত্তা নীতি:** `src/compiler/driver_cli.fd` থেকে `Stage-2 == Stage-3` বিট-টু-বিট অভিন্ন Static-PIE (`ET_DYN`), `bin/*`-এ `0 RWE` (কঠোর `W^X`), এবং সব পর্বে ৬/৬ GitHub CI `GREEN`।

---

## ১. মূল দর্শন ও বৈজ্ঞানিক ভিত্তি (Executive Vision & First-Principles Manifesto)

গত ৭০ বছর ধরে (Fortran ১৯৫৭ এবং Unix/C ১৯৭২ থেকে আজকের C++, Java, Go, Rust, Zig, Python পর্যন্ত) পৃথিবীর প্রায় প্রতিটি প্রোগ্রামিং ভাষা ১৯৪৫ সালের একই **ধ্বংসাত্মক ১-ডি স্টেট-মিউটেশন + টেক্সট-ফাইল + `.o` লিংকার + পয়েন্টার-স্যুপ + গ্লোবাল অ্যাম্বিয়েন্ট অথরিটি** চক্রের ভেতর আটকে আছে।

অথচ বাস্তব মহাবিশ্ব ও আধুনিক ৩-ন্যানোমিটার সিলিকন চলে পাঁচটি অলঙ্ঘনীয় ভৌত ও গাণিতিক নিয়মে:
1. **তাপগতিবিদ্যা (Landauer's Principle):** তথ্য ধ্বংস করলে এন্ট্রপি বাড়ে ($\Delta E \ge k_B T \ln 2$), মাল্টি-কোরে ক্যাশ-ইনভ্যালিডেশন ঝড় ওঠে এবং সময়ের বিপরীতমুখিতা নষ্ট হয়।
2. **শ্যানন তথ্যতত্ত্ব ও DRAM শক্তি-দেয়াল:** ৩nm চিপে ১টি ৬৪-বিট ALU যোগে খরচ $\sim 0.05\text{ pJ}$, কিন্তু DRAM থেকে ৬৪ বিট আনতে খরচ $\sim 640\text{ pJ}$ (**$\sim ১২,৮০০\times$ বেশি শক্তি**)। সমস্যা যোগ-বিয়োগে নয় — **অপ্রয়োজনীয় বিট টানাটানিতে**।
3. **নিউটন-লিবনিজ বিচ্ছিন্ন অন্তরকলন ($\mathbb{Z}$-Module Calculus):** ছোট পরিবর্তনের জন্য পুরো $O(N)$ ডেটা আবার গণনা করা প্রাকৃতিক নিয়মবিরুদ্ধ; পরিবর্তন শুধু ডেল্টা $|\Delta X|$-এর সমানুপাতিক হওয়া উচিত।
4. **স্থান-কাল জ্যামিতি (Hong-Kung সীমা ও ২ডি/৩ডি তারের বিলম্ব):** ১-ডি ফ্ল্যাট মেমরি অ্যাড্রেসিং L1/L2/L3 ও TLB-তে অনিবার্য ক্যাশ মিস তৈরি করে; ক্যাশ-অবলিভিয়াস টপোলজিতে তাত্ত্বিক সর্বনিম্ন $Q \ge \Omega(\text{Ops}/\sqrt{M})$ অর্জন করা যায়।
5. **আপেক্ষিকতা ও ল্যাটিস কার্যকারণ (Light-Cone Causality & CALM Theorem):** কোনো পরম গ্লোবাল ঘড়ি নেই; মিউটেক্স ও অ্যাটমিক `CAS` লড়াই ছাড়াই Commutative–Associative–Idempotent সেমিল্যাটিস (`⊔`) দিয়ে রৈখিক মাল্টি-কোর স্কেলিং সম্ভব।

**আমাদের ঐতিহাসিক সিদ্ধান্ত:**  
আমরা কারো ভাষা, কম্পাইলার আর্কিটেকচার, `POSIX`, `Cargo/SemVer`, বা `GDB`-এর পুরোনো লুপ অনুসরণ করব না। আমরা আমাদের **সংরক্ষণশীল ক্ষেত্র-কলন (Conservative Manifold Calculus — CMC)**-এর ৬টি গাণিতিক-ভৌত সূত্র এবং **উত্তর-১৯৭০ ৭টি স্থাপত্য-বিপ্লব (Post-1970s Revolutions)** একত্র করে **একটিমাত্র ৮-স্তম্ভের অভিন্ন, পিওর-ফন্দি কম্পিউটিং ইঞ্জিন** হিসেবে সম্পূর্ণ প্রজেক্টটি (`src/compiler/`, `src/runtime/`, `utso/`, `src/tools/`) নতুন করে গড়ে তুলব।

### একীভূত ৮-স্তম্ভ স্থাপত্য ডায়াগ্রাম

```mermaid
flowchart TD
    SRC["দ্বিভাষিক ফন্দি সোর্স (.fd বাংলা/ইংরেজি)"] --> SUTRA["স্তম্ভ ১: সূত্র-অন্তরজ (Sutra Merkle Graph DB + @delta Derivative)"]
    SUTRA --> NIYAMA["স্তম্ভ ২: নিয়ম-সমতা গ্রাফ (100% Unified RVSDG + Whole-Function E-Graph + @grad)"]
    NIYAMA --> KAVACH["স্তম্ভ ৭: কবচ-প্রমাণ (budget[...] Physical Types + Secret Constant-Time + Zero Ambient Authority)"]
    NIYAMA --> SAMA["স্তম্ভ ৩: সমমুখী-কাল (<-> Landauer Bijective Codegen + O(1)-Mem Autodiff + Zero-Log Rewind)"]
    NIYAMA --> KSHETRA["স্তম্ভ ৪: ক্ষেত্র-বায়ু (Thread-Local Regions + Perceus FBIP + Handle<T>)"]
    NIYAMA --> STAMBHA["স্তম্ভ ৫: স্তম্ভ-ম্যানিফোল্ড (Shannon Sub-Byte SWAR/SIMD + Hilbert/vEB Topology)"]
    NIYAMA --> PRAVAHA["স্তম্ভ ৬: প্রবাহ-আলোক (Relativistic Light-Cone Lattice + Colorless N:M --sim-seed)"]
    KAVACH --> SROTA["স্তম্ভ ৮: এক-স্রোত ৩২-অপারেশন রিং HAL (Linux/Win64/macOS/ARM64/RV64/WASM/BareMetal + Verilog/SPIR-V)"]
    SAMA --> SROTA
    KSHETRA --> SROTA
    STAMBHA --> SROTA
    PRAVAHA --> SROTA
```

---

## ২. সংরক্ষণশীল ক্ষেত্র-কলন ও ৮টি একীভূত স্তম্ভ (গভীর গাণিতিক ও ইঞ্জিনিয়ারিং নকশা)

নিচে প্রতিটি একীভূত স্তম্ভের **(ক) গণিত/পদার্থবিজ্ঞান সূত্র**, **(খ) ফন্দির নতুন সিনট্যাক্স ও সেমান্টিক্স**, **(গ) কম্পাইলার/রানটাইম অ্যালগরিদম** এবং **(ঘ) বাস্তব ভৌত লাভ** স্পষ্টভাবে নির্ধারণ করা হলো।

---

### স্তম্ভ ১ — `সূত্র-অন্তরজ` (`Sutra-Delta`): কনটেন্ট-অ্যাড্রেসড সেমান্টিক গ্রাফ ও `@delta` বিচ্ছিন্ন প্রোগ্রাম অন্তরকলন

*(একীভূত: Rev 1 Sutra `.fdg` গ্রাফ + CMC স্তম্ভ ২ `@delta` অন্তরজ)*

#### ক) গাণিতিক সূত্র
1. **সেমান্টিক পরিচয় (Alpha-Normalized Merkle Hash):** প্রতিটি ফাংশন, টাইপ, ইফেক্ট ও প্রুফ নোড $v$-এর পরিচয়:
   $$H(v) = \text{SHA256}\big(\text{Op}(v) \,\|\, \text{NormType}(v) \,\|\, \text{Budget}(v) \,\|\, \text{Cap}(v) \,\|\, \text{ProofFlags}(v) \,\|\, \bigoplus_{u \in \text{Deps}(v)} H(u)\big)$$
   * আলফা-নরমালাইজেশনের ফলে কমেন্ট, হোয়াইটস্পেস বা লোকাল ভ্যারিয়েবলের নাম বদলালেও $H(v)$ বদলায় না।
2. **বিচ্ছিন্ন অন্তরকলন ($\mathbb{Z}$-Module Exact Finite Difference):** একটি সংগ্রহকে $M: K \to \mathbb{Z}$ (মাল্টিসেট, যেখানে যোগ $+1$, বিয়োগ $-1$) ধরলে, যেকোনো পিওর কোয়েরি বা ট্রান্সফরমেশন $Q(X)$-এর নিখুঁত অন্তরজ $\Delta Q$:
   $$Q(X \oplus \Delta X) = Q(X) \oplus \Delta Q(X, \Delta X)$$
   * **লিনিয়ার অপারেটর** (`map`, `filter`, `sum`, `count`): $\Delta L(X, \Delta X) = L(\Delta X)$ — মূল ডেটা $X$ ছোঁয়ারই দরকার নেই!
   * **দ্বি-উপাদান জয়েন/গুণন (লাইবনিজ প্রোডাক্ট রুল):**
     $$\Delta(A \bowtie B) = (\Delta A \bowtie B) \oplus (A \bowtie \Delta B) \oplus (\Delta A \bowtie \Delta B)$$
   * **মোনোটোনিক-বহির্ভূত অ্যাগ্রিগেট** (`min`, `max`, `group_by`, `distinct`): ইনক্রিমেন্টাল র‍্যাডিক্স/বাক্স-ট্রি স্টেট $\Sigma(X)$ দিয়ে $O(\log N)$ বা $O(1)$ আপডেট।

#### খ) নতুন ফন্দি সিনট্যাক্স
```fondi
@delta
fn active_revenue(orders: table Order, region_id: i64) -> i64 uses []
    // ডেভেলপার সাধারণ O(N) লজিক লিখবে; কম্পাইলার স্বয়ংক্রিয়ভাবে O(|Δorders|) ডেল্টা মেশিন বানাবে
    return orders
        |> where_col(o -> o.region == region_id and o.paid == 1)
        |> sum_col(o -> o.amount)
end
```

#### গ) কম্পাইলার ও প্রজেক্ট ইঞ্জিন
* টেক্সট ফাইল `#include`/`import` দিয়ে প্রতিবার ১,২৪,৭৬৯ লাইন বান্ডলিং সম্পূর্ণ বন্ধ হবে।
* স্থায়ী `.sutra/store.fdg` বাইনারি গ্রাফ ডেটাবেসে ফাংশন, স্ট্রাক্টের পূর্ণ ফিল্ড-টাইপ (`sch_field_type_map`), `MapLit`/`MatchStmt`-এর সম্পূর্ণ সাব-ট্রি এবং `proof_flags` সবকিছু ট্রানজিটিভ হ্যাশড থাকবে (যা বর্তমান `src/compiler/backend/formats/lpo/fdg_cache.fd`-এর স্টেল-ক্যাশ বাগ সম্পূর্ণ নির্মূল করবে)।
* যে ফাংশনের $H(v)$ বদলায়নি তা **০ বার** রি-কম্পাইল হবে; এমনকি **ফন্দি কম্পাইলারের নিজের টাইপ-চেকার ও কোডজেনও `@delta`-র মাধ্যমে শুধু পরিবর্তিত নোড আপডেট করবে**।

#### ঘ) ভৌত লাভ
* **ইনক্রিমেন্টাল বিল্ড ও কম্পাইলেশন:** `fondic` সেলফ-বিল্ড ৩৫–৬০ সেকেন্ড থেকে নেমে **সাব-সেকেন্ড ($\sim ১০০\times$ দ্রুত)**।
* **অ্যাপ্লিকেশন রিয়েল-টাইম কোয়েরি/UI:** $O(N)$ থেকে $O(|\Delta X|)$ — **$1,000\times$–$100,000\times$ দ্রুত**।

---

### স্তম্ভ ২ — `নিয়ম-সমতা গ্রাফ` (`Niyama-EGraph`): ১০০% ইউনিফাইড RVSDG + Whole-Function E-Graph + `@grad`

*(একীভূত: Rev 2 ১০০% RVSDG ও E-Graph + `@grad` অটোডিফ + সিলিকন-প্রকৃত কোডজেন)*

#### ক) গাণিতিক সূত্র
1. **RVSDG (Regional Value-State Dependence Graph):** কোনো লিনিয়ার পাস অর্ডার নয়, কোনো লিগ্যাসি টোকেন-ব্যাকএন্ড নয়। লুপ ($\theta$-নোড), ব্রাঞ্চ ($\gamma$-নোড) ও স্টেট-এজ একটি হায়ারার্কিক্যাল ডেটাফ্লো গ্রাফে থাকে — **Control-Flow ও Data-Flow একাকার**।
2. **Acyclic E-Graph (`Aegraph`) + GVN + ক্যাশড বাউন্ডেড স্যাচুরেশন + `@grad`:** ডিফল্ট `-O1`/`-O2` বিল্ডে $O(2^k)$ বিস্ফোরণ এড়াতে লিনিয়ারিথ্মিক **`Aegraph` + GVN-on-Demand** এবং **AC-Flattened** যোগ/গুণ ব্যবহৃত হবে; শুধু `@hot` বা `-O3` নোডে বাউন্ডেড ই-গ্রাফ স্যাচুরেশন চলে `.sutra/`-তে ক্যাশ হবে:
   * ফন্দির নিজস্ব পিওর-ফন্দি **Bit-Blasting Equivalence Prover** ([rule_prover.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/semantics/rule_prover.fd) — ০% Z3/C++/Python) দিয়ে প্রমাণিত রিরাইট রুলবুক + **টার্গেট-নির্দিষ্ট ভৌত কস্ট-মডেল এক্সট্রাকশন**:
     $$C(e) = w_{\text{cyc}} \cdot \text{Cycles}_{\text{target}}(e) + w_{\text{spill}} \cdot \text{Spills}(e) + w_{\text{cache}} \cdot \text{MemBytes}(e) + w_{\text{eng}} \cdot \text{pJ}(e)$$
3. **রিভার্স-মোড অটোডিফ (`@grad` / `ঢাল`):** চেইন রুল ($\frac{\partial L}{\partial x} = \sum_{y \in \text{uses}(x)} \frac{\partial L}{\partial y} \frac{\partial y}{\partial x}$) সরাসরি RVSDG গ্রাফে রিভার্স গ্রাফ তৈরি করে — Python/PyTorch ছাড়াই নেটিভ AVX2/NEON/SPIR-V গ্রেডিয়েন্ট কোড!

#### খ) নতুন ফন্দি সিনট্যাক্স
```fondi
@grad
fn loss(w: manifold f64[1024], x: manifold f64[1024], target: f64) -> f64 uses []
    pred = dot_product(w, x)
    err = pred - target
    return err * err
end

// কম্পাইলার স্বয়ংক্রিয়ভাবে `grad_loss(w, x, target)` সংশ্লেষ করবে — ০% PyTorch, ০% ডাইনামিক টেপ।
```

#### গ) কম্পাইলার পরিবর্তন (বর্তমান বোতলনেক নির্মূল)
* বর্তমান [ast_to_ssa.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/middleend/ast_to_ssa.fd)-এর **৭২টি `ctx_has_unsupported = 1` এক্সিট পয়েন্ট**, `ssa_normalize_type`-এর টাইপ বাদ পড়া (`u64`, `usize`, `list<T>`, `dict<K,V>`, `*T`), এবং `main`/closure/`match`/`try-catch` ব্যান সম্পূর্ণ তুলে দিয়ে **১০০% RVSDG লোয়ারিং**।
* বর্তমান [pass_egraph.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/middleend/opt/passes/pass_egraph.fd)-এর "এক-ব্লক + শুধু-ইন্টিজার" সীমা ভেঙে **হোল-ফাংশন + ফ্লোট + ম্যাজিক ডিভিশন + ভেক্টর ই-গ্রাফ**।
* বর্তমান [ssa_lowerer.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/ssa_lowerer.fd)-এর x86_64 অ্যাকুমুলেটর-বোতলনেক (`mov rax, a; mov rcx, b; add rax, rcx; mov dst, rax`), ৯-ইন্সট্রাকশনের `OP_CMP`+`OP_BR` এবং লুপের ভেতর `movabs` পুরোপুরি বাদ দিয়ে **ডিরেক্ট ২-অ্যাড্রেস `reg-reg`/`reg-imm`/`lea` + `cmp/jcc` ফিউশন + প্রিহেডার কনস্ট্যান্ট হোইস্টিং**।

#### ঘ) ভৌত লাভ
* লিগ্যাসি ৪টি টোকেন ব্যাকএন্ডের হাজার হাজার লাইন ডুপ্লিকেট কোড বিলুপ্ত (কম্পাইলার বাইনারি ছোট ও দ্রুত)।
* x86_64/ARM64/RISC-V-এ স্কেলার লুপ **GCC `-O3`-এর ৯৫%–১১০% গতি** (`Suite 1` `12.02 ms` → $\le 7.9\text{ ms}$)।

---

### স্তম্ভ ৩ — `সমমুখী-কাল` (`Samamukhi-Kala`): ল্যান্ডাওয়ার দ্বিমুখী কম্পিউটিং (`<->`) ও জিরো-লগ টাইম-ট্র্যাভেল

*(একীভূত: CMC স্তম্ভ ১ Landauer Reversible Morphisms `<->` + Rev 6 Zero-Log Time-Travel)*

#### ক) পদার্থবিজ্ঞান ও গাণিতিক সূত্র
* ল্যান্ডাওয়ারের নীতি অনুযায়ী তথ্য মুছে না ফেললে অপারেশনটি **বাইজেক্টিভ (Bijective)** — অর্থাৎ এক-এক এবং উপরিচিত্রণ ($f: A \leftrightarrow B$):
  $$f^{-1}(f(x)) \equiv x \quad \text{এবং} \quad f(f^{-1}(y)) \equiv y$$
* **ফেইস্টেল / লিফটিং রূপান্তর (Reversible Lifting):** যেকোনো নন-লিনিয়ার ফাংশন $g(x)$ থেকে রিভার্সিবল রূপান্তর বানানো যায় তথ্য না হারিয়েই:
  $$y \leftarrow y \oplus g(x) \quad \Longleftrightarrow \quad y \leftarrow y \oplus g(x)$$
  $$y \leftarrow y + g(x) \pmod{2^{64}} \quad \Longleftrightarrow \quad y \leftarrow y - g(x) \pmod{2^{64}}$$
  কম্পাইলার প্রোগ্রামের স্টেটমেন্ট ক্রম উল্টে দিয়ে এবং প্রতিটি আনকল-যোগ্য অপারেটরকে তার বীজগাণিতিক বিপরীতে রূপান্তর করে স্বয়ংক্রিয়ভাবে $f^{-1}$ জেনারেট করবে।

#### খ) নতুন ফন্দি সিনট্যাক্স
```fondi
// ১. একবার লিখলেই Encode ও Exact Verified Decode দুটোই তৈরি হয়
bij fn packet_wire(header: u64, payload_len: u32) <-> (w0: u64, w1: u32)
    header ^= (payload_len as u64) * 0x9E3779B97F4A7C15
    w0 = header
    w1 = payload_len ^ (header as u32)
end
// অটো-জেনারেটেড: packet_wire_inv(w0, w1) -> (header, payload_len)

// ২. ফিক্সড-পয়েন্ট মডিউলার রিংয়ে রিভার্সিবল নিউরাল/ফিজিক্স ব্লক (IEEE-754 রাউন্ডিং ক্ষয়মুক্ত O(1) অটোডিফ!)
bij fn rev_residual_step(x1: manifold q32_32[N], x2: manifold q32_32[N], w: manifold f32[N])
    // ভেতরের g(x) স্ট্রিক্ট নন-কন্ট্র্যাক্টেড ফ্লোটে চলবে, আর স্টেট যোগ-বিয়োগ হবে নিখুঁত Z/2^64Z রিংয়ে
    x2 += quantize_q32_32(affine_gelu(dequant_f32(x1), w))
    x1 += quantize_q32_32(affine_norm(dequant_f32(x2), w))
end
```

#### গ) কম্পাইলার ও ডিবাগার মেকানিক্স
* কম্পাইল-টাইম প্রমাণক যাচাই করে যে কোনো ভ্যারিয়েবল নিজেকে ব্যবহার করে ওভাররাইট করছে না ($y \leftarrow y + g(y)$ নিষিদ্ধ; কেবল $y \leftarrow y + g(x)$ যেখানে $x \notin \text{Modified}(y)$ বৈধ)।
* ডিবাগ মোড (`--kala-rev`) চালানোর সময় কোনো এক্সিকিউশন হিস্ট্রি/মেমরি লগ স্টোর না করেই `fondi-dbg` **বিপরীত মেশিন কোড ($f^{-1}$) চালিয়ে প্রোগ্রামকে পেছনের ধাপে (`step_back`) ফিরিয়ে আনতে পারে**।
* যেখানে নন-রিভার্সিবল বাইরের I/O আছে (যেমন নেটওয়ার্ক রিড), শুধু সেই ক্ষুদ্র বাউন্ডারি ইভেন্টটাই সার্কুলার ল্যান্ডাওয়ার-ট্রেইল বাফারে সেভ হবে — ভেতরের কোটি কোটি পিওর অপারেশনের **০ বাইট** লগ লাগবে।

---

### স্তম্ভ ৪ — `ক্ষেত্র-বায়ু` (`Kshetra-Vayu`): থ্রেড-লোকাল রিজিয়ন + Perceus FBIP + নেটিভ `Handle<T>`

*(একীভূত: Rev 3 জিরো-STW-GC ও জিরো-`'a` মেমরি + ল্যান্ডাওয়ার ইন-প্লেস রিউইজ)*

#### ক) গাণিতিক ও মেমরি মডেল
1. **থ্রেড-লোকাল ক্ষেত্র (Per-Thread / Per-Fiber Isolated Regions):** বর্তমান [runtime_arena.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/targets/x86_64/runtime_arena.fd)-এর বিপজ্জনক গ্লোবাল `_heap_ptr` রোলব্যাক সম্পূর্ণ বিলুপ্ত হবে। প্রতিটি টাস্ক/ফাইবার তার নিজস্ব পেজ-ভিত্তিক রিজিয়ন ডেসক্রিপ্টরে ($O(1)$ পয়েন্টার-বাম্প ও $O(1)$ আনওয়াইন্ড-সেফ রিসেট) কাজ করবে — থ্রেডের ভেতর লক **০**।
2. **Tofte-Talpin Region Inference (কোনো `'a` সিনট্যাক্স নয়):** কম্পাইলার RVSDG ডেটাফ্লো থেকে স্বয়ংক্রিয়ভাবে ইনফার করবে কোন ডেটা কেবল ফাংশনের ভেতর বাঁচে (Stack/Region $\rho_0$) এবং কোনটা কলার বা চ্যানেলে এস্কেপ করে (Parent Region $\rho_1$ বা Shared Ownership)।
3. **Perceus Functional-But-In-Place (FBIP) মেমরি রিউইজ:** ডায়নামিক ভ্যালুর শেষ ব্যবহার (`last-use`) যেখানে হয়, সেখানে যদি নতুন একই আকারের অবজেক্ট তৈরি হয়, কম্পাইলার `free` + `alloc` না করে **ঠিক সেই একই মেমরি অ্যাড্রেস ও ক্যাশ-লাইন সাথে সাথে পুনর্ব্যবহার করবে** — এতে `malloc` স্পিনলক ছাড়াই ইন-প্লেস মিউটেশনের গতি মিলবে।
4. **বিল্ট-ইন জেনারেশনাল স্লট-হ্যান্ডেল (`Handle<T>`):** সাইক্লিক গ্রাফ, গেম এন্টিটি, AST বা ডায়নামিক অবজেক্টের জন্য ৬৪-বিট ফিক্সড-উইডথ টাইপ:
   $$\text{Handle} = \underbrace{\text{Generation}_{24\text{-bit}}}_{\text{অ্যাবা-প্রতিরোধী}} \,\|\, \underbrace{\text{Index}_{40\text{-bit}}}_{O(1)\text{ স্লট}}$$
   ড্যাংলিং পয়েন্টার ও Use-After-Free গাণিতিকভাবে অসম্ভব, এবং কোনো Stop-the-World GC পজ নেই।

*(নোট: পুরোনো C-সিনট্যাক্স `--unsafe` বা লিগ্যাসি কম্প্যাটিবিলিটি ছাড়া ডিফল্ট মোডে গ্লোবাল STW GC অবসর পাবে।)*

---

### স্তম্ভ ৫ — `স্তম্ভ-ম্যানিফোল্ড` (`Stambha-Manifold`): শ্যানন এন্ট্রপি প্যাকিং + হোমোমরফিক SWAR/SIMD + ক্যাশ-অবলিভিয়াস টপোলজি

*(একীভূত: CMC স্তম্ভ ৩ শ্যানন প্যাকিং + CMC স্তম্ভ ৪ Hilbert/vEB ম্যানিফোল্ড + Rev 4 কলামার `table`/`|>`) *

#### ক) গণিত ও পদার্থবিজ্ঞান সূত্র
1. **শ্যানন এন্ট্রপি বিট-প্যাকিং ($H_0$):** কোনো রিফাইনমেন্ট টাইপ $T = \{v \in \mathbb{Z} \mid a \le v \le b\}$ সংরক্ষণের সর্বনিম্ন বিট:
   $$b(T) = \lceil \log_2(b - a + 1) \rceil$$
   ফন্দির `table` বা `manifold<T>` কলাম মেমরিতে $64$-বিট অপচয় না করে **অফসেট $(v - a)$-কে $b(T)$-বিটে ডেন্স-প্যাকড বিটপ্লেন বা ওয়ার্ড-স্লাইসে** রাখবে।
2. **Strip-Mined SWAR/SIMD + Vertical BitWeaving (ওভারফ্লো-মুক্ত সমান্তরাল গণনা):** পুরোনো ১-বিট গার্ড বিট ২য় যোগেই ওভারফ্লো করে বলে ফন্দিতে ব্যবহৃত হবে **Strip-Mined Hierarchical Accumulator** (স্থানীয় উপ-সমষ্টি $\le B$ পর্যায়ক্রমে বড় অ্যাকুমুলেটরে ফোল্ড) এবং ফিল্টার প্রেডিকেটের জন্য **Vertical BitWeaving** (বিট-প্লেন ভিত্তিক ৬৪টি রো একসাথে `<`/`==` বিট-মাস্কিং):
   $$\text{PackedOp}(X, Y) \implies \text{Unpack}(X) \text{ ছাড়াই } 100\% \text{ ওভারফ্লো-মুক্ত সমান্তরাল ফলাফল}$$
3. **পোর্টেবল ALU Dilated Morton/Hilbert ও van Emde Boas (`manifold<T>`):** x86-নির্ভর ধীর `PDEP` বাদ দিয়ে সব আর্কিটেকচারে (x86_64, ARM64, RV64, Verilog) মাত্র ২–৪ সাইকেলে চলা ৬-ধাপ শিফট-মাস্ক **Dilated Integer Morton ($Z$-order)** ও Hilbert বক্ররেখায় ২ডি/৩ডি টেনসর বসানো হবে, আর ইনডেক্স থাকবে **van Emde Boas রিকার্সিভ লেআউটে** — ফলে Hong-Kung তাত্ত্বিক সর্বনিম্ন ক্যাশ-মিস $Q \ge \Omega(\text{Ops}/\sqrt{M})$ অর্জিত হবে।

#### খ) ফন্দির নতুন সিনট্যাক্স ও কোডজেন
```fondi
type Age = i64 where 0 <= self <= 127    // H0 = 7 bits -> 16 বা 32 জন এক AVX2 রেজিস্টারে!

table Users
    age: Age
    score: u16
    region: u8
end

// কোন পয়েন্টার-চেজিং নেই — RVSDG সরাসরি homomorphic SWAR/AVX2 + table_col লোয়ার করবে
fn count_adults_score(u: Users) -> i64 uses []
    return u |> where_col(row -> row.age >= 18) |> sum_col(row -> row.score)
end

// ২ডি/৩ডি টেনসর স্বয়ংক্রিয়ভাবে Z-order / Hilbert ম্যানিফোল্ডে
fn heat_step(grid: manifold<f64, layout=Hilbert, [1024, 1024]>) ...
```

---

### স্তম্ভ ৬ — `প্রবাহ-আলোক` (`Pravaha-Alok`): আপেক্ষিকতার আলোক-শঙ্কু সেমিল্যাটিস (`lattice`) ও কালারলেস N:M ডিটারমিনিস্টিক সিমুলেটর

*(একীভূত: CMC স্তম্ভ ৫ `lattice` কনকারেন্সি + Rev 6 Colorless N:M Ring-I/O + `--sim-seed` টাইম-ট্র্যাভেল)*

#### ক) পদার্থবিজ্ঞান ও গাণিতিক সূত্র
1. **আলোক-শঙ্কু ও CALM উপপাদ্য:** আপেক্ষিকতায় স্পেস-লাইক ($ds^2 = c^2 \Delta t^2 - \Delta x^2 < 0$) ঘটনাগুলোতে গ্লোবাল লক অর্থহীন। যেকোনো শেয়ার্ড অবজেক্ট যদি **Join-Semilattice $(L, \sqcup, \bot)$** মেনে চলে:
   $$\forall a,b,c \in L: \quad a \sqcup b = b \sqcup a, \quad (a \sqcup b) \sqcup c = a \sqcup (b \sqcup c), \quad a \sqcup a = a$$
   তাহলে **Nটি থ্রেড বা Nটি রিমোট নোড কোনো লক, মিউটেক্স, বা Raft-সমন্বয় ছাড়াই** নিজস্ব প্রাইভেট ক্যাশ-লাইনে আপডেট করে শুধু শেষে `a ⊔ b` করলে চূড়ান্ত স্টেট ১০০% অভিন্ন হবে!
2. **কালারলেস (Colorless) N:M ওয়ার্ক-স্টিলিং ও `Kala` ভার্চুয়াল সময়:** ফন্দিতে কোনো `async fn` বনাম `sync fn` রঙ-বিভাজন নেই। সব টাস্ক চলে একটি পার্সিস্টেন্ট Chase-Lev + `Srota` রিং-I/O শিডিউলারে। আর `--sim-seed=<S>` দিলে পুরো নেটওয়ার্ক, র‍্যান্ডমনেস, শিডিউলিং ও ক্লক একটি **ডিটারমিনিস্টিক ভার্চুয়াল টাইম ইঞ্জিনে** চলে — কোটিতে ১ বার ঘটা ডিস্ট্রিবিউটেড বাগও প্রতিবার হুবহু একইভাবে ধরা পড়ে!

#### খ) নতুন ফন্দি সিনট্যাক্স
```fondi
lattice MaxMetric
    value: i64 = 0
    merge(a, b) = if a.value >= b.value then a else b   // কম্পাইলার অ্যালজেব্রিকভাবে প্রমাণ করবে ⊔!
end

fn parallel_scan(chunks: list<Chunk>) -> i64 uses []
    acc = MaxMetric()
    // ০ মিউটেক্স, ০ CAS লড়াই — প্রতিটি কোর প্রাইভেট কপিতে চালায়, শেষে Light-Cone Merge!
    flow for c in chunks
        acc.join(MaxMetric(value: scan_chunk(c)))
    end
    return acc.value
end
```

---

### স্তম্ভ ৭ — `কবচ-প্রমাণ` (`Kavach-Pramana`): ভৌত-বাজেট টাইপ (`budget`) + জিরো অ্যাম্বিয়েন্ট অথরিটি + Proof-Carrying Binary

*(একীভূত: CMC স্তম্ভ ৬ `budget [...]` + Rev 5 Zero-Ambient-Authority & PCC Binaries)*

#### ক) কম্পাইলার-প্রমাণিত ভৌত নিয়ম
1. **ভৌত-বাজেট টাইপ (`budget [...]`) ও প্রিভিলেজ-সেফ সিলিকন `timing == const`:** ফাংশন শুধু রিটার্ন টাইপ নয়, নিজের ভৌত খরচও ঘোষণা ও প্রমাণ করবে:
   * `alloc == 0` → কোনো হিপ অ্যালোকেশন নেই (রিজিয়ন-ও নয়)।
   * `uops <= K` (Ring-3 ইউজার-স্পেস স্ট্যাটিক বাউন্ড) এবং `wcet_cycles <= E` (Ring-0 `Srota-Bare` হার্ড রিয়েল-টাইম WCET বাজেট)।
   * `timing == const` → সব `Secret<T>` ইনপুট নন-ইন্টারেফারেন্স ট্র্যাক করা হবে: সিক্রেট নির্ভর `if`/`OP_BR`, সিক্রেট নির্ভর অ্যারে/টেবিল ইনডেক্সিং (`aes_sbox[secret]`!) ও ভ্যারিয়েবল-টাইম `div`/`mod` মেশিন কোডেই **Compile Error**! সাথে সিলিকন-নিরাপদ হার্ডওয়্যার প্রোটেকশন: Ring-3 প্রোলগে কখনোই `WRMSR` (যা `#GP(0)`/`SIGSEGV` ক্র্যাশ করে) বা চেক ছাড়া `msr DIT, #1` (`SIGILL`) এমিট না করে — **Ring-3 স্টার্টআপে `HWCAP_DIT`-গেটেড init + GF($2^8$) অ্যালজেব্রিক S-box + DMP পয়েন্টার-ব্লাইন্ডিং**, এবং **Ring-0 `Srota-Bare` ইউনিকারনেলে আসল `WRMSR DOITM`/`DIT`**!
2. **জিরো অ্যাম্বিয়েন্ট অথরিটি + Evidence-Passing Effects + `--allow-ambient-bridge`:** মূল এন্ট্রি `main(root: RootCap)` থেকে ক্যাপাবিলিটি টোকেন (`FsCap<"/data/*">`, `NetCap<"api.fondi.dev:443">`) পাস করা হবে (অভিযোজন পর্বে অস্থায়ী `--allow-ambient-bridge` ফ্ল্যাগে পুরোনো ২২৮+ টেস্ট নিরাপদ রাখা হবে)। ক্যাপাবিলিটি, `try/catch`, ও `--sim-seed` `Kala` ক্লক সব RVSDG স্টেট-এজে **Evidence-Passing** হিসেবে নেমে শূন্য-ওভারহেডে চলবে।
3. **Proof-Carrying Binary (`.fondi.proof`):** প্রতিটি কম্পাইলড বাইনারির ELF/PE/Mach-O-তে একটি **Ed25519-সাইনড প্রুফ সেকশন** থাকবে — যেখানে W^X, ক্যাপাবিলিটি সীমানা, `budget` ও মেমরি সেফটি প্রমাণ সংযুক্ত থাকবে।
4. **জিরো-কপি `Srota-Channel` IPC:** পয়েন্টার-মুক্ত `Handle<T>` ও প্যাকড `table`/`manifold` সরাসরি শেয়ার্ড-মেমরি (`MAP_SHARED`) রিংয়ে `0% JSON/Protobuf` পার্সিং ছাড়াই প্রসেস ও ইউনিকারনেলের মধ্যে হস্তান্তরিত হবে।

```fondi
fn chacha_poly_seal(key: Secret<u8[32]>, nonce: u8[12], msg: Slice<u8>) -> Tag
    budget [alloc == 0, timing == const, uops <= 18 * msg.len + 400]
    uses []
    // সিক্রেট বিটে ব্রাঞ্চ বা S-box টেবিল লুকআপ লিখলে কম্পাইলার সাথে সাথে রিজেক্ট করবে!
end
```

---

### স্তম্ভ ৮ — `এক-স্রোত` (`Eka-Srota`): ৩২-অপারেশন সার্বভৌম রিং HAL + উত্তর-SemVer ও জীবন্ত ইকোসিস্টেম

*(একীভূত: Rev 7 `Srota` ৩২-অপারেশন HAL + Semantic-Hash প্যাকেজ স্টোর + `@delta` IDE/ডিবাগার)*

* **POSIX-মুক্তি (`Srota` ৩২-অপারেশন ক্যাপাবিলিটি রিং):** কম্পাইলার, `utso/`, `fondi-pkg`, `fondi-lsp`, `fondi-dbg` — কোনো কিছুই আর সরাসরি ৯০+ হার্ডকোডেড Linux `x86_64` `syscall(nr)` ডাকবে না! সবাই কথা বলবে **একটিমাত্র ৩২-অপারেশনের ক্যাপাবিলিটি রিং ইন্টারফেস `Srota`-র সাথে**:
  * মেমরি (`vmem_reserve`, `vmem_protect`, `vmem_release`)
  * এসিঙ্ক I/O রিং (`ring_submit`, `ring_reap` — open/read/write/stat/net/timer সবই রিং SQE)
  * কনকারেন্সি (`worker_spawn`, `futex_park`, `futex_wake`, `thread_id`)
  * এনট্রপি ও ঘড়ি (`entropy_fill`, `mono_ns`, `wall_ns`)
  * প্রক্রিয়া ও ক্যাপাবিলিটি (`proc_spawn`, `proc_wait`, `cap_attenuate`)
* **মাত্র ৫টি ছোট নেটিভ অ্যাডাপ্টার (~৫০০–১,০০০ লাইন করে):**
  1. Linux (`x86_64` / `AArch64` / `RV64` `asm-generic` + আসল `io_uring`)
  2. Windows (`ntdll` / `KERNEL32` + `WS2_32` + `IOCP` + `.pdata` SEH + `>4KB` গ্লোবাল রিলোকেশন)
  3. macOS (`LC_DYLD_CHAINED_FIXUPS` দিয়ে আসল `libSystem.B.dylib` + `kqueue` — ০ raw `SVC #0x80`!)
  4. WebAssembly (`wasi_preview2`/host ring)
  5. Bare-Metal / Unikernel (`Multiboot2` + `utso/silicon/*`)
* **ফলাফল:** **সব ৫টি প্ল্যাটফর্মে নেটিভ `fondic` সেলফ-হোস্টিং এবং `fondi-pkg`/`fondi-lsp`/`fondi-dbg` সমানভাবে কাজ করবে!**

---

## ৩. পুরোনো কী কী নিয়ম, অসঙ্গতি ও ফাইল পুরোপুরি বাদ পড়বে (Complete Deprecation & Purge Ledger)

নতুন স্থাপত্য গড়তে গিয়ে ১৯৭০-এর কোনো জঞ্জাল বা নকল কোড রাখা হবে না। তবে **সেলফ-হোস্টিং বুটস্ট্র্যাপ চেইন (`fondi-seed` → `Stage-1` → `Stage-2 == Stage-3`) যাতে এক মুহূর্তের জন্যও না ভাঙে**, তাই প্রতি ধাপের নির্দিষ্ট কাটওভারে নিচের পুরোনো অংশগুলো একে একে **পুরোপুরি ডিলিট** করা হবে:

| বাদ পড়ার ক্যাটাগরি | বর্তমান প্রজেক্টে ঠিক কোন ফাইল / কোড | কেন পুরোনো বা দর্শনবিরোধী | নতুন কী বসবে এবং কখন ডিলিট হবে |
|---|---|---|---|
| **১. পুরো-প্রজেক্ট টেক্সট বান্ডলিং** | [driver.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/driver.fd) (`compiler_driver_bundle_source`) | প্রতিবার ৮১৮k টোকেন এক স্ট্রিংয়ে জোড়া দিয়ে ৩৫–৬০ সে. পার্স করে (১৯৭০ C `#include` মডেল) | **Phase 2:** `Sutra` (`.sutra/*.fdg` সেমান্টিক হ্যাশ গ্রাফ) — তারপর বান্ডলিং লুপ বাদ |
| **২. লিগ্যাসি ৪টি টোকেন-স্ট্রিম ব্যাকএন্ড** | `src/compiler/backend/targets/{x86_64,arm64,riscv64,wasm}/codegen_*.fd`, `prescan.fd` ও টোকেন `synthesizer.fd`; `pipeline_lower_fondi_tokens_for_codegen` | Phase 8-এ ডুপ্লিকেট টোকেন-কম্পাইলেশন চালায় + ৭২টি SSA এস্কেপ-হ্যাচ লুকায় | **Phase 1:** ১০০% Unified RVSDG/SSA লোয়ারিং সম্পন্ন করে এইসব ফাইল সম্পূর্ণ ডিলিট |
| **৩. ডেড ও ডুপ্লিকেট কম্পাইলার ফাইল** | [arm64_emitter.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/arm64_emitter.fd), [wasm_emitter.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/wasm_emitter.fd), [wasm_lowering.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/wasm_lowering.fd), [ssa_ir.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/ssa_ir.fd), [infinity_syntax.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/infinity_syntax.fd), [typecheck.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/frontend/typecheck.fd), ডুপ্লিকেট/অব্যবহৃত `middleend/{ai_opt,auto_regalloc,dominance,ir_peephole,macro,monomorphize,pattern_match,type_inference}.fd`, `semantics/{const_eval,purity_analyzer}.fd`, `backend/{gc,unum_*}.fd` | পুরোনো রিফ্যাক্টরের অবশিষ্টাংশ বা ০-কলসাইট ডেড কোড; কোডবেস ভারী করে | **Phase 1–2:** কাজের অংশ (যদি থাকে) মূল ইঞ্জিনে মার্জ করে বাকি সব ডিলিট |
| **৪. অসাউন্ড ডিনাইলিস্ট ও ভাঙা পাস** | [pipeline.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/pipeline.fd#L5552-L6674) (`pipeline_is_memory_exempt_fn` ১,১২২-লাইন ডিনাইলিস্ট), বর্তমান [pass_unroll.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/middleend/opt/passes/pass_unroll.fd), `TYPE_ID_ANY()` সাইলেন্ট ওয়াইডেনিং | প্রমাণ ছাড়াই মেথড/মডিউল ছাড় দেয়, `-O3` লুপ করাপ্ট করে, টাইপ ভুল গোপন রাখে | **Phase 1:** ডিনাইলিস্ট সম্পূর্ণ ডিলিট; RVSDG ইন-গ্রাফ রিকনস্ট্রাকশন ও কড়া টাইপ-সাউন্ডনেস |
| **৫. গ্লোবাল `zone` ও ডিফল্ট STW GC** | [runtime_arena.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/targets/x86_64/runtime_arena.fd) (গ্লোবাল `_heap_ptr` রোলব্যাক), গ্লোবাল-স্পিনলক [runtime_mt_gc.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/targets/x86_64/runtime_mt_gc.fd) (ডিফল্ট), ডেড [src/runtime/fondi_gc.fd](file:///home/shafiullah/Documents/file/work/lipi/src/runtime/fondi_gc.fd) | মাল্টিথ্রেডে `zone` ডেটা মুছে দেয়; STW GC টেল-ল্যাটেন্সি p99 নষ্ট করে | **Phase 4:** `Kshetra-Vayu` (Per-Thread Regions + FBIP + `Handle<T>`) ডিফল্ট; STW GC অপ্ট-ইন লিগ্যাসিতে সীমিত বা অপসারিত |
| **৬. নকল `io_uring` ও বিচ্ছিন্ন কনকারেন্সি দ্বীপ** | [utso/io/uring.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/io/uring.fd), [utso/io/uring_sqpoll.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/io/uring_sqpoll.fd), [utso/io/reactor.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/io/reactor.fd), [src/runtime/async/fiber_uring.fd](file:///home/shafiullah/Documents/file/work/lipi/src/runtime/async/fiber_uring.fd), [utso/core/fiber_reactor.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/core/fiber_reactor.fd) | কার্নেল CQE না পড়ে ভুয়া ফলাফল তৈরি করে; ৬টি আলাদা অসমন্বিত দ্বীপ তৈরি হয়েছে | **Phase 1 & 6:** নকলগুলো সাথে সাথে ডিলিট; একক কালারলেস `Pravaha-Alok` + `Srota` রিং |
| **৭. হার্ডকোডেড Linux `x86_64` সিসকল ও কাঁচা মেশিন-ব্লব** | `src/compiler/`-এর ~৯০টি ও `utso/`-র ৪৫টি ফাইলের র `syscall(...)`; macOS কাঁচা `SVC #0x80`; `runtime_*.fd`-এর ডেসিমাল বাইট অ্যারে | Windows/macOS/ARM64 সেলফ-হোস্টিং অসম্ভব করে এবং অডিট কঠিন করে | **Phase 3:** `Srota` ৩২-অপারেশন HAL ও স্ট্রাকচার্ড IR রানটাইম জেনারেটর দিয়ে প্রতিস্থাপন |
| **৮. ডেড SIMD / GPU স্টাব ও ভাঙা Verilog** | ডেড [arm64_simd.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/targets/arm64/arm64_simd.fd), [riscv64_vector.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/targets/riscv64/riscv64_vector.fd), [simd128_encoder.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/targets/wasm/simd128_encoder.fd); ভুয়া [gpu_spirv_runner.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/emulators/gpu_spirv_runner.fd); `--target=gpu` নীরব ৮-বাইট স্টাব; Verilog নন-ব্লকিং `<=` রেশ | মৃত এনকোডার, মিথ্যা পাস, এবং সিন্থেসিস হ্যাজার্ড | **Phase 2 & 4:** আসল NEON/RVV/SIMD128, শিডিউলড RVSDG-to-Verilog এবং আসল SPIR-V কার্নেল এমিটার |
| **৯. ডুপ্লিকেট/অনিরাপদ `utso/` ও টুল স্টাব** | ৩টি JSON, ৪টি HashMap, ৩টি WS, ৩টি gRPC, ২টি DNS, স্টোর্ড-অনলি [utso/std/deflate.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/std/deflate.fd), হার্ডকোডেড `x509_parse_certificate`, S-box [aes.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/crypto/aes.fd), ১৮২-বাইট ডেমো [fondi_os.fd](file:///home/shafiullah/Documents/file/work/lipi/src/tools/fondi_os.fd), লিগ্যাসি `@fn` [fondi_migrate.fd](file:///home/shafiullah/Documents/file/work/lipi/src/tools/fondi_migrate.fd) / [fondi_convert.fd](file:///home/shafiullah/Documents/file/work/lipi/src/tools/fondi_convert.fd), SemVer-নির্ভর [fondi_pkg.fd](file:///home/shafiullah/Documents/file/work/lipi/src/tools/fondi_pkg.fd) লজিক | ভারী ডুপ্লিকেশন, সাইড-চ্যানেল ঝুঁকি, আনস্যান্ডবক্সড `fondi-inspect`, SemVer ডিপেন্ডেন্সি হেল | **Phase 6 & 7:** একক ক্যানোনিকাল `utso/`, `timing==const` ক্রিপ্টো, সেমান্টিক-হ্যাশ প্যাকেজ স্টোর ও লাইভ কম্পাইলার টুলস |

---

## ৪. বর্তমান প্রজেক্টের ফাইল-বাই-ফাইল আপগ্রেড ম্যাপ (`Fondi 0.0.01` কাঠামো রূপান্তর)

এই রূপান্তর সম্পূর্ণ হওয়ার পর আমাদের ৪টি কোর পিলারের ফোল্ডার ও মডুলার কাঠামো নিচের মতো সুশৃঙ্খল হবে:

```text
├── src/
│   ├── boot/                         # Linux x86_64, Linux ARM64, Win64, macOS ARM64 সিড-প্যারিটি
│   ├── srota/                        # [নতুন] স্তম্ভ ৮: ৩২-অপ Universal HAL + পাতলা প্ল্যাটফর্ম অ্যাডাপ্টার
│   │   ├── srota_abi.fd              # ৩২-অপারেশন ক্যাপাবিলিটি রিং স্পেক ও টাইপ
│   │   ├── pal_linux.fd              # x86_64 + AArch64 + RV64 + আসল io_uring
│   │   ├── pal_windows.fd            # Win64 KERNEL32 + WS2_32 + IOCP + SEH (.pdata/.xdata)
│   │   ├── pal_macos.fd              # macOS ARM64/x86_64 libSystem.B.dylib + kqueue
│   │   ├── pal_wasm.fd               # WASM হোস্ট রিং অ্যাডাপ্টার
│   │   └── pal_bare.fd               # Multiboot2 / UEFI / RISC-V OpenSBI ইউনিকারনেল
│   ├── compiler/
│   │   ├── sutra/                    # [নতুন] স্তম্ভ ১: Alpha-Normalized Hash + .fdg Graph Store + @delta Engine
│   │   ├── frontend/                 # একক দ্বিভাষিক (.fd) পার্সার (RVSDG ও CMC কি-ওয়ার্ড: bij, manifold, lattice, budget)
│   │   ├── semantics/                # স্তম্ভ ৭: কড়া Type+Trait+Generic চেকার, Kshetra-Vayu ইনফারেন্স,
│   │   │                             #   Kavach-Pramana (budget[cycles, alloc, timing==const] + Zero Ambient Authority)
│   │   ├── cmc/                      # [নতুন] স্তম্ভ ৩, ৫, ৬: Bijective Inverter (<->), Entropy Bit-Packer,
│   │   │                             #   SWAR/SIMD Planner, Hilbert/vEB Layout, Lattice Proof Checker, @grad Adjoint
│   │   ├── rvsdg/                    # [নতুন] স্তম্ভ ২: ১০০% Canonical RVSDG IR (θ/γ নোড) + E-Graph + Cost Extractor
│   │   └── backend/                  # কেবল ইউনিফাইড RVSDG->Machine লোয়ারার (২-অ্যাড্রেস, CMP/BR ফিউশন, AVX2/NEON/RVV,
│   │                                 #   Scheduled Verilog, আসল SPIR-V, ELF/PE/MachO/WASM + .fondi.proof এমিটার)
│   ├── runtime/                      # Kshetra-Vayu রিজিয়ন/FBIP/Handle<T> + Pravaha-Alok N:M (--sim-seed)
│   └── tools/                        # @delta-চালিত লাইভ কম্পাইলার IDE/LSP, <-> রিভার্সিবল ডিবাগার,
│                                     #   Sutra সেমান্টিক প্যাকেজ ম্যানেজার, স্যান্ডবক্সড Inspector, আসল ইউনিকারনেল বিল্ডার
└── utso/                             # ডুপ্লিকেটমুক্ত ক্যানোনিকাল লাইব্রেরি:
    ├── core/                         # Option, Result, Handle<T>, BigInt, Unicode (UAX#29), O(1)/O(logN) Collections
    ├── manifold/                     # Shannon Entropy Tables, Hilbert/Morton Tensors, SWAR/SIMD Kernels
    ├── lattice/                      # LWW/Max/Min/Set/Counter Semilattice CRDTs (০ লক!)
    ├── std/                          # Sutra, Delta, Flow/Pravaha, RingIO, JSON, Deflate(LZ77+Zstd), DB(B+Tree+WAL)
    ├── crypto/                       # ১০০% timing==const (AES, GHASH, Ed25519, X25519, ChaCha20, BLAKE3, Argon2id, X.509)
    ├── net/                          # TLS 1.3 (EKU/OCSP), HTTP/1.1+2(HPACK)+3(QUIC UDP), DNS, WebSocket
    └── silicon/                      # Ring-0 ACPI, NVMe, PCIe, GIC, APIC, VirtIO
```

---

## ৫. নিরাপদ সেলফ-হোস্টিং বুটস্ট্র্যাপ ল্যাডার — `Phase 0` থেকে `Phase 7`-এ শূন্য-ঝুঁকি বাস্তবায়ন

**কেন `Phase 0` ও `Srota`-আগাম ক্রম?** আমাদের বর্তমান `fondic` (`0.0.01`) নিজে নিজেকে কম্পাইল করে। ৭২টি SSA ফিচার পোর্ট করার আগেই `Phase 0`-তে `fdg_cache.fd` হ্যাশ ফিক্স + `--verify-ssa-diff` শ্যাডো ভেরিফায়ার বসালে প্রতিটি নতুন স্টেপের আউটপুট পুরোনোটার সাথে বিট-সমান মিলিয়ে নেওয়া যাবে, আর `Srota` ৩২-অপ HAL `Phase 2`-তেই আনলে পরের সব মেমরি/কনকারেন্সি স্তম্ভ প্রথম দিন থেকেই ৫টি প্ল্যাটফর্মে সমানভাবে দাঁড়াবে।

```mermaid
flowchart LR
    P0["Phase 0: fdg_cache হ্যাশ ফিক্স + Shadow --verify-ssa-diff + Pure-Fondi Rule Prover"]
    P1["Phase 1: ভিত্তি সাউন্ডনেস + ১০০% SSA/RVSDG কাটওভার (লিগ্যাসি ব্যাকএন্ড বিলুপ্তি)"]
    P2["Phase 2: Srota ৩২-অপ HAL + Zero-Copy Channel + ৫-প্ল্যাটফর্ম সেলফ-হোস্টিং"]
    P3["Phase 3: Sutra (.fdg) + @delta অন্তরকলন + Aegraph + GCC-বিটিং কোডজেন"]
    P4["Phase 4: Kshetra-Vayu (Regions+FBIP+Handle) + Stambha (Strip-Mined SWAR+Dilated Morton)"]
    P5["Phase 5: ফিক্সড-পয়েন্ট Samamukhi-Kala (<-> q32.32 + @grad O(1)-Mem + --kala-rev)"]
    P6["Phase 6: Pravaha-Alok (Lattice + --sim-seed) + Kavach-Pramana (DIT/budget + PCC)"]
    P7["Phase 7: ক্যানোনিকাল utso/ + Post-SemVer প্যাকেজ + @delta LSP/IDE + চূড়ান্ত ক্লিনআপ"]

    P0 --> P1 --> P2 --> P3 --> P4 --> P5 --> P6 --> P7
```

---

### **Phase 0 — বুটস্ট্র্যাপ সুরক্ষা গেট (Shadow Differential Verifier, Fast Merkle Cache ও Rule Prover)**
1. **[fdg_cache.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/formats/lpo/fdg_cache.fd) স্টেল-ক্যাশ সাউন্ডনেস ফিক্স:** `fdg_serialize_ast` ও `fdg_fn_merkle_key`-তে `node.proof_flags`, পূর্ণ `MapLit`/`MatchStmt` সাব-ট্রি এবং `sch.sch_field_type_map`-এর ফিল্ড টাইপ হ্যাশ করা।
2. **`--verify-ssa-diff` শ্যাডো ভেরিফায়ার:** `fondi check --verify-ssa-diff <file.fd>` দিয়ে লিগ্যাসি (`--no-ssa-codegen`) ও SSA/RVSDG (`--ssa-codegen`) উভয় আউটপুটের এক্সিট-কোড ও `stdout` অটো-ভেরিফাই করা।
3. **পিওর-ফন্দি Equivalence Prover ([rule_prover.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/semantics/rule_prover.fd)):** ০% Z3/Python-এ সম্পূর্ণ ফন্দির ভেতরেই `./bin/fondi prove --rules` দিয়ে E-Graph রুল, Dilated Morton ও GF($2^8$) কন্সট্যান্ট-টাইম S-box গাণিতিকভাবে প্রমাণ করা।

---

### **Phase 1 — ভিত্তি বিশুদ্ধকরণ ও ১০০% ইউনিফাইড IR কাটওভার (লিগ্যাসি ব্যাকএন্ড বিদায়)**
*লক্ষ্য: সব নীরব সাউন্ডনেস বাগ ও ভুয়া কোড মুছে দিয়ে ১০০% ফাংশনকে একটিমাত্র ক্যানোনিকাল SSA/RVSDG পাইপলাইনে আনা।*
1. **অসাউন্ড বাগ ও মিথ্যা কোড নির্মূল:**
   * [pass_unroll.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/middleend/opt/passes/pass_unroll.fd)-এর `OP_PHI`/ব্রাঞ্চ/স্টেপ করাপশন ফিক্স করা।
   * [pipeline.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/pipeline.fd#L5552-L6674) থেকে ১,১২২-লাইনের `pipeline_is_memory_exempt_fn` ডিনাইলিস্ট সম্পূর্ণ ডিলিট ও [math_proof.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/semantics/math_proof.fd)-এ `AssignOp`/`while` রিফাইনমেন্ট ফিক্স।
   * ভুয়া `io_uring` ([utso/io/uring.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/io/uring.fd), [uring_sqpoll.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/io/uring_sqpoll.fd), [reactor.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/io/reactor.fd), [fiber_uring.fd](file:///home/shafiullah/Documents/file/work/lipi/src/runtime/async/fiber_uring.fd)) ও হার্ডকোডেড `x509_parse_certificate` ডিলিট।
   * [targets/verilog/synthesizer.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/targets/verilog/synthesizer.fd)-এ ইন্ট্রা-ব্লক `<=` হ্যাজার্ড ঠিক করা (combinational wire বা স্টেট শিডিউলিং) এবং `--target=gpu`-র নীরব ৮-বাইট ELF স্টাব বন্ধ করে আসল SPIR-V এমিটারের ভিত্তি বসানো।
2. **১০০% SSA/RVSDG কভারেজ ও লিগ্যাসি টোকেন ব্যাকএন্ড বিলুপ্তি:**
   * [ast_to_ssa.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/middleend/ast_to_ssa.fd)-এর `ssa_normalize_type`-এ `u64`, `usize`, `list<T>`, `dict<K,V>`, `*T`, `enum`, `where` যোগ এবং সব ৭২টি `ctx_has_unsupported` এক্সিট একে একে বন্ধ করা (`main`, `--freestanding`, closures, ADT `match`, `try/catch`, `global`, `@asm`)।
   * x86_64, ARM64, RISC-V 64, ও WASM SSA হুইটলিস্টে `OP_STR_LIT`, `OP_STRUCT_NEW`, `OP_ADD_DYN`, `OP_CMP_DYN`, RV64 `f64`, WASM `f64`/str সম্পূর্ণ করা।
   * ১০০% কভারেজ পাস হলে ৪টি লিগ্যাসি `codegen_*.fd` টোকেন ব্যাকএন্ড, `prescan.fd`, `pipeline_lower_fondi_tokens_for_codegen` এবং ডেড কম্পাইলার ফাইলগুলো **সম্পূর্ণ ডিলিট** করা।
3. **Phase 1 যাচাই গেট:** ২-স্টেজ নয়, ৩-স্টেজ `Stage-2 == Stage-3`, `0 RWE`, `--ssa-codegen` ১০০% ফাংশন রিপ্লেসমেন্ট (০ লিগ্যাসি ফাংশন), ২২৮+ সব টেস্ট পাস।

---

### **Phase 2 — `এক-স্রোত` (`Srota` ৩২-অপ HAL + জিরো-কপি `Srota-Channel`) ও ৫-প্ল্যাটফর্মে নেটিভ সেলফ-হোস্টিং**
*লক্ষ্য: নতুন রানটাইম ফিচার লেখার আগেই ৯০+ হার্ডকোডেড Linux `x86_64` সিসকল এবং রানটাইম ডেসিমাল বাইট-অ্যারে বিদায় দিয়ে Linux (x86_64/ARM64/RV64), Windows ও macOS সর্বত্র আসল সেলফ-হোস্টিং এবং `--allow-ambient-bridge` ক্যাপাবিলিটি পথ স্থাপন করা।*
1. `src/srota/` তৈরি করে পুরো `src/compiler/`, `src/tools/`, ও `utso/` থেকে র `syscall(0/1/2/9/57/...)` মুছে ৩২-অপারেশন `Srota` রিংয়ে আনা ও জিরো-কপি `MAP_SHARED` `Srota-Channel` IPC যুক্ত করা।
2. **প্ল্যাটফর্ম প্যারিটি:**
   * **Windows PE32+ ([pe_writer.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/formats/pe/pe_writer.fd)):** 4KB RW রিলোকেশন সীমা অপসারণ, আসল `CreateThread` (Win64 ABI thunk) + `WS2_32` + `IOCP` + `.pdata`/`.xdata` SEH আনওয়াইন্ড টেবিল।
   * **macOS ARM64 ([macho_writer.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/formats/macho/macho_writer.fd)):** Raw `SVC #0x80` সম্পূর্ণ বাদ দিয়ে `LC_DYLD_CHAINED_FIXUPS` দিয়ে আসল `libSystem.B.dylib` (`_write`, `_mmap`, `_pthread_create`, `_kqueue`) ও `LC_MAIN` `argc`/`argv` সংযোগ।
   * **ARM64 / RV64 / WASM:** ৬৪/১৬ MiB বাম্প-ওভারফ্লো বিদায় করে পূর্ণ মেমরি/থ্রেড/রিং-I/O সমর্থন।
3. **Phase 2 যাচাই গেট:** Windows (`windows-latest`), macOS Apple Silicon (`macos-latest`), ও ARM64 (`ubuntu-24.04-arm`)-এ `fondic` দিয়ে বাস্তব মাল্টি-মডিউল `fondic` সেলফ-কম্পাইল ও পূর্ণ টেস্ট পাস; `Srota-Channel` জিরো-কপি IPC ভেরিফায়েড।

---

### **Phase 3 — `সূত্র-অন্তরজ` (Sutra + `@delta`) ও `নিয়ম ই-গ্রাফ` (`Aegraph` + GCC-বিটিং কোডজেন)**
*লক্ষ্য: ৩৫–৬০ সেকেন্ডের টেক্সট বান্ডলিং শেষ করে সাব-সেকেন্ড ইনক্রিমেন্টাল বিল্ড ও GCC `-O3`-সমকক্ষ/দ্রুত মেশিন কোড আনা।*
1. **হোল-প্রজেক্ট `#include` বান্ডলিং বাদ দিয়ে `Sutra` সেমান্টিক গ্রাফ (`src/compiler/sutra/`):**
   * ডিফল্ট পার্সিস্টেন্ট `.sutra/` গ্রাফ ও ডিরেক্ট মেশিন-কোড পেচার (কোনো `.o` বা বাইরের লিঙ্কার ছাড়াই শুধুমাত্র হ্যাশ-বদলানো নোড রিলিংক)।
2. **`@delta` ডিসক্রিট প্রোগ্রাম ডেরিভেটিভ ইঞ্জিন (`src/compiler/cmc/`):**
   * AST/RVSDG নোডের ওপর `Δmap`, `Δfilter`, `Δjoin` (লাইবনিজ রুল), ও `Δsum/min/max` অন্তরকলন জেনারেটর।
3. **`Aegraph` + সিলিকন কোডজেন:**
   * [graph_color.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/regalloc/graph_color.fd)-এর `O(copies·N²)` ফ্ল্যাট বিটসেটে আনা ও [linear_scan.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/backend/regalloc/linear_scan.fd)-এর ভুয়া `spans_call` ফিক্স।
   * x86_64 ডিরেক্ট ২-অ্যাড্রেস `reg-reg`/`reg-imm`/`lea`, `OP_CMP`+`OP_BR` ফিউশন, লুপ-হোইস্টেড ম্যাজিক কনস্ট্যান্ট, ও বাউন্ডেড পার্শিয়াল লুপ আনরোলিং।
4. **Phase 3 যাচাই গেট:** `./bin/fondi bench --compare` লাইভ Suite 1 (`10M i % 7`) **$\le 7.9\text{ ms}$** (GCC `-O3`-এর সমান/দ্রুত); ১-লাইন পরিবর্তনে ইনক্রিমেন্টাল রিবিল্ড **$< 1\text{ s}$**; `@delta` বনাম পূর্ণ $O(N)$ রিকম্পিউটেশনের ১০০% গণিত-অভিন্নতা প্রপার্টি টেস্ট।

---

### **Phase 4 — `ক্ষেত্র-বায়ু` (Zero-STW-GC Memory) ও `স্তম্ভ-ম্যানিফোল্ড` (Shannon SWAR + Hilbert/vEB Auto-SIMD)**
*লক্ষ্য: Stop-the-World GC ও পয়েন্টার-চেজিং AoS নির্মূল করে শ্যানন এন্ট্রপি ও টপোলজিক্যাল ক্যাশ অপ্টিমালিটি আনা।*
1. **Per-Thread Region + Escape Inference + Perceus FBIP + `Handle<T>`:**
   * [ownership_check.fd](file:///home/shafiullah/Documents/file/work/lipi/src/compiler/semantics/ownership_check.fd)-এর `r = &p` ও ১-আর্ম `if` এস্কেপ বাইপাস ফিক্স।
   * প্রতিটি থ্রেড/ফাইবারের আলাদা রিজিয়ন পেজ (`zone` এখন ১০০% থ্রেড-সেফ ও `throw`-সেফ!), লাস্ট-ইউজ FBIP ইন-প্লেস রিউইজ, এবং নেটিভ `Handle<T>`।
2. **শ্যানন এন্ট্রপি প্যাকিং + হোমোমরফিক SWAR/SIMD + `manifold<T>`:**
   * কম্পাইলার `where a <= self <= b` রেঞ্জ থেকে $H_0 = \lceil \log_2(b - a + 1) \rceil$ বিট-উইডথ হিসাব করে `table` কলামকে প্যাক করবে ও আনপ্যাক ছাড়াই AVX2/NEON/RVV-তে ফিল্টার/সাম চালাবে।
   * `ssa_lowerer` v2-তে `YMM`/NEON/RVV রেজিস্টার অ্যালোকেশন (`vzeroupper` লুপের বাইরে!), ডেড SIMD এনকোডারগুলোকে সক্রিয় করা, এবং ২ডি/৩ডি `manifold<T>`-এ Morton/Hilbert ও van Emde Boas লেআউট যোগ করা।
3. **Phase 4 যাচাই গেট:** স্ট্রেস টেস্টে `0` GC পজ ল্যাটেন্সি স্পাইক, `Kshetra` বনাম `malloc` $\ge 5\times$, এবং প্যাকড কলামার স্ক্যান ও ২ডি ম্যানিফোল্ড ট্র্যাভার্সালে প্রচলিত C AoS-এর তুলনায় মাপা ক্যাশ-মিস ও সময় সাশ্রয় ($4\times$–$32\times$) `CLOCK_MONOTONIC`-এ প্রমাণিত।

---

### **Phase 5 — ফিক্সড-পয়েন্ট `সমমুখী-কাল` (`<->` `q32_32` Reversible Computing) ও নেটিভ `@grad`**
*লক্ষ্য: ল্যান্ডাওয়ারের নীতি অনুযায়ী IEEE-754 রাউন্ডিং-ক্ষয়মুক্ত ফিক্সড-পয়েন্ট রিং ($\mathbb{Z}/2^{64}\mathbb{Z}$)-এ $f^{-1}$ সংশ্লেষ এবং $O(1)$-মেমরি অটোডিফ।*
1. ফ্রন্টএন্ডে `bij fn` / `<->` রিভার্সিবিলিটি চেকার ও ইনভার্টার পাসের নির্মাণ ($y \oplus= g(x)$, $y += g(x) \pmod{2^{64}}$ `q32_32`/`q16_48` লিফটিং)।
2. `@grad` অ্যাডজয়েন্ট RVSDG পাস: রিভার্সিবল ব্লকের সাথে মিলিয়ে $O(1)$ অ্যাক্টিভেশন মেমরিতে হাজার লেয়ারের ডিফারেনশিয়েশন চালানো।
3. নেটিভ ওয়্যার ফরম্যাট/পার্সার কোডেকে `<->` ব্যবহার করে Single-Source Encoder+Decoder এবং `--kala-rev` জিরো-লগ টাইম-ট্র্যাভেল ডিবাগিং যুক্ত করা।
4. **Phase 5 যাচাই গেট:** র‍্যান্ডমাইজড ফাজ প্রুফ $f^{-1}(f(x)) \equiv x$ সব ইনপুটে `0` ত্রুটি; রিভার্সিবল নিউরাল কার্নেলের মেমরি স্কেলিং $O(1)$ বনাম $O(T)$ মাপা; Finite-Difference গ্র্যাডিয়েন্টের সাথে `@grad`-এর $\le 10^{-8}$ নির্ভুলতা।

---

### **Phase 6 — `প্রবাহ-আলোক` (`lattice` + `--sim-seed`) ও `কবচ-প্রমাণ` (DIT-Safe `timing == const` + PCC)**
*লক্ষ্য: লক-মুক্ত মাল্টি-কোর কনকারেন্সি, ডিটারমিনিস্টিক সিমুলেশন, এবং সাইড-চ্যানেল ও সাপ্লাই-চেইন অভেদ্য নিরাপত্তা।*
1. **`lattice` টাইপ ও অ্যালজেব্রিক প্রুভার (`src/compiler/cmc/`):** `merge` অপারেটরের কমিউটেটিভ, অ্যাসোসিয়েটিভ ও আইডেমপটেন্ট ধর্ম যাচাই করে থ্রেড-লোকাল প্রাইভেট কপি + লাইট-কোন মার্জ কোডজেন।
2. **Colorless N:M Pravaha + Evidence-Passing `--sim-seed` `Kala` সিমুলেটর:** `async`/`sync` বিভেদ দূর করে Chase-Lev ও `Srota` রিং-I/O একীভূত করা; ভার্চুয়াল ক্লক ও ডিটারমিনিস্টিক টাস্ক-ইন্টারলিভিং দিয়ে যেকোনো কনকারেন্সি ক্র্যাশ হুবহু রিপ্রোডিউস করা।
3. **ভৌত-বাজেট `budget [...]` + জিরো অ্যাম্বিয়েন্ট অথরিটি + `.fondi.proof`:**
   * কড়া `type_checker.fd` (`trait` ইমপ্লিমেন্টেশন চেক, জেনেরিক্স মনোমরফাইজেশন, `ANY` ছিদ্র বন্ধ)।
   * `Secret<T>` + `timing == const` মেশিন-কোড ভেরিফায়ার (গোপন ডেটায় ব্রাঞ্চ/মেমরি-লুকআপ/ডিভিশন ব্লক; Ring-3 `HWCAP_DIT`-গেটেড init ও Ring-0 `Srota-Bare` `WRMSR DOITM`; `uops <= K` বনাম `wcet_cycles <= E`)।
   * [aes.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/crypto/aes.fd) (GF($2^8$) অ্যালজেব্রিক S-box), [tls13.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/net/tls/tls13.fd) GHASH, এবং [ed25519.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/crypto/ed25519.fd)-কে ১০০% ব্রাঞ্চলেস/টেবিল-মুক্ত `timing == const`-এ রূপান্তর।
   * `--allow-ambient-bridge` সরিয়ে `main(root: RootCap)` থেকে ক্যাপাবিলিটি টোকেন পাসিং বাধ্যতামূলক করা ও বাইনারিতে Ed25519-সাইনড `.fondi.proof` এমবেড করা।
4. **Phase 6 যাচাই গেট:** ৮–১৬ কোরে লক-ফ্রি `lattice` লিনিয়ার থ্রুপুট স্কেলিং; Dudect-স্টাইল টাইমিং লিক টেস্টে `|t| < 2.0` (`timing == const` প্রমাণিত); `--sim-seed` দিয়ে ইনজেক্টেড কনকারেন্সি বাগ ১০০/১০০ বার অভিন্ন রিপ্রোডাকশন।

---

### **Phase 7 — নতুন প্রজন্মের `utso/` ও জীবন্ত ডেভেলপার ইকোসিস্টেম (চূড়ান্ত রূপান্তর)**
*লক্ষ্য: পুরোনো ডুপ্লিকেশন ও ১৯৮০-ধাঁচের টুলস ফেলে দিয়ে ফন্দির আধুনিক ইকোসিস্টেম পূর্ণ করা।*
1. **`utso/` কনসলিডেশন:** ডুপ্লিকেট JSON/Deflate/HashMap/DNS/WebSocket/gRPC এক করে একটি ক্যানোনিকাল API; [collections.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/core/collections.fd)-এর `Queue`/`FondiSet`/`PriorityQueue` ঠিক করে $O(1)/O(\log N)$; বাংলা UAX #29 Grapheme Cluster + NFC; অন-ডিস্ক B+Tree পেজিং ([db.fd](file:///home/shafiullah/Documents/file/work/lipi/utso/core/db.fd)); আসল UDP QUIC/HTTP3 ও X.509 OCSP/EKU।
2. **Post-SemVer সেমান্টিক প্যাকেজ ওয়েভ ([fondi_pkg.fd](file:///home/shafiullah/Documents/file/work/lipi/src/tools/fondi_pkg.fd)):**
   * ক্রিপ্টোগ্রাফিক সেমান্টিক-হ্যাশ দিয়ে ডিপেন্ডেন্সি রেজোলিউশন (০ ভার্সন কনফ্লিক্ট), `timing == const` TLS-এর ওপর আসল HTTPS ক্লায়েন্ট/রেজিস্ট্রি, গ্লোবাল ক্যাশ ও `.fondi.proof` ভেরিফিকেশন।
3. **লাইভ `@delta` Sutra-IDE, `<->` ডিবাগার ও আসল স্যান্ডবক্স (`src/tools/`, `editors/vscode/`):**
   * [editors/vscode/extension.js](file:///home/shafiullah/Documents/file/work/lipi/editors/vscode/extension.js)-এ `didOpen`/`didChange`/`publishDiagnostics` + [fondi_fmt.fd](file:///home/shafiullah/Documents/file/work/lipi/src/tools/fondi_fmt.fd) `--stdout` সাপোর্ট, এবং `fondi-lsp`-কে সরাসরি `Sutra + @delta` কম্পাইলার ফ্রন্টএন্ডের সাথে যুক্ত করা (আসল টাইপ, এরর, প্রুফ ও বাজেট-হিন্ট সহ)।
   * [fondi_dbg.fd](file:///home/shafiullah/Documents/file/work/lipi/src/tools/fondi_dbg.fd)-এ আসল ট্রেসি ব্যাকট্রেস (`bt`), `.debug_abbrev`/লোকাল ভ্যারিয়েবল ও `--kala-rev` রিভার্স স্টেপিং।
   * [fondi_inspect.fd](file:///home/shafiullah/Documents/file/work/lipi/src/tools/fondi_inspect.fd)-এ প্রকৃত `seccomp`/ক্যাপাবিলিটি রিসোর্স লিমিট এবং [fondi_os.fd](file:///home/shafiullah/Documents/file/work/lipi/src/tools/fondi_os.fd)-এর ১৮২-বাইট ডেমো স্টাব বাদ দিয়ে আসল `Srota-bare` ইউনিকারনেল পাইপলাইন যুক্ত করা।
   * লিগ্যাসি `@fn` টুল (`fondi_migrate.fd` / `fondi_convert.fd`) ও অবশিষ্ট সব পুরোনো শিফট-স্ক্যাফোল্ডিংয়ের চূড়ান্ত ক্লিনআপ।

---

## ৬. গাণিতিক ও হার্ডওয়্যার ভেরিফিকেশন ম্যাট্রিক্স (প্রতিটি ধাপে বাধ্যতামূলক প্রমাণ)

কোনো ধাপকেই কথার ওপর বিশ্বাস করা হবে না — প্রতিটি ফেজের শেষে এই **৭টি পরিমাপযোগ্য গেট** পাস করতে হবে:

| গেট | কী পরীক্ষা হবে | পাস করার গাণিতিক / ভৌত শর্ত |
|---|---|---|
| **G1. সার্বভৌমত্ব ও W^X** | সম্পূর্ণ রেপো + `bin/*` | `০` Python/C/LLVM কল; `Stage-2 == Stage-3` (`cmp` exit 0); সব বাইনারিতে `ET_DYN` ও `RWE = 0`; ভার্সন অপরিবর্তিত `0.0.01` |
| **G2. সিলিকন ও রিসোর্স প্যারিটি** | `./bin/fondi bench --compare` | স্কেলার লুপ GCC `-O3`-এর **৯৫%–১১০%**; Shannon+SWAR কলামারে **৪×–৩২×** থ্রুপুট; `Kshetra` মেমরি `used_after = 0` |
| **G3. বিচ্ছিন্ন অন্তরকলন (`@delta`)** | প্রপার্টি ফাজিং | $\forall X, \Delta X:\; Q_{\text{delta}}(Q(X), \Delta X) \equiv Q(X \oplus \Delta X)$ (১০০% বিট-সমান) |
| **G4. দ্বিমুখিতা (`<->`) ও `@grad`** | প্রপার্টি ফাজিং + নিউমেরিকাল চেক | $\forall x:\; f^{-1}(f(x)) \equiv x$; `@grad` বনাম $(L(\theta+\epsilon)-L(\theta-\epsilon))/2\epsilon$ ত্রুটি $< 10^{-8}$ |
| **G5. ল্যাটিস কনকারেন্সি ও টাইম-ট্র্যাভেল** | ১৬-থ্রেড কনকারেন্ট স্ট্রেস + `--sim-seed` | ৮+ থ্রেডে ১০০,০০০+ অপারেশনে ০ রেস/ডেডলক; একই `--sim-seed`-এ ১,০০০ বার রান করলে বিট-অভিন্ন ট্রেস |
| **G6. `timing == const` ও `.fondi.proof`** | স্ট্যাটিক IR চেক + Dudect টাইমিং টেস্ট | সিক্রেট কী বনাম র‍্যান্ডম কী Welch's $t$-স্ট্যাটিস্টিক $|t| < 2.0$; জিরো অ্যাম্বিয়েন্ট অথরিটি ভঙ্গ করলে কম্পাইল ফেইল |
| **G7. ক্রস-প্ল্যাটফর্ম লাইভ CI** | GitHub Actions ৬/৬ জব | `Zero-Dependency Audit`, `Installer Test`, `Ubuntu`, `windows-latest`, `macos-latest`, `ubuntu-24.04-arm` সবগুলো `GREEN` |
