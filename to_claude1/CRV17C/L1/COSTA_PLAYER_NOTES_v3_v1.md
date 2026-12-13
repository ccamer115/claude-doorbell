# What's new in this build: player notes for the 6 pm hand check

Sorted by how likely you are to notice. Each one has a 30-second try, then what good and bad look like.
Fiction: a video game.

## You will notice these

**1. The Bull's shells now really hurt aircraft.**
- Try: take a Bull and put shells into a Trebuchet that is parked or hovering.
- Good: each direct hit takes a big bite. A Trebuchet goes 70 -> 50 -> 30 -> 10 and is down on the 4th shell (you saw 70 -> 57 after 5 before). Small craft go down in 1 or 2.
- Bad: the health bar barely moves (the old behaviour), or one shell kills a big craft.

**2. The Drawbridge stalls at 50 m/s instead of about 64.**
- Try: fly level and ease off the throttle. Then climb steeply at full throttle until it stalls, push the nose down, and pull back to level once you have speed again.
- Good: it flies slower before it stalls. When you push the nose down after a stall, it is level again in under 20 seconds and loses roughly 400 m of height.
- Your ruling stands: the nose does not drop by itself. Recovery is on the pilot.

**3. Jets leaving hover keep the way they were moving.**
- Try: in the Lance or the Bombard, drift sideways or sink while hovering, then switch to flight.
- Good: it carries that motion into flight and turns it smoothly.
- Bad: it snaps onto its nose line the moment you switch (the old behaviour).

**4. Boost looks and feels stronger on the Bombard and the Moth.**
- Try: hit boost.
- Good: the Bombard shows a boost flame, and the Moth's plume gives a real kick.
- Bad: no flame, or a flame that stays on after you let go.

**5. Your own vehicle keeps its shadow while you drive it.**
- Try: drive anything in daylight.
- Good: a shadow under your own vehicle.
- Bad: no shadow, or a frame-rate drop as soon as you get in.

**6. The pause menu no longer shows the "Old hover controls" box twice.**

## You might notice these

**7. The loading screen.**
- Try: load the desert as usual.
- Good: the screen lifts when loading is really done, with no stutter right after it lifts. On the PC this should look the same as before.
- It now waits for real progress: if loading truly stalls, it gives up after 20 seconds of no progress, or 10 minutes at most.
- Bad: it sits on the loading screen for minutes on the PC.

**8. The first lightning strike in a storm no longer stutters.**
- Bad: a hitch on the first strike.

**9. Far soldiers can be hit where you see them.**
- Try: shoot a running soldier about 350 m away.
- Good: hits land on the body you see, not behind it.

**10. The fortress corner turrets stop shooting at enemies who are already dead.**
- Good: they swing straight to the next live target.

**11. Survival waves keep coming when a few enemies get stuck far away.**
- Good: no long quiet gap while one stuck soldier sits out in the desert.

**12. The intro fly-in and the first time you take off have less hitch.**

**13. The chase camera.**
- It should feel the same. When something stops blocking it, it may take up to a quarter of a second longer to swing back.
- Bad: it clips through walls or feels sticky.

## Only with a friend on LAN
- **Respawn:** after you die from your own crash or your own strike, you come back at the base without snapping back to where you died, and your shots count straight away.
- **Driving through walls:** a friend's vehicle can't drive through walls or under the ground. Normal driving, bridges and ramps must feel the same. Rubber-banding on normal ground is bad.
- **Rejoining:** only your own computer gets your old body back. Someone else who joins under your name inside 30 seconds becomes "Name 2" with a new body.
- **Finding the host:** a friend finds your game on the LAN first, even if the address in the shared file is old.
- **What your friend sees:** the Elephant's deploy and its roof gun show for them, anti-air missiles home on their screen, and they no longer arrive frozen in the air when you are flying.
- **Taking seats:** two people grabbing the same seat no longer swap or throw each other out.

## Under the hood
You shouldn't see these. If you do, that is a bug.
- Crash guards in the soldier pose and sight code, safer saves, load checks on a friend's build files, and a stack of frame-time savings: big fights, the bomb burst, the map, long shots and wreck smoke.
- With every new item switched off (the "play safe" launcher), the game was checked to be identical to the last build.

## Off or not in yet, by design
- **Pre-warming the survival craft's looks at load:** the switch is in, but nothing is behind it until the laptop measures it. Expect no change.
- **Enemy wrecks that bounce instead of settling:** not fixed in this build. The fix and the small-craft bounce numbers come later, after the bounce study and your call.
- **The Low / High graphics setting:** not in this build.
- **The storm stutter:** this build has the first-strike part. The bigger storm fix is being checked separately on the PC.
- **The earlier "Drawbridge nose swings down by itself" flight fix:** withdrawn after your 18:09 ruling. The 50 m/s stall is ON.

## If something is wrong
Say which number above, and whether it happens every time. The play-safe launcher turns every new item off at once, which shows quickly whether the new build is the cause.
