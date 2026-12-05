# Codex Skills

Shared coding skills for consistent, safe work across codebases.

This repository is the source of truth for reusable guidance that Codex can carry from one project to another. It is deliberately
small: a skill belongs here only when it is useful in more than one codebase without pulling in product-specific architecture,
protocols, or build commands.

## What is here

| Skill                           | Use it for                                                             |
| ------------------------------- | ---------------------------------------------------------------------- |
| `engineering-principles`        | Focused changes, correctness, and proportionate verification.          |
| `secure-code-changes`           | Untrusted input, secrets, state, concurrency, storage, and networking. |
| `code-review`                   | Read-only, defect-first reviews of a change.                           |
| `repository-text-style`         | Handwritten documentation, scripts, and configuration.                 |
| `go-file-formatting`            | Handwritten Go source.                                                 |
| `windows-cpp-style`             | Native Windows C and C++ source.                                       |
| `windows-msbuild-maintenance`   | Visual Studio project metadata, dependencies, and build validation.    |
| `embedded-cpp-style`            | Embedded C/C++ source and headers.                                     |
| `esp-idf-guidance`              | ESP-IDF, FreeRTOS, and multi-core changes.                             |
| `javascript-typescript-style`   | JavaScript, TypeScript, and script-block conventions.                  |
| `svelte-component-style`        | Svelte components and Svelte 5 reactive state.                         |

## How to use it

Treat these skills as defaults, not a reason to overwrite a repository's personality. A repository's `AGENTS.md`, `.editorconfig`,
`.gitattributes`, formatter configuration, public API conventions, and nearby first-party code always win when they disagree with
this catalog.

The catalog is especially useful when starting a new repository or when several repositories need the same baseline. Copy only the
skills that match the project. For example, an ESP-IDF component normally needs the engineering, security, embedded C/C++, and
ESP-IDF skills; a small Go library needs the engineering, security, text, and Go skills.

Keep product-specific material close to the product. Protocol details, hardware behavior, application architecture, narrow cleanup
workflows, release procedures, and unusual build commands should stay in the relevant repository as local skills.

## Adding or changing a skill

Before adding a rule, ask whether it changes decisions in multiple repositories. If it does, keep the skill concise and make its
description specific enough that it is selected for the right work. If it only describes one product, platform integration, or
repository layout, keep it local instead.

When a shared skill changes, update the installed copies deliberately and validate the skill folder. Do not silently use the catalog
to mass-reformat code or replace intentional local conventions.

## Installation and maintenance

See [INSTALL.md](INSTALL.md) to synchronize canonical skills and [CONFIGURE.md](CONFIGURE.md) for the source-of-truth policy.

## LICENSE

See [LICENSE](LICENSE)
