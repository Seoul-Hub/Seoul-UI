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
has no Flag; passing one warns and is ignored.

There is no separate Information element and no `Style` option. An
information block is a plain Paragraph with only `Title`, `Desc`, and
`Icon`:

```lua
Group:Paragraph({
    Title = "Wild Information",
    Desc = "Wild encounters use the selected grass.",
    Icon = "info",
})
```

Methods: `SetTitle`, `SetDesc`, `SetImage`, `SetThumbnail`, `SetButtons`,
`SetPosition`, `SetWidth`, `SetVisible`, `Lock`, `Unlock`, and `Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
