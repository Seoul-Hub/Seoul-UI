
# Divider

Page section divider: a 1px line, a centered 12px muted title, then the
line again. Height 22px. An empty `Title` renders one full-width line.

```lua
Section:Divider({
    Title = "Live Session",
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Centered divider title |

Divider is display-only: no hover, no Callback, and no Flag — passing
`Callback` or `Flag` warns and is ignored. It is a page-level grouping
divider, not the row divider between consecutive Toggle rows. Placed
directly on a Tab/Section it spans the full page width.

## Methods

| Method | Description |
| --- | --- |
| `SetTitle(text)` | Update the title (`""` for a plain line) |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
