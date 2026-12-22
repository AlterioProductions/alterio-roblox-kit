---
name: second-judge
description: Get an independent, harsh score of a Roblox game or feature from screenshots or frames, with fixes ranked worst first. Use when the user asks if their game is good, wants a review or rating, or before calling a feature finished.
---

# Second judge

The agent that built something is a poor judge of it. Use one that did not.

1. Collect captures from a real playtest: first screen, main action, buttons and text, a reward, the shop. Without captures, ask for them; do not score from code or memory.
2. Start a fresh agent. Give it the captures, one line about the game and who plays it. Do not tell it your opinion, the effort spent or earlier scores. If you cannot start one, tell the user to open a new chat with `prompts/second-judge.txt` from this kit.
3. Ask it to score each part out of 10, and for each part give:
   - what it saw, and in which picture
   - the player problem that causes
   - the exact change to make
4. Anything a picture does not show is written **NOT SHOWN**, never guessed. Sound and feel cannot be judged from stills.
5. The pass mark is 8 for every part. One weak part is not hidden by a good average.
6. Check that each fix makes sense, apply the top three, capture again, and use another fresh judge.

Report the score as one AI's opinion. Real players are the real test.
