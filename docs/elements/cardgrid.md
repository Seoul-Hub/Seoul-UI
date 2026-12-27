# CardGrid

Slot cards in a grid: `Columns` × rows of equal cards, each with an optional
`Image`/`Icon` on the left, `Title`, `Desc`, and a small `Meta` line under
them (for example `"HP 39"`). Slots without an item show `EmptyText`.
Narrow containers drop columns (cards never go under ~148px) and the height
reflows. Asset images are never tinted; Lucide icons follow the theme.

```lua
local Party = Group:CardGrid({
    Title = "Party",
    Desc = "Active team slots",
    Columns = 3,
    Slots = 6,
    EmptyText = "Empty slot",
    Items = {
        {
            Title = "Scovello Lv.21",
            Desc = "Scorch - Headstrong",
            Meta = "HP 39",
            Image = "rbxassetid://123456789",
            Value = "scovello",
        },
    },
    Locked = false,
    Callback = function(slot, item)
        print("Slot:", slot, item and item.Title or "Empty slot")
    end,
})
```

Clicking a card fires `Callback(slot, item)`, with `item` nil for an empty
slot. Lock blocks clicks (element-wide or per item with `Locked = true`),
never `SetItems`/`SetSlot`. CardGrid is display/action only: Flag is
ignored and nothing is saved.

CardGrid is a generic Element. A Party screen is a custom feature you build
from it (for example with [Pager](pager.md)); it is not a library Element.

Card metrics are configurable per grid. Defaults are the Seoul UI standard
card (`CardHeight = 84`, `Gap = 12`, `ImageSize = 52`, `Padding = 14`,
`TextGap = 12`, `MinCardWidth = 148`, Title 14 / Desc 12 / Meta 12 /
Empty 13). Pass exact numbers to match a reference layout, for example
`CardHeight = 80, Gap = 8, ImageSize = 64, Padding = 8, TextGap = 8,
TitleY = 8, DescY = 28, MetaY = 46, TitleTextSize = 13, DescTextSize = 11,
MetaTextSize = 11, EmptyTextSize = 12, EmptyX = 16, EmptyY = 30`.
`Background`, `HoverBackground`, and `MetaColor` accept a theme token name
(`"Tab"`, `"SheetTop"`, `"Dim"`, ...) or a Color3.

Methods: `SetItems(items)`, `SetSlot(slot, item)`, `ClearSlot(slot)`,
`SetColumns(columns)`, `SetSlots(slots)`, `SetEmptyText(text)`, `SetTitle`,
`SetDesc`, `SetPosition`, `SetWidth`, `SetVisible`, `Lock`, `Unlock`, and
`Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
