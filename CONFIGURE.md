# Catalog Configuration and Maintenance

## Source of truth

This repository is the source of truth for its canonical skills: direct child directories containing `SKILL.md`. The installed
global Codex catalog and repository-local copies are deployment targets, not independent sources.

When a canonical skill changes, synchronize it to the global Codex skills directory. Then choose whether to synchronize matching
local copies beneath one or more repository roots. The synchronizer detects only existing local canonical skill folders; it never
guesses which skills a new repository should receive.

## Mandatory confirmation for skill changes

Before changing the instructions or other files of a canonical skill, Codex must stop and ask for propagation scope. This applies
when the request names the catalog source, a global Codex skill, or a local repository copy. The confirmation must distinguish
editing a skill from changing ordinary code while following that skill.

Codex must ask whether to:

1. update the canonical source here and synchronize global and selected local copies; or
2. keep the requirement repository-specific by creating or changing a local-only skill instead.

Do not edit a local copy of a canonical skill as a one-off fix. A useful prompt is: “This changes the canonical skill
`<skill-name>`. Should I update the catalog source, synchronize global skills, and update local copies under which roots?”

Repository-local `AGENTS.md`, formatter settings, encodings, public APIs, architecture, and product-specific behavior may refine
how a canonical skill applies. They do not require changing the catalog unless the rule is broadly reusable.

## Local-only skills

Keep a skill local when it depends on a product protocol, application structure, hardware behavior, repository ownership boundary,
release process, or unusual build command. A local-only skill must not be overwritten by the synchronizer merely because it sits
beside canonical skills.

## Global installation

The default global destination is `$env:CODEX_HOME\skills` when `CODEX_HOME` is set; otherwise it is
`$env:USERPROFILE\.codex\skills`. Codex-owned `.system` skills are not catalog skills and are left untouched.

See [INSTALL.md](INSTALL.md) for commands and safety behavior.
