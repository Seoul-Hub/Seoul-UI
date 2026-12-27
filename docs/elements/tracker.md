
# Tracker

Runtime status panel: header icon + Title on the left, plain
`RightIcon` + `RightText` on the right, then up to 3 columns of
Label/Value rows. Display-only: no Callback and no Flag — passing
either warns and is ignored, because runtime data is never saved.

```lua
local state = "Idle"

local Tracker = Section:Tracker({
    Title = "Status",
    Icon = "activity",
    RightText = "Lobby",
    RightIcon = "map-pin",
    Refresh = 1,
    Data = function()
        return {
            RightText = "Lobby",
            Columns = {
                {
                    Title = "Auto Farm",
                    Rows = {
                        { Label = "State", Value = state },
                    },
                },
            },
        }
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `"Status"` | Header title |
| `Icon` | string/number | `nil` | Header icon |
| `RightText` | any | `nil` | Plain header text on the right (formatted like row values) |
| `RightIcon` | string/number | `nil` | Plain header icon beside `RightText` |
| `Columns` | table | `{}` | Static columns (shape below); at most 3, extras warn and are ignored |
| `Data` | function | `nil` | Called every `Refresh` seconds; return `{ RightText, Columns }` (either may be omitted) |
| `Refresh` | number | `1` | Seconds between `Data` calls |
| `LabelWidth` | number | 92 headed / 104 headingless | Label column width |

Column shape: `{ Title = "Auto Farm", Rows = { { Label = "State",
Value = "Idle" } } }`. Rows also accept the short `{ "State",
"Idle" }` shape, plus `TextSize` and `RichText = true` for the value.
Values format as: `nil` → `"-"`, boolean → `"On"`/`"Off"`, numbers
trimmed to at most 2 decimals, anything else `tostring`.

## Behavior

- Placement: on a Tab it renders above the Section buttons and stays
  visible across Sections; on a Section below the buttons, only on that
  page; inside a Group it is a boxed element. Home cannot host one.
- A `Data` error warns once and keeps the last shown data. The first
  `Data` call happens after one `Refresh` interval, so give static
  `Columns` too if the panel must not start empty.
- Headed metrics: 11px column headings, 12px labels, 13px values, rows
  every 20px, a 6-row panel 186px tall. Give every column an empty
  `Title` for the headingless shape: no headings, rows every 21px, a
  6-row panel 176px tall.
- Columns narrower than 190px each stack vertically instead of
  squeezing text; height follows the tallest column and the container
  reflows.

## Methods

| Method | Description |
| --- | --- |
| `Set(column, row, value)` | Set one row value; column/row may be titles or 1-based indexes. Unknown column/row warns |
| `SetColumnTitle(column, title)` | Relabel a column (indexes stay valid) |
| `SetRowLabel(column, row, label)` | Relabel a row (indexes stay valid) |
| `SetRightText(value)` / `SetRightIcon(icon)` | Update the header right side |
| `SetTitle(text)` / `SetIcon(icon)` | Update the header left side |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
