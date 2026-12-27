# Configs

Give a value element a unique `Flag` to include it in Config:

```lua
Group:Toggle({
    Title = "Auto Farm",
    Value = false,
    Flag = "AutoFarm",
    Callback = function(value)
        print("Auto Farm:", value)
    end,
})
```

## Behavior

- Named configs are manual snapshots. Save creates or overwrites, Copy
  duplicates, Load applies, and Delete asks for confirmation.
- Auto Save writes a hidden `session.json` after flagged changes.
- Auto Load restores the last session when the script executes again.
- Loading fires each element Callback so features start immediately.
- Elements without a Flag are never saved. Display Elements (Tracker, Code,
  Paragraph, Divider, CardGrid) and Button have no Flag and are never saved;
  Segmented and Pager are value Elements and save through their Flag.
- Duplicate Flags warn and are not registered.

Files live in the executor workspace:

```text
SeoulUI/<Folder>/config/<name>.json
SeoulUI/<Folder>/session.json
SeoulUI/<Folder>/settings.json
```

## ConfigManager

Most users should use the built-in Settings UI. Script makers can access
`Window.ConfigManager` for `CreateConfig`, `ConfigExists`, `ListConfigs`,
`CopyConfig`, `DeleteConfig`, `SaveSession`, `LoadSession`, and
`SessionExists`. A created config object provides `Save`, `Load`, `Delete`,
`Exists`, and `CopyTo`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
