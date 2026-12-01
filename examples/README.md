# Fondi Examples

Runnable programs written in Fondi (`.fd`). Compile and run any example using `./bin/fondi` or `./bin/fondic`:

```bash
./bin/fondi run examples/01_hello_bilingual.fd
./bin/fondi build examples/02_zones_and_tables.fd -o zones_demo && ./zones_demo
```

## Canonical Fondi 0.0.01 Examples (`.fd`)

| Example | Description |
|---|---|
| [`01_hello_bilingual.fd`](01_hello_bilingual.fd) | Bilingual English + Bengali greeting with `core/option` |
| [`02_zones_and_tables.fd`](02_zones_and_tables.fd) | Scoped LIFO `ZoneAllocator` and Structure-of-Arrays `TableI64` |
| [`03_kavach_capabilities.fd`](03_kavach_capabilities.fd) | Kavach least-privilege `uses [...]` capability verification (`fondi check`) |
| [`04_refinement_types_and_proof.fd`](04_refinement_types_and_proof.fd) | Static `where` type refinement proving (`fondi prove`) |
| [`05_flow_structured_concurrency.fd`](05_flow_structured_concurrency.fd) | Structured concurrency channels and pools (`std/flow`) |
| [`06_blake3_and_swiss_map.fd`](06_blake3_and_swiss_map.fd) | 256-bit BLAKE3 hashing (`std/blake3`) and `SwissMap` (`alloc/map_swiss`) |

## Additional `.fd` Showcases

| Example | Description |
|---|---|
| [`args_demo.fd`](args_demo.fd) | CLI argument parsing (`argv`, `argc`) |
| [`fibonacci.fd`](fibonacci.fd) | Recursive and iterative Fibonacci |
| [`data_structures.fd`](data_structures.fd) | Arrays, lists, and custom data structures |
| [`graph_algorithms.fd`](graph_algorithms.fd) | BFS, DFS, shortest-path graph traversals |
| [`matrix_math.fd`](matrix_math.fd) | 2D matrix math and linear algebra |
| [`neural_network.fd`](neural_network.fd) | Feed-forward neural network |
| [`json_parser.fd`](json_parser.fd) | RFC 8259 JSON tokenizer and parser |
| [`markdown_parser.fd`](markdown_parser.fd) | Markdown-to-HTML compiler |
| [`database_demo.fd`](database_demo.fd) | Embedded key-value store with disk WAL persistence |
| [`http_server.fd`](http_server.fd) | Static HTTP server over raw Linux syscalls |
| [`epoll_async_server.fd`](epoll_async_server.fd) | Event-driven `epoll` HTTP server |
| [`live_web_server.fd`](live_web_server.fd) | Interactive multi-route web application |
| [`benchmark.fd`](benchmark.fd) | Native compute benchmark showcase |
| [`todo_app.fd`](todo_app.fd) | File-backed CLI Todo manager |
| [`word_count.fd`](word_count.fd) | File scanner and word frequency counter |
| [`showcase.fd`](showcase.fd) | Core language and stdlib feature tour |
| [`wasm_interactive_demo.html`](wasm_interactive_demo.html) | Self-contained WebAssembly interactive HTML demo |

## Subdirectory Projects

- [`01_hello_world/`](01_hello_world/) — Bilingual English & Bengali starter files
- [`02_calculator/`](02_calculator/) — Arithmetic calculator with loops and conditionals
- [`03_sorting/`](03_sorting/) — Quicksort and insertion sort implementations
- [`04_string_tools/`](04_string_tools/) — Word count, palindrome, and text manipulation
- [`05_data_structures/`](05_data_structures/) — Linked lists, binary search trees, stacks, queues
- [`08_baremetal_os/`](08_baremetal_os/) — Standalone bare-metal Multiboot2 OS kernel
- [`flagship/`](flagship/) — Embedded database + REST JSON microservice showcase
- [`http_rest_microservice/`](http_rest_microservice/) — High-throughput HTTP REST microservice & benchmark harness
