# Shared Coding Skills Catalog

This directory is the canonical source for reusable coding guidance across the workspace. It is not an installed Codex skill
location and does not replace repository-local instructions.

## Precedence and use

Read the local `AGENTS.md`, `.editorconfig`, `.gitattributes`, build configuration, and nearby first-party code before applying a
catalog skill. Those local sources are authoritative when they conflict with a catalog default. Do not use this catalog to
modernize naming, encodings, line endings, or layouts outside the requested change.

Select the narrowest applicable skill:

- Use `engineering-principles` for implementation, diagnosis, and verification.
- Also use `secure-code-changes` for authentication, authorization, cryptography, parsing, serialization, storage, filesystem,
  networking, concurrency, or secret-bearing code.
- Use `code-review` only for read-only reviews of a change.
- Use `repository-text-style` for handwritten text, configuration, and documentation.
- Use `go-file-formatting` for handwritten Go source.
- Use `windows-cpp-style` for Win32/native Windows C or C++ source and headers.
- Use `windows-msbuild-maintenance` when changing Windows project metadata, file lists, manifest dependencies, or MSBuild
  validation.
- Use `embedded-cpp-style` for ESP-IDF or comparable embedded C/C++ source and headers.
- Also use `esp-idf-guidance` for ESP-IDF and FreeRTOS component or application changes.
- Use `javascript-typescript-style` for handwritten JavaScript, TypeScript, or Svelte script code, and
  `svelte-component-style` for Svelte component/reactive-state guidance.

## Source classification

The catalog consolidates the reusable parts of the user-level engineering, Go-formatting, and review skills; repeated Go
repository instructions; the Windows native and ESP-IDF style families; and the JavaScript/TypeScript/Svelte frontend guidance.
The security skill combines common validation, secret-handling, lifecycle, and concurrency expectations without copying a product
protocol.

Repository-specific skills remain local: application architecture, component layout, protocol and cryptographic details,
OTA/provisioning flows, device behavior, build/flash wrappers, package-release rules, generated assets, and dependency ownership.
Vendored, generated, managed-component, system, and plugin-cache copies are intentionally excluded.
