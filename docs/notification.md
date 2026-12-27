# Notification

Notification is a modern toast in the bottom-right corner. It also enters
the Notifications log opened from the Window bell.

```lua
SeoulUI:Notify({
    Title = "Config Saved",
    Content = "Your settings have been saved.",
    Icon = "check",
    Duration = 3,
    Kind = "Success",
})
```

## Props

| Prop | Type | Meaning |
| --- | --- | --- |
| `Title` | string | Bold heading |
| `Content` | string | Wrapped supporting text |
| `Icon` | string/number | Lucide, `rbxassetid://...`, or asset id |
| `Duration` | number | Seconds, clamped to 1–15; default 4 |
| `Kind` | string | `Info`, `Success`, `Warning`, or `Error` |

Identical repeats merge into the existing toast and restart its timer
(anti-spam). The toast itself shows no ×N count badge; the repeat count only
appears on the row in the Notifications log. Hovering a toast pauses its
progress. The close X dismisses it with a red hover.

`Window:Notify(config)` is also available and returns a handle with
`Close()`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
