
# Toggle

On/off switch row; the whole row is clickable. `Validate` can refuse a
user change (anti-turn-on checks) before anything flips.

```lua
local Toggle = Group:Toggle({
    Title = "Auto Farm",
    Desc = "Farm the selected target",
    Icon = "play",
    Value = false,
    Flag = "AutoFarm",
    Locked = false,
    Validate = function(value)
        if value then
            return false, "Select a map first"
        end
        return true
    end,
    Callback = function(value)
        print("Auto Farm:", value)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Row title |
| `Desc` | string | `nil` | Muted line under the title |
| `Icon` | string/number | `nil` | Lucide name, `rbxassetid://...`, or asset id, in a chip left of the text |
| `Value` | boolean | `false` | Initial state (only `true` counts as on) |
| `Flag` | string | `nil` | Config flag |
| `Locked` | boolean | `false` | Blocks clicks; `Set` and config Load still work |
| `Validate` | function | `nil` | `Validate(nextValue)`; return `false, "reason"` to refuse a user click (pill unchanged, reason shown as a notification) |
| `OnValidateFail` | function | `nil` | `OnValidateFail(reason)` after a refused click |
| `OffColor` | Color3 | theme `ToggleOff` | Pill color while off |
| `Callback` | function | `nil` | `Callback(value)` on user click, or `Set(value, true)` |

## Behavior

- Creating never fires Callback. `Set` is never validated, so config
  Load can always switch a toggle on; `Toggle()` flips through `Set`
  with Callback and is likewise not validated.
- A `Validate` error warns and refuses the click.
- There is no `SetIcon`; the icon is fixed at create time.

## Methods

| Method | Description |
| --- | --- |
| `Set(value, fireCallback)` | Set on/off; Callback only when asked |
| `Toggle()` | Flip the value and fire Callback |
| `SetTitle(text)` / `SetDesc(text)` | Update the row text |
| `SetFlag(flag)` | Move the config registration to a new Flag (one row representing several settings) |
| `Lock()` / `Unlock()` | Block/allow clicks |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
