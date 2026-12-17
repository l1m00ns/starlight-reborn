# Contributing to Starlight Reborn

Thank you for helping improve Starlight Reborn. You can edit or modify the project for personal use, or contribute back to the Starlight Reborn repository.

This guide takes a new contributor from a clean checkout to a pull request that is ready for review.

## Before You Start

Use the repository's `main` branch. It contains working and release-ready code. Search the [existing issues](https://github.com/l1m00ns/starlight-reborn/issues) and pull requests before starting work. For a substantial change, create an addon in `/addons` to implement a new feature without affecting the base library.

### Prerequisites

You need:

- [Git](https://git-scm.com/).
- [Rokit](https://github.com/rojo-rbx/rokit).
- [StyLua](https://marketplace.visualstudio.com/items?itemName=JohnnyMorganz.stylua) and [Selene](https://marketplace.visualstudio.com/items?itemName=Kampfkarren.selene-vscode) VS Code extensions.
- pnpm and optionally Python.

Do not install separate versions of Lune or Darklua for this project. Compatible versions are pinned in `rokit.toml`; newer versions may break CLI commands.

On Windows, inspect `%USERPROFILE%\.rokit\tool-storage` when troubleshooting Rokit-managed CLI tools instead of relying on system-wide installs.

## Set Up a Clean Checkout

```bash
git clone https://github.com/l1m00ns/starlight-reborn.git
cd starlight-reborn
git switch main
git pull --ff-only
```

Then create a focused branch for your change:

```bash
git switch -c <issue-number>-<short-description>
```

For example: `git switch -c 42-fix-dropdown-focus`.

Install Rokit tools and pnpm modules:

```bash
rokit install
pnpm install
```

You may now begin editing the code.

## Repository Structure

| Path | Purpose |
| --- | --- |
| `src/Init.luau` | Starlight's main module. |
| `src/Components/` | Main UI components and their behavior. |
| `src/Elements/` | User element components and their behavior. |
| `src/Themes/` | Built-in theme definitions. |
| `src/Utilities/` | Shared runtime, asset, and helper modules. |
| `src/Packages/` | Third-party helper modules. |
| `src/types.luau` | Shared Luau type definitions. |
| `docs/` | User and contributor documentation. |
| `test/` | Example scripts. |
| `addons/` | Community-made addons. |
| `build/` | Compiler configuration used for release bundling. |
| `rokit.toml` | Pinned contributor and CI toolchain. |
| `selene.toml` | Linter configuration. |
| `default.project.json` | Rojo project used for Studio development. |
| `build.project.json` | Rojo project used for generating an RBXM of the UI in `dist/`. |
| `package.json` | Project definition and CLI command entry points. |
| `assets/` | Repository-managed visual assets. |
| `.github/` | GitHub configuration. |

Folders and files such as `node_modules/`, `sourcemap.json`, `pnpm-lock.yaml`, and `.vscode` are generated locally and ignored by Git. Do not commit them. `dist/Starlight.Interface.Suite.luau` is the only committed build file, because the GitHub loader downloads it. Rebuild and commit it when you change `src/`.

## Coding and Documentation Conventions

- Write Luau that follows the surrounding module's organization and naming.
- Use the default StyLua configuration.
- Keep the code compatible with the nonstrict Luau configuration in `.luaurc`. Add or preserve useful types where the surrounding API uses them.
- Do not bypass Selene warnings that are not ignored by `selene.toml` without a documented project-level reason.
- Keep components focused and place shared behavior in `src/Utilities/` instead of duplicating it.
- Document public API changes and update the files in `docs/` when behavior changes.
- Update relevant comments, types, tests, and user-facing documentation in the same pull request as the behavior change.
- Avoid unrelated formatting or refactoring in a focused fix.

## Report a Bug or Propose a Feature

Do not use a blank issue when a form applies:

- [Report a bug](https://github.com/l1m00ns/starlight-reborn/issues/new?template=bug_report.yml)
- [Propose a feature](https://github.com/l1m00ns/starlight-reborn/issues/new?template=feature_request.yml)

Include a minimal reproduction, environment details, relevant logs, and screenshots or recordings for visual bugs. Feature proposals should describe the problem, desired behavior, alternatives, and expected user impact.

Do not report security vulnerabilities in a public issue.

## Security Vulnerabilities

Report suspected vulnerabilities privately through [GitHub's private vulnerability reporting form](https://github.com/l1m00ns/starlight-reborn/security/advisories/new). Include reproduction steps, affected versions or commits, impact, and any suggested mitigation. Allow the maintainers time to investigate before public disclosure.

## Compiling Changes

Generate a compiled version of `src/` with the commands defined in `package.json`:

```bash
pnpm build
```

Your changes will be bundled into `dist/Starlight.Interface.Suite.luau` and `dist/Starlight.Interface.Suite.rbxm`.

If you require a version that updates dynamically for testing, use `dev-server` to generate a less compressed file that updates when a file in the repository changes:

```bash
pnpm dev-server
```

A local URL at `http://localhost:8642/dist/main.luau` serves the dynamic file.

## Commits and Pull Requests

1. Branch from an up-to-date `main` branch and keep the branch limited to one issue or coherent change where possible.
2. Write clear commit messages that describe the changes.
3. Rebase or merge the latest `main` branch when needed to resolve conflicts, without rewriting other contributors' work.
4. Open the pull request against `main`. Complete the pull request template with the change, user impact, validation, compatibility notes, screenshots for UI changes, and any follow-up work.
5. Link the pull request to its issue with a closing keyword, for example `Closes #42`. Use `Refs #42` when the pull request should not close the issue.
6. Respond to review feedback. Prefer follow-up commits during active review.

## Licensing and Attribution

Starlight Reborn is licensed under the CC-BY-NC 4.0 License. By contributing, you agree your contributions are licensed under the same terms.

The original Starlight Interface Suite was created by Nebula Softworks. Keep existing attribution intact.

Do not submit low-quality or AI-generated bulk changes. Your work will be credited by default. If you do not wish for attribution, say so in the pull request before it is closed or merged.
