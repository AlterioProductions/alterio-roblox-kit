---
name: playback-test
description: Find visual and timing problems in a Roblox playtest by reading a recording frame by frame. Use when the user shares a gameplay video or frames, or says an animation, crash, effect, camera or reward looks wrong.
---

# Playback test

1. Get a 10 to 20 second recording of one thing, and one line saying what should happen.
2. Turn it into a contact sheet. With ffmpeg, one frame a second:
   `ffmpeg -i playtest.mp4 -vf "fps=1,scale=640:-2,tile=3x4" -frames:v 1 frames.jpg`
   For fast moments use `fps=4`; 12 frames then cover 3 seconds, so add `-ss <start>` before `-i`.
3. Read the frames in order. For each problem give the frame number, what is wrong and why a player would care. Look for:
   - things that vanish, pop in, float or sink into the ground
   - the camera blocked, too close, or looking away from the action
   - an action with no visible result
   - text cut off, too small or gone too soon
   - long stretches where nothing changes
4. If the frames do not show it, say so. Ask for closer frames rather than guessing.
5. Open the full-size frame before changing code. Fix the worst problem only.
6. Record the same thing again and compare the same moment.

Frames carry no sound and miss anything between them. Player names and chat should be cut out before a recording is shared.
