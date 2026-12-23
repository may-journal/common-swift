### 2026.12.23.1518

> The synced git hooks can name `.fitnessrc.json` without failing the spelling check.

- Chore: `cspell.json` lists `fitnessrc`, which the synced hooks now name.
- Chore: the synced hooks run the engine version that `engineVersion` in `.fitnessrc.json` names, else the latest.
- Chore: the synced caller workflow names each action by its commit.
