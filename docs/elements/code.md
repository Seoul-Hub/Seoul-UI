# Code

```lua
local Code = Group:Code({
    Title = "Loadstring",
    Icon = "code",
    Code = 'loadstring(game:HttpGet("..."))()',
    Copy = true,
    Callback = function()
        print("Copied")
    end,
})
```

Code displays and copies text; it never executes it. `Copy = false` hides
the button while programmatic `Code:Copy()` still attempts to copy.

Methods: `SetCode`, `Copy`, `OnCopy`, `SetCopyEnabled`, `SetTitle`,
`SetIcon`, `SetPosition`, `SetWidth`, `SetVisible`, and `Destroy`. No Flag.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
