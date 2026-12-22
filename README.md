# Alterio Roblox Kit

Free-to-use prompts, checklists, code and Claude Code skills for making Roblox games with AI, from **AlterioProductions**.

You do not need to be a programmer. Pick the problem you have, open that file and follow it.

## Start here

| I want to... | Open |
|---|---|
| Start a new game | `workflow/brief-template.md`, then `workflow/build-order.md` |
| Make my menus look better | `prompts/picture-method.txt` |
| Know if my game is any good | `prompts/second-judge.txt` |
| Find out why something looks wrong | `prompts/playback-test.txt` |
| Fix my buttons on phones | `checklists/phone-buttons.txt` and `ui-checker/dist/UiCheck.luau` |
| Make rare drops feel fairer | `code/Pity.luau` |
| Make my map look warmer | `checklists/lighting-settings.txt` |
| Make a better thumbnail | `checklists/thumbnail.txt` |
| Publish an update | `workflow/release-checklist.md` |

To download everything, press the green **Code** button, then **Download ZIP**.

## What each file is

### Prompts
Text you paste into Claude, or any AI that can read pictures. Change the words in [brackets] first.

- **`picture-method.txt`**: three prompts. The AI works out the style rules in a picture you like, builds your own menu from those rules, then improves it. It is for learning a style, not copying someone's art.
- **`second-judge.txt`**: a fresh AI chat, which did not build your game, scores it out of 10 and lists fixes.
- **`playback-test.txt`**: turns a short recording into frames so an AI can point to the moment something goes wrong.

### Checklists
Read them and tick things off. No AI needed.

- **`phone-buttons.txt`**: where buttons can go without sitting under a player's thumbs.
- **`thumbnail.txt`**: how to make a thumbnail that still works when it is tiny.
- **`lighting-settings.txt`**: exact numbers for warm, late afternoon lighting, and where to type them.

### Code
Luau, the language Roblox uses.

- **`Pity.luau`**: a rare drop whose chance rises after a run of bad luck. To use it:
  1. Add a ModuleScript to ServerScriptService, name it `Pity` and paste the file in.
  2. Follow the example at the top. Roll on the server, and save the miss count with the player's data.
  3. Read the notes at the bottom before you sell rolls. Roblox has rules about showing odds.
### UI checker
The `ui-checker` folder reads your menus and lists cut-off text, overlaps and anything off screen. It changes nothing.

1. Pick a phone in Studio's device emulator and press Play.
2. Open the menu you want to check.
3. Paste all of `ui-checker/dist/UiCheck.luau` into the command bar and press Enter. The list appears in Output.
4. Repeat for other screen sizes.

That one file is all most people need. The folder has its own [README](ui-checker/README.md) for the rest.

### Workflow
- **`build-order.md`**: the order we build in, and the check to pass before each next step.
- **`brief-template.md`**: ten questions to answer before the AI builds anything.
- **`release-checklist.md`**: what to check before you publish.

### Skills, for Claude Code
A skill is a set of instructions Claude Code loads by itself when the job matches. You only need these if you use Claude Code.

- **`feature-loop`**: builds one feature at a time and proves it in a playtest.
- **`second-judge`**: gets an independent score.
- **`playback-test`**: reads a recording frame by frame.
- **`phone-ui-check`**: checks menus on every screen size.

To install, download this kit, then type these in Claude Code with the path to your folder:

```
/plugin marketplace add ./alterio-roblox-kit
/plugin install alterio-roblox-kit@alterioproductions
```

Then ask normally, for example "check my shop on a phone".

The `.claude-plugin` folder only tells Claude Code what is in the kit. You can ignore it.

## Good to know

- AI makes mistakes. Test everything in Studio, and keep a saved version you can go back to.
- An AI's score is an opinion. Real players are the real test.
- Roblox changes its rules and limits. Check the [Roblox docs](https://create.roblox.com/docs) before you sell anything.

## What you can and cannot do

You may use this kit to build **your own Roblox games**, including games that earn money.

- **You must** show the credit "AlterioProductions" in any game that uses our code, where players can see it.
- **You may not** share, re-upload or post the files anywhere, changed or not. Send people the link to this page instead.
- **You may not** sell or rent the files, or put them, or anything made from them, in a paid product, course or pack.
- **You may not** say you made it.

If you break these rules, your right to use the kit ends straight away.

The kit is **source-available, not open source**: you can read it and use it, but it stays ours. The full terms are in [LICENSE](LICENSE), which has not been checked by a lawyer.

Not affiliated with or approved by Roblox or Anthropic.
