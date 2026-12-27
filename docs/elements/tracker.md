# Tracker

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

Use static `Columns` instead of `Data` for fixed values. Maximum 3 columns.
Tracker is display-only: no Callback and no Flag.

The panel uses the SeoulHub Status metrics: plain `RightIcon` + `RightText`
in the header, 11px column headings, 12px labels, 13px values, rows every
20px, and a 6-row panel 186px tall.

## Headingless columns

Give every column an empty `Title` for the SeoulHub Home Tracker shape:
no column headings, rows every 21px, and a 6-row panel 176px tall.

```lua
Window.Home:Divider({ Title = "Live Session" })
local HomeTracker = Window.Home:Tracker({
    Title = "Tracker",
    Icon = "moon",
    RightText = "Lobby",
    RightIcon = "map-pin",
    Columns = {
        {
            Title = "",
            Rows = {
                { Label = "Level", Value = "Lv. 21", RichText = true },
                { Label = "Lead", Value = "Scovello", TextSize = 11 },
            },
        },
    },
})
```

Rows accept `TextSize` and `RichText = true` for the value. `LabelWidth`
sets the label column width (92 headed, 104 headingless by default).

## Methods

`Set(column, row, value)` where column/row may be titles or 1-based
indexes, `SetColumnTitle(column, title)`, `SetRowLabel(column, row, label)`,
`SetRightText`, `SetRightIcon`, `SetTitle`, `SetIcon`, `SetPosition`,
`SetWidth`, `SetVisible`, and `Destroy`. Indexes stay valid after
`SetColumnTitle`/`SetRowLabel` relabel a column or row.

---

[← Documentation index](../README.md) · [Repository](../../README.md)
