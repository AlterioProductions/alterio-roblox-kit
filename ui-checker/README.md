# UiCheck

Reads a live Roblox menu and lists what is broken, as plain text that you or an AI can act on.

```
UiCheck: 2 issue(s)
  [spill] UiCheckExample.Card.Spill: sticks out of Card by 40px
  [overlap] UiCheckExample.Card.Buy: overlaps Gift by 30px
```

## Use it

**Quick way:** paste `dist/UiCheck.luau` into the Studio command bar. It checks the player's screen while playing, and StarterGui when not.

**In a script:** paste `dist/UiCheck.luau` into a ModuleScript named `UiCheck` in ReplicatedStorage, then in a LocalScript:

```lua
local UiCheck = require(game.ReplicatedStorage.UiCheck)
print(UiCheck.format(UiCheck.run({
	root = game.Players.LocalPlayer.PlayerGui, -- optional: what to check
	disable = { "overlap" },                   -- optional: rules to skip
	tolerance = 2,                             -- optional: pixels of slack
})))
```

## What it reports

| Name | Meaning |
|---|---|
| `truncated` | Roblox has cut the text off |
| `overflow` | the text is bigger than its box |
| `spill` | something sticks out of the card it sits on |
| `offscreen` | something visible is outside the screen |
| `overlap` | two buttons or texts beside each other cross |

If something breaks a rule on purpose, give it the attribute `UiCheckIgnore`: `true` skips every rule, `"spill,overlap"` skips those two.

## Limits

It checks only the screen size Studio is showing. It skips BillboardGui and SurfaceGui, ignores rotation, and compares overlaps only between items in the same parent.

## What each file is

- `dist/UiCheck.luau`: the finished tool in one file. Use this one.
- `src/`: the same tool in two parts, for changing it. `rules.luau` holds the rules, `init.luau` reads the menu.
- `examples/broken-ui.luau`: builds a deliberately broken menu to try it on. Use an empty place, not your real game.
- `tests/run.luau`: checks the rules without Roblox. Needs Lune: `lune run tests/run`, from this folder.
- `tools/bundle.py`: rebuilds `dist` after you change `src`: `python tools/bundle.py`.
- `default.project.json`, `rokit.toml`: settings for the Rojo and Rokit developer tools.

Covered by the kit's [LICENSE](../LICENSE). Do not share or sell these files.
