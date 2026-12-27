# Input

```lua
local Input = Group:Input({
    Title = "Config Name",
    Desc = "Name for the next snapshot",
    Icon = "pencil",
    Value = "",
    Placeholder = "Type here",
    Type = "Input",
    Flag = "ConfigName",
    Locked = false,
    Callback = function(value)
        print(value)
    end,
})
```

`Type` is `"Input"` or `"Textarea"`. Callback fires once when editing
finishes and the value changed, not on every keystroke.

Methods: `Set`, `SetPlaceholder`, `SetTitle`, `SetDesc`, `SetIcon`,
`SetPosition`, `SetWidth`, `SetVisible`, `Lock`, `Unlock`, and `Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
