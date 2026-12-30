# AGENTS.md

## Repository workflow

- Make implementation and documentation changes together.
- Add or update Pester tests for behavior changes.
- Run the smallest relevant Pester test suite, then the full suite when practical.
- Use `git diff --check` before finishing.

## Changelog requirement

- Update `CHANGELOG.md` for every user-visible code or documentation change.
- Add the change under the current semantic version section.
- For a new released version, add a new version heading before the existing entries.
- Group entries under `Added`, `Changed`, `Fixed`, or `Removed` as applicable.
- Do not leave the changelog unchanged after adding or changing module functionality.

## Version numbers

- The module's lowest version component is the GitHub build number.
- When changing the module version, update both the build number in `appveyor.yml`
  and the module version in `WilmaPSWorker/WilmaPSWorker.psd1`.
- Keep `CHANGELOG.md`, `appveyor.yml`, and `WilmaPSWorker/WilmaPSWorker.psd1`
  aligned on the version recorded for the release or build.
