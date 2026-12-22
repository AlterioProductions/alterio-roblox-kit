# Build order: how we make a Roblox game with AI

AI builds fast, so it also builds the wrong thing fast. This order catches mistakes while they are still cheap.
Do not start a step until the check before it passes.

| Step | What you make | Check before moving on |
|---|---|---|
| 1. Brief | One page, using `brief-template.md` | You can say the main action in one line |
| 2. Target picture | One picture each of the world, the main screen and the main object | You would be happy if the game looked like this |
| 3. Grey blockout | Plain parts at the real size, no detail | You walked it in a phone view and the size feels right |
| 4. One finished slice | One area, one good model, one screen, the main action with sound and effects | A second judge scores it 8 or more from a real playtest |
| 5. Recipe | The sizes, colours, materials and steps that worked, written down | Someone else could follow it |
| 6. The rest | Make 1 more, then 3, then the rest | Each batch is compared with the slice |
| 7. First minutes | Joining, first reward, progress, shop | A new player gets it without help |
| 8. Whole game | New player, returning player, buyer, joining halfway through | All four work on a phone |

## Habits that save the most time

- **Agree on the look first.** Building a whole map before choosing a style means building it twice.
- **Measure, do not guess.** "Like that game" is not a size. Count studs, seconds and prices, and write the numbers down.
- **One good example before many.** Do not ask for 30 animals until one is right.
- **Look at it in the game.** A model can look good alone and wrong from the player's camera.
- **Two tries, then change the method.** If the same fix fails twice, stop changing numbers. Try another approach or explain the problem to a fresh AI chat.
- **Write down every correction.** Keep a `lessons.md` and have the AI read it at the start of each session.
- **Check the neighbours.** After a change, test what sits next to it. A shop change can break the tutorial.
- **Save often.** Keep versions, so a bad change is easy to undo.
