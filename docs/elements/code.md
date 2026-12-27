
# Code

Copyable code block. It only displays text and can copy it; it never
executes the code. The monospace body auto-fits up to 8 lines and
scrolls past that; long lines scroll horizontally instead of wrapping,
so what is shown (and copied) is the exact original text. No Flag:
passing one warns and is ignored.

```lua
local Code = Group:Code({
    Title = "Loadstring",
    Icon = "code",
    Code = 'loadstring(game:HttpGet("..."))()',
    Copy = true,
    Callback = function(code)
        print("Copied")
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `"Code"` | Header title |
| `Icon` | string/number | `nil` | Header icon |
| `Code` | string | `""` | Exact text shown and copied |
| `Copy` | boolean | `true` | `false` hides the copy button; programmatic `Copy()` still attempts |
| `Callback` | function | `nil` | `Callback(code)` after a successful copy only |

## Behavior

- Copy goes through the executor clipboard (`setclipboard` and
  equivalents) and reports success only when one really runs; failure
  shows a warning notification and does not fire Callback/`OnCopy`.
- `SetCode` re-fits the height and reflows the container.

## Methods

| Method | Description |
| --- | --- |
| `Copy()` | Attempt the copy; returns boolean success |
| `OnCopy(handler)` | Register `handler(code)` for successful copies; several may register; returns an unregister function |
| `SetCode(text)` | Replace the code text |
| `SetTitle(text)` / `SetIcon(icon)` | Update the header |
| `SetCopyEnabled(enabled)` | Show/hide the copy button |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
