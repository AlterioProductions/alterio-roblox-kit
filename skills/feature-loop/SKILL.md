---
name: feature-loop
description: Build or improve one Roblox game feature in a loop of plan, build, playtest, capture, judge and fix, with evidence at each step. Use when adding a feature, system, screen or map area to a Roblox game, or when the user says a feature feels weak or unfinished.
---

# Feature loop

Work on one feature at a time. Do not call it finished without evidence from a real playtest.

1. **Plan.** Write the feature's purpose in one line, what the player should see, and 3 to 6 checks that can be passed or failed. Include what happens when things go wrong: no money, full inventory, leaving halfway, pressing twice.
2. **Reuse.** Search the project for something that already does part of the job before writing new code.
3. **Build** the smallest complete version. Money, rewards and saved data are decided on the server, never by the client.
4. **Play it** in Studio at phone size. Try the failure cases too.
5. **Capture.** Take screenshots from the player's camera, frames for anything that moves, and the Output log. If you cannot run Studio, ask the user for these. Never pretend you saw them.
6. **Judge.** Give the captures to a separate agent or a fresh chat (see the `second-judge` skill). The builder does not score its own work.
7. **Fix** the problem a player would notice most. Then play again and check the features beside it.

After two failed tries at the same problem, change the method instead of adjusting the same numbers.

Finish with three short lists: **Done** (with the evidence), **Left**, and **Needs you**. Ask the user before publishing, spending, uploading or deleting.

If the user corrects you, fix every similar place and add one line to the project's `lessons.md`.
