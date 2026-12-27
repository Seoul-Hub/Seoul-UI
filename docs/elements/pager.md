# Pager

Previous / label / next row. Numeric mode steps `Value` between `Min` and
`Max` (`Step` 1 by default); `Values` mode steps through a list instead
(plain strings or `{ Title, Value }` tables) and Callback receives the
selected entry's value. `Format` formats the center label (`"Team %d"`);
with `Values` it may use `%s` for the entry label or `%d` for its index.
Without `Format` the label is `"Title Value"` in numeric mode and the entry
label in Values mode.

```lua
local Team = Group:Pager({
    Title = "Team",
    Desc = "Arrows dim at Team 1 and Team 6",
    Value = 1,
    Min = 1,
    Max = 6,
    Format = "Team %d",
    Wrap = false,
    Flag = "Team",
    Locked = false,
    Callback = function(value)
        print("Team:", value)
    end,
})
```

`Compact = true` is the small centered pager: arrows 36×24, gap 8, label
90 wide at 13 bold, height 24. `ArrowWidth`, `ArrowHeight`, `Gap`,
`LabelWidth`, and `LabelTextSize` override either preset.

At a bound the arrow dims and does nothing, unless `Wrap = true` (the last
page goes back to the first). Creating never fires Callback; arrow clicks
and `Next()`/`Previous()` do. `Set(value, fireCallback)` only fires when
asked, so config Load applies through Callback. Lock blocks clicks, never
`Set`/`Next`/`Previous`.

Methods: `Set(value, fireCallback)`, `Next(fireCallback)`,
`Previous(fireCallback)`, `SetMin`, `SetMax`, `SetFormat`, `SetValues`,
`SetWrap`, `SetStep`, `SetTitle`, `SetLabel`, `SetDesc`, `SetIcon`,
`SetPosition`, `SetWidth`, `SetVisible`, `Lock`, `Unlock`, and `Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
