# Costa's G19 playtest notes n35-n81 (tracker notes tab, 14 Dec 2026, his words as recorded)
Source build G19_2026-12-13_1730 unless stated. Status as of ~8:30 am ET 14 Dec: prog = in progress or landed on main, not yet confirmed by Costa; open = nothing landed yet. Nothing is struck until Costa confirms in a build he plays.

n35 [prog, drbc12pit_v70] Drawbridge C12 cockpit view is not realistic of the vehicle at all. Craft hidden in pilot view, eye at the old D77 offset. Fix = draw the C12 cockpit with a C12 eye at seated height.
n36 [prog, FFX-03 Astra] The shorter, more realistic engine flames are needed.
n37 [open] New Drawbridge cockpit has a big bar down the middle, really annoying. Remove it and make one pane of glass down the middle. Pressing V went new cockpit, old cockpit, third person, old cockpit, so I couldn't get back to the new cockpit view.
n38 [prog, 7747611d] Start and drop-in: yes to all 4 sheet questions, except I still feel I started too close, maybe twice the distance of what it is now.
n39 [prog, 7747611d] Flight felt good, but the Drawbridge is still a little too fast. Flying forward at 200 it took a really long time to slow down; needs a better braking force.
n40 [prog, 7747611d] Shot down by the out-of-bounds missile: it said crash landing but the ship looked super weird, I could see through parts of it, like a bad model. The crash and slide felt good, but it kicked me out on the sand at a random moment, not inside the vehicle, and I took no damage, which is not what I want. Then the vehicle is floating.
n41 [prog, Astra DRB-01 fans] The Drawbridge C12 fans don't spin.
n42 [prog] Landing gear should compress and bounce on landing.
n43 [open, taste] Some shadows are a little dark, which may be good. Maybe we need a vibrancy pass or something. (High graphics setting looks pretty good, very sharp.)
n44 [prog, 48ab4b20] Drawbridge: the front area I could walk in very smoothly, but I clipped through the rear area's stairs and couldn't jump into the rear passenger bay.
n45 [prog, 48ab4b20] Drawbridge: I can clip through the turret on the back.
n46 [prog, 48ab4b20] Drawbridge: I couldn't operate the rear turret.
n47 [open] Stuck on the flying-vehicle pad: near one of the inner rings there's an area you drop maybe a quarter centimetre and get stuck in the ground (I could jump out). Also weird squares on that landing surface.
n48 [open, CONTENDED] Hitching again, I believe at the first explosion of the enemy ship. The second one, not so much.
n49 [open] Holding Ctrl did not enter the landing mode where the engine turns off.
n50 [open] The missiles that came out of the Drawbridge weren't great; they weren't actually fleshed out.
n51 [open] Flying the Trebuchet: feels pretty good, I like the effects. The missiles are very weak. They should feel like the barrage from the Vulture in Halo Wars: similar arc, speed and explosive effect. (Planned together with n50.)
n52 [open] Flying the Trebuchet close to the ground, the landing legs randomly went up on their own even though I was really close to the ground, and then it crashed and blew up.
n53 [open, CONTENDED] I was getting down to about 45 FPS when flying the Trebuchet.
n54 [open] The black wall after the ramp that you can phase right through is back (we had it in the past).
n55 [open] Tactical map: none of the buildings showed up, none of the vehicles showed up, and the units and my squads are still 2D.
n56 [open; Claude 2 Bastion driving landed OFF] Bastion: it looks good walking around, but where's the driver's seat? I can't find it.
n57 [open] When I die, there's a repetitive sound that happens really, really fast.
n58 [open] Flying a Moth: the engine effects need to be tuned way down and match the rest of our engine effects style.
n59 [open] The storm still looks like a flat plane: every time I rotate in the vehicle it looks like it moves just as much. It should look like its own independent body, no matter the direction I come from.
n60 [open] Flying a Moth very far from the base, I can hear the base guns fire like I'm next to the base.
n61 [open] Tortoise: I shouldn't be able to operate the gun while I'm the driver.
n62 [open] Tortoise: the gunner view is bugged, it's like I'm inside the gun.
n63 [open] Tortoise: the deployment mode didn't really work. I don't see any of the arms that came out.
n64 [open] Hawkmouth bomber: spawned it in and got the same bug, stuck on the terrain and couldn't go up. Every time I hold Space it just sticks, then blows up.
n65 [open] For testing: if there's a hull on the pad I get an error. For vehicles, spawn me somewhere nearby that's available; for a flying vehicle, spawn me in the air about a kilometre up with a speed above stall.
n66 [open] The Lance was not nearly as responsive as the Moth. It shouldn't be as responsive, but I kept feeling like I was barely fighting stall the whole time, whereas the Moth was so easy to keep afloat.
n67 [prog, land-nospirit-1] Flying the Sabre I locked onto the Spirit of Fire. Is the Spirit of Fire still 6 kilometres below the map?
n68 [open] In the Sabre at 3% health, scraping along the ground: nothing happens. I'm stuck at about 212 m/s and can't move, just hugging the ground until I hit a wall and die.
n69 [open] Copy the Bull's gunner view over to the Bison. When shooting the Bison I'm looking through the back of the gun, so I can't see what I'm shooting at.
n70 [prog, land-nospirit-1] Why is the Spirit of Fire still in there? I thought that was one of the major things we got docked on in the code review. It should be completely deleted from this map.
n71 [open] The Crossbow was stuttering a little about 2 km from the base, but only in hover mode: bouncing up and down. In forward flight it was very smooth.
n72 [prog] Hold Ctrl on the ground to turn the engine off: make it 2 seconds instead of 3, and make sure it actually works. I want a loading bar or circle on screen that says engines off.
n73 [prog] Crossbow forward speed feels right, maybe a touch too fast. Make stall speed 40 and bring its maximum speed down by another 15 to 20.
n74 [open] The fans didn't spin in the Trebuchet model. That needs to change.
n75 [open] The Tortoise, when in lockdown mode, lifted off the ground.
n76 [verdict] G19 verdict: overall about 3.5, definitely better than the last build; smoothness 4; Crossbow forward speed 4 once the changes are in. No boost in hover: yes. Trebuchet rear push was great. Enemy wreck settle looked better. Number one thing to fix next: definitely the Spirit of Fire, then the low-hanging fruit. Priority is a better code review score.
n77 [prog] Astra's round 3 for the Drawbridge looks great. I choose B3, showy but real.
n78 [prog, approvedsnd_v70] I heard a lot of those old AI-generated beeps and bops put in as placeholders. Only use sounds I've approved in the sound library. If it's not the right sound, we can find another one.

## Decisions page, 14 Dec (also on the tracker)
n79 [prog, hawkfloat_v70] Hawkmouth: instead of wheels on the bottom, give it a weak automatic hover like the Ghost in Halo. Not hover mode: if it isn't forced hard into the ground it just hovers a little, slowly pulsing up and down, with little blue hovering lights.
n80 [prog, beetlewalk_v70] Titan Beetle: the whole point of a walker is that it walks over rocks. It should articulate and walk over anything, not run into rocks.
n81 [prog, Astra fans R2] Turbine fans (DRB-01 fans): make them actually look like a turbine impeller, not a fan used in my grandma's house.
