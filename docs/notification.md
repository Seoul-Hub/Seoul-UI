
# Notification

Notification is a modern toast in the bottom-right corner. It also
enters the Notifications log opened from the Window bell (unread dot,
relative time, repeat count).

```lua
local handle = Window:Notify({
    Title = "Config Saved",
    Content = "Your settings have been saved.",
    Icon = "check",
    Duration = 3,
    Kind = "Success",
})

-- Dismiss early if needed:
-- handle:Close()
```

`SeoulUI:Notify(config)` is the same call on the current Window; before
a Window exists it warns and returns `false`.

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `"Notification"` | Bold heading; a lone `Content` becomes the Title |
| `Content` | string | `nil` | Wrapped supporting text |
| `Icon` | string/number | per `Kind` | Lucide name, `rbxassetid://...`, or asset id |
| `Duration` | number | `4` | Seconds, clamped to 1–15 |
| `Kind` | string | inferred | `Info`, `Success`, `Warning`, or `Error` (case-insensitive); drives the semantic icon/color. When omitted or invalid, the kind is inferred from the text |

A plain string also works: `Window:Notify("Config saved")`.

## Behavior

- Identical repeats (same Kind/Icon/Title/Content) merge into the
  existing toast and restart its timer (anti-spam). The toast shows no
  ×N badge; the repeat count only appears on the Notifications log row.
- Hovering a toast pauses its progress bar and dismiss timer.
- The close X dismisses it, with a red hover.
- Toasts stack without overlapping; the newest sits at the bottom.
- `Window:Notify` returns a handle with `Close()` (returns `true` when
  it dismissed the toast). There is no Callback.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
