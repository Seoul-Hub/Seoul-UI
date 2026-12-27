# Paragraph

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
            Callback = function()
                print("Open Guide")
            end,
        },
    },
})
```

Paragraph has its own dark rounded box and supports at most 3 Buttons. It
has no Flag.

Methods: `SetTitle`, `SetDesc`, `SetImage`, `SetThumbnail`, `SetButtons`,
`SetPosition`, `SetWidth`, `SetVisible`, `Lock`, `Unlock`, and `Destroy`.

---

[← Documentation index](../README.md) · [Repository](../../README.md)
