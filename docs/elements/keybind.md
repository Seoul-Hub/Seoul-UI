
# Keybind

Key capture row: click the field, press a key. Escape or a click
outside cancels and keeps the old key. While capturing, the Window
show/hide key handler is suspended so the captured key cannot toggle
the Window mid-capture.

```lua
local Keybind = Group:Keybind({
    Title = "Toggle Key",
    Desc = "Show or hide the Window",
    Icon = "keyboard",
    Value = Enum.KeyCode.RightShift,
    Flag = "ToggleKey",
    Locked = false,
    Callback = function(key)
        print("Toggle Key:", key)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Row title |
| `Desc` | string | `nil` | Line under the title |
| `Icon` | string/number | `nil` | Icon chip left of the text |
| `Value` | Enum.KeyCode/string | `Enum.KeyCode.RightShift` | Initial key; a KeyCode name string (`"RightShift"`) also works |
| `Flag` | string | `nil` | Config flag; stores the KeyCode name, loads back as Enum |
| `Locked` | boolean | `false` | Blocks capture; `Set` and config Load still work |
| `Callback` | function | `nil` | `Callback(key)` when a new key is captured, or `Set(key, true)` |

## Behavior

- Creating never fires Callback; re-capturing the same key does not
  fire it either. `Set(key, true)` fires even when unchanged, so config
  Load always applies through Callback.
- Only one Keybind captures at a time; starting another cancels the
  first.

## Methods

| Method | Description |
| --- | --- |
| `Set(value, fireCallback)` | Set the key (Enum.KeyCode or name string); invalid values are ignored |
| `CancelCapture()` | Cancel an in-progress capture, keeping the old key |
| `SetTitle(text)` / `SetDesc(text)` / `SetIcon(icon)` | Update the row |
| `Lock()` / `Unlock()` | Block/allow capture |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
