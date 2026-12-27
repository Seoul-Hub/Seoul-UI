
# Paragraph

Boxed information block with its own rounded panel: optional large
`Thumbnail`, a small `Image`/`Icon` beside the Title, wrapped Desc, and
up to 3 Buttons. Height auto-fits and reflows its container.
Display/action only: no Flag; passing one warns and is ignored.

```lua
local Paragraph = Group:Paragraph({
    Title = "Auto Farm Information",
    Desc = "Choose a map and grass first.",
    Icon = "info",
    Image = "rbxassetid://123456789",
    ImageSize = 30,
    Thumbnail = "rbxassetid://123456789",
    ThumbnailSize = 80,
    Locked = false,
    Buttons = {
        {
            Title = "Open Guide",
            Icon = "book-open",
            Variant = "Secondary",
            Callback = function()
                print("Open Guide")
            end,
        },
    },
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Bold title (wraps) |
| `Desc` | string | `nil` | Wrapped muted text under the title |
| `Icon` | string/number | `nil` | Small icon beside the title when no `Image` |
| `Image` | string/number | `nil` | Small image beside the title; wins over `Icon` |
| `ImageSize` | number | `30` | Clamped to 18–48 |
| `Thumbnail` | string/number | `nil` | Large image above the title |
| `ThumbnailSize` | number | `80` | Height, clamped to 40–160 |
| `Buttons` | table | `{}` | Up to 3 buttons; extras warn and are ignored |
| `Locked` | boolean | `false` | Blocks its Buttons (locked toast); display stays |

Button fields: `Title` (default `"Button"`), `Icon`, `Variant`
(`Primary`, `Secondary` default, `Tertiary`, `Destructive`), and
`Callback()`.

Paragraph has no `Style` option. For a plain information block without
a box, use the separate [Information](information.md) Element.

## Methods

| Method | Description |
| --- | --- |
| `SetTitle(text)` / `SetDesc(text)` | Update the text (height re-fits) |
| `SetImage(value, size)` / `SetThumbnail(value, size)` | Replace image/thumbnail; `nil` removes |
| `SetButtons(buttons)` | Replace the buttons (max 3) |
| `Lock()` / `Unlock()` | Block/allow its Buttons |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
