
# CardGrid

Slot cards in a grid: `Columns` × rows of equal cards, each with an
optional `Image`/`Icon` on the left, `Title`, `Desc`, and a small
`Meta` line under them (for example `"HP 39"`). Slots without an item
show `EmptyText`. Narrow containers drop columns (cards never go under
`MinCardWidth`) and the height reflows. Asset images are never tinted;
Lucide icons follow the theme. Display/action only: Flag warns and is
ignored, nothing is saved.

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

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `nil` | Name used in Search and the locked toast (no header is rendered) |
| `Desc` | string | `nil` | Search text |
| `Columns` | number | `3` | Requested columns, clamped 1–6; fewer when narrow |
| `Slots` | number | item count (min 1) | Total slots, clamped 1–24; grows to fit `Items` |
| `Items` | table | `{}` | Items by slot index (sparse allowed) |
| `EmptyText` | string | `"Empty slot"` | Text on empty cards |
| `Locked` | boolean | `false` | Blocks clicks; `SetItems`/`SetSlot` still work |
| `Callback` | function | `nil` | `Callback(slot, item)` on card click; `item` is `nil` for an empty slot |

Item fields: `Title`, `Desc`, `Meta`, `Image` (wins over `Icon`),
`Icon`, `Value` (your own id, handed back in Callback), and
`Locked = true` to block that card only.

Card metrics are configurable per grid. Defaults are the Seoul UI
standard card (`CardHeight = 84`, `Gap = 12`, `ImageSize = 52`,
`Padding = 14`, `TextGap = 12`, `MinCardWidth = 148`, Title 14 /
Desc 12 / Meta 12 / Empty 13). Pass exact numbers to match a reference
layout, for example `CardHeight = 80, Gap = 8, ImageSize = 64,
Padding = 8, TextGap = 8, TitleY = 8, DescY = 28, MetaY = 46,
TitleTextSize = 13, DescTextSize = 11, MetaTextSize = 11,
EmptyTextSize = 12, EmptyX = 16, EmptyY = 30`. `Background`,
`HoverBackground`, and `MetaColor` accept a theme token name (`"Tab"`,
`"SheetTop"`, `"Dim"`, ...) or a Color3/hex string.

CardGrid is a generic Element. A Party screen is a custom feature you
build from it (for example with [Pager](pager.md)); it is not a library
Element.

## Methods

| Method | Description |
| --- | --- |
| `SetItems(items)` | Replace all items (slot count grows to fit) |
| `SetSlot(slot, item)` | Set one slot (`nil` item clears); slots past the end extend the grid, max 24 |
| `ClearSlot(slot)` | Empty one slot |
| `SetColumns(columns)` / `SetSlots(slots)` | Change grid shape (clamped 1–6 / 1–24) |
| `SetEmptyText(text)` | Update the empty-card text |
| `SetTitle(text)` / `SetDesc(text)` | Update Search/toast name |
| `Lock()` / `Unlock()` | Block/allow clicks |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
