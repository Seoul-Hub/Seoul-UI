
# Configs

Give a value element a unique `Flag` to include it in Config. Elements
without a Flag are never saved.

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

Flagged value Elements are Dropdown, Toggle, Slider, Input, Keybind,
Colorpicker, Segmented, and Pager. Display/action Elements (Tracker,
Code, Paragraph, Information, Divider, CardGrid) and Button have no
saved value; passing them a `Flag` warns and is ignored. Duplicate Flags
warn and the second element is not registered, so it can never
overwrite the first. An empty or non-string Flag is treated as no Flag.

## Built-in Settings behavior

- Named configs are manual snapshots. Save creates or overwrites, Copy
  duplicates (refusing an existing target name), Load applies, and
  Delete asks for confirmation.
- Auto Save (default on) writes a hidden `session.json`, debounced,
  after flagged changes.
- Auto Load (default on) restores the last session when the script
  executes again, after the whole Window exists.
- Loading fires each element Callback (`Set`/`Select` with
  `fireCallback = true`) so features start immediately, and works even
  on locked elements. It does not trigger Auto Save while loading.
- Config names are sanitized to letters, digits, `-`, `_`, and spaces.

Files live in the executor workspace:

```text
SeoulUI/<Folder>/config/<name>.json
SeoulUI/<Folder>/session.json
SeoulUI/<Folder>/settings.json
```

`<Folder>` is the `CreateWindow` `Folder` option (default `"SeoulHub"`).
Each config file is versioned JSON (`__version = 1`) mapping Flag →
`{ __type, value }`. Keybind stores the KeyCode name, Colorpicker stores
`{ Color = "#RRGGBB", Transparency }`, Multi Dropdown stores a table of
values; everything else stores its plain value. Flags in the file with
no matching element are skipped.

## ConfigManager

Most users should use the built-in Settings UI. Script makers can use
`Window.ConfigManager`; every file access is protected, so a missing
executor function returns `false`/`nil` instead of erroring. Saves are
verified by reading the file back.

```lua
local manager = Window.ConfigManager

local config = manager:CreateConfig("Farming")
print(config:Save())   -- true when written and verified
print(config:Exists())

-- Later, or in another session:
print(manager:CreateConfig("Farming"):Load())
print(manager:ListConfigs())
```

| Method | Returns | Description |
| --- | --- | --- |
| `manager:CreateConfig(name)` | config object | Get/create the named config handle (does not write a file) |
| `manager:ConfigExists(name)` | boolean | Whether the config file exists |
| `manager:ListConfigs()` | table | Sorted names of configs that exist as files |
| `manager:CopyConfig(source, target)` | boolean | Duplicate a config file; refuses empty or identical names |
| `manager:DeleteConfig(name)` | boolean | Delete a config file (no confirmation; the Settings UI asks first) |
| `manager:SaveSession()` / `manager:LoadSession()` | boolean | Write/read the hidden last-session snapshot |
| `manager:SessionExists()` | boolean | Whether a session snapshot exists |
| `manager:Path(name)` / `manager:SessionPath()` | string | File paths, for debugging |
| `manager:SanitizeName(name)` | string | The sanitized form of a config name |

A created config object provides `Save()`, `Load()`, `Delete()`,
`Exists()`, and `CopyTo(newName)`, each returning a boolean, plus
`Name` and `Manager` fields.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
