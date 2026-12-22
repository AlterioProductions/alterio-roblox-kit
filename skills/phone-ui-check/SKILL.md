---
name: phone-ui-check
description: Check a Roblox game's menus and buttons on phone, tablet and PC for cut-off text, overlaps, things off screen and buttons under the thumbs. Use after building or changing any Roblox UI, or when the user says the UI is broken on mobile.
---

# Phone UI check

Two halves: a script finds the measurable mistakes, then someone looks at the picture.

1. Set Studio's device emulator to a small phone held sideways. Press Play and open the screen to check.
2. Run `ui-checker/dist/UiCheck.luau` from this kit in the command bar, client side. In an installed plugin it is at `${CLAUDE_PLUGIN_ROOT}/ui-checker/dist/UiCheck.luau`. It only reads the UI and prints a list. If you cannot reach Studio, ask the user to run it and paste the result.
3. Fix each issue at its cause: the layout or size, not a one-off nudge. For something that breaks a rule on purpose, such as a badge over a corner, set the attribute `UiCheckIgnore` on it.
4. Look at a full-size screenshot for what the script cannot see:
   - nothing of the game's own on the move stick, the jump button or Roblox's top bar
   - the middle of the screen is clear during play
   - text is readable at arm's length
   - one main button per screen, and closing is easy
5. Repeat with every menu open, then on an upright phone, a tablet and a PC. Use long names and big numbers, not just short test text.

UiCheck reads the screen size Studio is showing, so a pass on one device says nothing about the others. It skips BillboardGui and SurfaceGui.
