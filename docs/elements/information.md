
# Information

Plain information block: a bold `Title` line and a wrapped muted `Desc`
under it, with no box of its own (unlike [Paragraph](paragraph.md)).
Display only: no Callback, and Flag warns and is ignored.

```lua
local Info = Group:Information({
    Title = "Farm Information",
    Desc = "Pick a map and grass first.",
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `nil` | Bold title line; empty/nil hides it |
| `Desc` | string | `nil` | Wrapped muted text; empty/nil hides it |
| `TitleTextSize` | number | `14` | Title text size |
| `DescTextSize` | number | `13` | Desc text size |
| `TitleHeight` | number | `20` | Title line height |
| `DescLineHeight` | number | `18` | Desc line height |
| `Locked` | boolean | `false` | Accepted for uniformity; display-only, so nothing to block |

Pass exact metrics to match a reference layout, for example
`TitleTextSize = 12, DescTextSize = 11, TitleHeight = 18,
DescLineHeight = 15`. Height auto-fits the wrapped Desc and reflows its
container. There is no rendered `Icon` on Information.

## Methods

| Method | Description |
| --- | --- |
| `SetTitle(text)` / `SetDesc(text)` | Update the text (height re-fits) |
| `Lock()` / `Unlock()` | No-op visually (display-only) |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
