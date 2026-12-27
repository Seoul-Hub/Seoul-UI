
# Button

Action row. Buttons have no value, so there is no Flag; passing one
warns and is ignored.

```lua
local Button = Group:Button({
    Title = "Server Hop",
    Desc = "Join another server",
    Icon = "server",
    Variant = "Secondary",
    Locked = false,
    Callback = function()
        print("Server Hop")
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Button title |
| `Desc` | string | `nil` | Line under the title |
| `Icon` | string/number | `nil` | Icon inside the button |
| `Variant` | string | `"Secondary"` | `Primary`, `Secondary`, `Tertiary`, or `Destructive`; unknown values use Secondary colors |
| `Locked` | boolean | `false` | Blocks the click with a locked toast; programmatic methods still work |
| `Callback` | function | `nil` | `Callback()` on click, through a protected call. Creating never fires it |

A button titled Close/Cancel/Dismiss (or with `Icon = "x"`) gets the
soft-red close hover automatically.

## Methods

| Method | Description |
| --- | --- |
| `SetTitle(text)` / `SetDesc(text)` / `SetIcon(icon)` | Update the button content |
| `SetVariant(variant)` | Change the color variant |
| `Lock()` / `Unlock()` | Block/allow clicks |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
