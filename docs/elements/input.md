
# Input

Text field, single-line (`Type = "Input"`) or multi-line
(`Type = "Textarea"`, grows with its text up to a cap, then scrolls
inside). Callback fires once when editing finishes and the value really
changed — never per keystroke.

```lua
local Input = Group:Input({
    Title = "Config Name",
    Desc = "Name for the next snapshot",
    Icon = "pencil",
    Value = "",
    Placeholder = "Type here",
    Type = "Input",
    MaxLength = 32,
    Flag = "ConfigName",
    Locked = false,
    Callback = function(value)
        print("Config Name:", value)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Label |
| `Desc` | string | `nil` | Line under the label |
| `Icon` | string/number | `nil` | Icon inside the field |
| `Value` | string | `""` | Initial text |
| `Placeholder` | string | `""` | Placeholder text |
| `Type` | string | `"Input"` | `"Input"` or `"Textarea"`; anything else warns and uses `"Input"` |
| `MaxLength` | number | `nil` | Truncate committed text to this many characters |
| `Flag` | string | `nil` | Config flag |
| `Locked` | boolean | `false` | Blocks editing and clearing; `Set` and config Load still work |
| `Callback` | function | `nil` | `Callback(value)` on finish-editing change, or `Set(value, true)` |

## Behavior

- Creating never fires Callback. Enter / focus loss commits; the clear
  (×) button empties the field and commits.
- `Set` updates the field text immediately.

## Methods

| Method | Description |
| --- | --- |
| `Set(value, fireCallback)` | Set the text; Callback only when asked |
| `SetPlaceholder(text)` | Update the placeholder |
| `SetTitle(text)` / `SetDesc(text)` / `SetIcon(icon)` | Update label, description, icon |
| `Lock()` / `Unlock()` | Block/allow editing |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
