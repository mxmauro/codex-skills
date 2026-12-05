# Catalog Maintenance Notes

These instructions apply to the whole catalog repository.

## Source of truth

- Each direct child directory that contains `SKILL.md` is a canonical skill.
- Read [CONFIGURE.md](CONFIGURE.md) before changing a canonical skill or an installed local copy.
- Use [INSTALL.md](INSTALL.md) and `scripts/Sync-CatalogSkills.ps1` to synchronize catalog changes.
- Before editing the instructions or other files of a canonical skill, stop and ask how broadly the change must propagate. This
  applies whether the request targets this catalog, a global Codex installation, or a local repository copy.
- Ask whether the change belongs in this catalog, must synchronize to global Codex skills, and should update selected local
  repository roots. Do not edit an installed local copy of a canonical skill directly.
- This confirmation rule applies to changing a skill itself, not to ordinary code changes that merely follow a skill.
- Keep product-specific skills, architecture, protocols, device behavior, and repository-only build workflows outside this catalog.

## Changes

- Keep each skill concise and broadly reusable. Repository-local instructions, formatters, and API conventions remain authoritative.
- Validate changed skill folders before synchronization. Review the synchronization plan and local overwrite prompts carefully.
- Do not use the catalog or synchronizer to mass-format code or overwrite local-only skills.
