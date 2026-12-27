# Information

Plain information block: a bold `Title` line and a wrapped muted `Desc`
under it, with no box of its own (unlike [Paragraph](paragraph.md)).
Display only: Flag is ignored and nothing is saved.

```lua
Group:Information({
    Title = "Farm Information",
    Desc = "Pick a map and grass first.",
})
```

Text sizes default to the Seoul UI standard (Title 14 bold, Desc 13).
Pass exact metrics to match a reference layout:

```lua
Group:Information({
    Title = "Party Information",
    Desc = "Your active team. Party Eleons cannot be released.",
    TitleTextSize = 12, DescTextSize = 11,
    TitleHeight = 18, DescLineHeight = 15,
})
```

Height auto-fits the wrapped Desc and reflows its container.
Methods: `SetTitle`, `SetDesc`, `SetPosition`, `SetWidth`, `SetVisible`,
`Lock`, `Unlock`, and `Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
