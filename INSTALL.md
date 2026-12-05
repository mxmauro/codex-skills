# Install and Synchronize Skills

Run the synchronizer from a PowerShell session. It locates the catalog from its own `scripts` directory, so it does not depend on
where the catalog was cloned.

```powershell
./scripts/Sync-CatalogSkills.ps1
```

The default run validates the catalog, updates changed skills in the global Codex skill directory, then asks for repository roots
whose existing canonical copies should be checked. Enter a repository root, such as `C:\Source`, to scan it and its
subdirectories; submit a blank response when finished.

The script updates only canonical skill names that already exist in a discovered `.codex\skills` directory. It never installs the
whole catalog into every repository and never changes local-only skills. When a local canonical copy differs, it shows the target
and asks before replacing that skill folder.

## Common commands

Preview all global work without writing:

```powershell
./scripts/Sync-CatalogSkills.ps1 -WhatIf
```

Synchronize global skills and existing copies below explicit repository roots:

```powershell
./scripts/Sync-CatalogSkills.ps1 -RepositoryRoot 'C:\Source', 'D:\Work'
```

Use a non-default global Codex location:

```powershell
./scripts/Sync-CatalogSkills.ps1 -GlobalSkillsPath 'D:\Codex\.codex\skills'
```

Run non-interactively. Existing local copies are replaced only with `-Force`:

```powershell
./scripts/Sync-CatalogSkills.ps1 -RepositoryRoot 'C:\Source' -NonInteractive -Force
```

Check local copies without changing global skills:

```powershell
./scripts/Sync-CatalogSkills.ps1 -SkipGlobal -RepositoryRoot 'C:\Source'
```

## Safety behavior

- The script validates every catalog skill before changing a destination.
- It preserves Codex-owned `.system` skills and ignores non-catalog global skills.
- It skips common dependency, generated, archive, and build directories during local discovery.
- A confirmed replacement removes and recreates that one local canonical skill folder. Keep uncommitted local changes out of such
  folders, or decline the prompt and resolve the divergence through the catalog or a local-only skill.
- `-WhatIf` shows planned writes without changing files.

For the policy that governs local changes, see [CONFIGURE.md](CONFIGURE.md).

The synchronizer copies an approved catalog change; it does not replace the required confirmation before editing a canonical skill.
