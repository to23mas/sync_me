# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & run commands

```sh
zig build              # compile and install to zig-out/
zig build run          # build and run the executable
zig build run -- args  # pass arguments to the executable
zig build test         # run all tests (lib + exe modules in parallel)
zig build --help       # list all available steps and options
```

To target a specific optimization level: `zig build -Doptimize=ReleaseSafe` (options: `Debug`, `ReleaseSafe`, `ReleaseFast`, `ReleaseSmall`).

## Architecture

The project uses Zig's dual-module pattern:

- `src/root.zig` — the library module, exposed as `sync_me`. Public API lives here. This is what external consumers would depend on.
- `src/main.zig` — the CLI entry point. Imports `root.zig` via `@import("sync_me")`. Keeps CLI wiring separate from business logic.

Tests live in both files. `zig build test` compiles and runs them as two separate test executables (one per module) in parallel.

## Zig version

Requires **Zig 0.15.2** (pre-release/nightly). The buffered writer API in `root.zig` (`std.fs.File.stdout().writer(&buf)` + `.interface`) is 0.15-era — do not assume 0.13/0.14 API compatibility.

## Adding dependencies

```sh
zig fetch --save <url>   # fetch a package and add it to build.zig.zon
zig build --fetch        # fetch all declared dependencies offline-first
```
