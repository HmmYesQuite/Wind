Submission for Terra Hackathon.
This is the most recent version of the Wind Demo: https://hmmquite.itch.io/wind-demo-terra


Controls:

WASD for movement

E to interact with certain objects

Tab to open and close inventory

1 through 9 to select an inventory slot; using the scroll wheel works as well.

Left mouse button to use an item in your inventory. Fishing rod, blocks, workbenches, axes, etc.

To fish, use Left mouse button to pull the line in, and Right mouse button to lower the line.

To build, hold the item and use Left mouse button. You can only place things near you and that are connected to another block. For the workbench, you can only put it on two empty blocks.

To break a block or object you placed, hold down the left mouse button on it; after a second, you will pick it up.

To place new ships, use the blueprint table to pick a prefab to place in the world.

Chests can be used to store items; breaking them will put the items back in your inventory; overflow will be deleted.

To use the Hot Air Burner, interact with E, it lets you increase or decrease the lift. You have to add fuel to it so it burns; press items at the top right (these are from your inventory) to add them to the burn slot at the bottom right.

Esc will open the pause menu

Pressing F1 will show the wind Perlin noise

Pressing F2 will put the player in noclip+flight mode.

Pressing F3 will skip ahead a bit in the day.





Most recent devlog summary:

WEEK 10:

Changes:

Weather - New weather system with a variable that goes from 0 to 1. 1 being fully stormy, 0 being no weather. Weather comes from a seeded noise map so it slowly goes up and down. It uses the world seed so all weather is the same if you put in the same seed. Weather gets saved in the save file. Wind gets stronger depending on how stormy it is. The wind affects the rain particles. Pressing F4 will force a storm to show up; pressing it again will toggle it off.

Rain - Two layers of particle rain spawners. One is closer; the other is further back for depth. Rain makes a splash effect when it hits the top of a surface. Only works from straight down; it doesn't spawn on block sides yet, even if rain is leaning.

Sky - When there is weather, the sky gets tinted gray, as well as the sun. The nights don't get as much darker, but stay gray.  A new cloud layer is made specifically for storm clouds that are much darker.

Visuals - Some visual tweaks to the lanterns and tile shader to make the lights brighter, but balance it by turning the sun brightness down.



WEEK 9:

Changes:

Edge lighting - New lighting shader for the cliff and the vessels. Tiles facing light such as the sun or a lantern will now have a colored glow on their edge; it fades the farther it is from the source. It updates when blocks are placed or broken. It also correctly rotates itself with the ship's tilt if needed.

Terrain - The cliff generation now gets split into chapters; each chapter has a set number of pieces that spawn in between them. The transition pieces are where a new chapter will start, and it could change what tiles spawn. The terrain also has background tiles for stuff like rock and wood. The terrain can also spawn new cloud layers. Ships can also be spawned by certain terrain pieces; they spawn with the correct lift to stay afloat.

Intro - Intro can now be skipped by pressing the Enter key.\

Art - Reworked the texturing of the rock, also made some new wood colors. Made a wooden cabin tileset, not used in game yet.

Bugs - Fixed a problem with the intro cutscene not getting saved; also, the position wouldn't be saved if the player was not on a ship.



WEEK 8:

Changes:

Sky shader: Replaced the old parallax2d sky picture with a colorRect on its own layer, and a shader was attached. The shader has pixel snapping to fit the pixel size of the game. It has a gradient to blend the horizon with the top of the sky vertically. Color bands were added to separate some of the color groups; dithering was added to make this look feel better. The band() function takes care of this. A sun was added that follows a circular path. The sun has a glow that changes colors when near the horizon. When the sun goes behind the horizon, it gets hidden and fades away. During the night, stars will appear and form a basic Milky Way visual. Throughout the day, the sky colors will change based on the lighting. The world tint was also updated to tint the rest of the game to these colors.

Cloud Shader: The old shader I had to blur the clouds was repurposed to improve the looks of the clouds following the updates to the sky shader. The colors in the cloud textures were turned into a light-to-dark value. It uses these colors to get its shade, haze, edge colors, and sun direction. Far-away clouds get hazy and a different tint. The shader was also added to the clouds you see in the layer you fish in.

Moving to PC: Moved the game from my Mac to my pc; had to make some changes to the version to get it to go over properly.

Art: Plenty of artwork was made for next week for things like foliage, new rock types, and more wood pieces.



WEEK 7:
Changes:

Chapter 1 - There is now an intro cutscene. The player starts asleep on the ship, then wakes up and stands, and then they can walk around. Then the camera pans to the chapter title card, and after it fades, the main game starts. The cutscene has two custom animations for the player: Sleeping and waking up.

Main menu - New main menu button on the pause menu. The Main menu has some basic buttons, mostly copied over from the pause menu. Everything is untextured now; next week I plan on texturing them. New game is on the menu; it creates a new save file and resets everything. The save system got some small improvements; it now saves what "progress" things have happened, such as seeing the intro or seeing some of the tutorial tips.

Hot air Burner rework - I wasn't too happy with how the hot air burner was working. Before, you would choose the exact height you would want to be at, and then once your fuel ran out, you would fall back down to 0. Now you increase the rate of change; you must have fuel in the burner to increase the lift. There is still a max height you can reach, but it's through air pressure, much more realistic. Going down doesn't need fuel in the burner. I might hook up a more visual representation of "venting" air to go down.

Propeller - A new placable propeller pushes the ship in the opposite direction. Use E to toggle it on or off. The propeller at the end has an animation of it spinning. It places directionally based on the way the player is facing. The propeller is not craftable yet.

Terrain - New cliff piece builder tool, makes it easier to make a lot of pieces. It also lets me put objects in the pieces and choose the data.

Clouds - Improved them by making them cover the whole sky vertically instead of just horizontally. They also leave and enter the screen slightly better.



WEEK 6:

Changes:

Save system - The save system got the upgrade it deserved. Before, I would have to create a new function for every new system in the game that I wanted to be saved; now it's infinitely simpler. I was using a JSON file before to save the files, but this just added complications; I would have to convert strings to integers all the time, which was a pain. The new system allows me to just set an @export_storage var for any variables I want saved. For the more complex things that need to get saved, like terrain and the ships, I still have to use a to_save and load_save function, but there weren't really any better options.

Hotair Burner - Hooked up the UI and logic; it works now. There is a bar on the left that shows the lift, and you can adjust the target lift with the buttons. To have it actually do anything, there needs to be fuel in it. Click the wood in the top right to add some from your inventory. Each piece of fuel only burns for a certain amount of time.

Rope -  Rope now breaks if there is too much strain on it, they have a max distance, anything past this distance will turn the rope red and eventually snap. You will not get the rope back if it snaps.

Chests - Chests are a new placable object. You can interact with them by pressing e. You can drag items from your inventory to the chest inventory. The chest data gets saved in the save system. If you break the chest, it puts the items into your inventory. Any overflow gets deleted (will be changed later).

Lanterns - Lanterns can now be placed, crafted, and interacted with. The default ship no longer spawns with two lanterns.

Other changes include a lot of new artwork for stuff like the chest and hotair burner UI. There were a lot of bug fixes from the new changes.



WEEK 5:

Week 5 notice: Some very unfortunate circumstances made this week a little lower quality than I would have liked. Recently, my PC's RAM unexpectedly broke during the worst possible time in history. So I had to dig up a semi-old Mac and try to get everything set up on it in time. So if some parts of this week's submission are a bit weaker compared to my other weeks, hopefully this should explain it.

Changes:

Terrain - There is now a giant cliff on the right side of the player. It goes up 20 * 16 tiles. Right now there is nothing important at the top; eventually there will be. The terrain can be collided with on the vessels; however, there is a bug where, if you are standing on a vessel, the player can get clipped into the terrain. This is because the terrain doesn't have a collision proxy yet. 

Terrain Interaction - You can place tiles, break tiles (only ones you've placed), place objects, tie rope between ships and terrain, and collide with the terrain. Eventually, I will add a pickaxe that lets you break the stone.

Hot air Burner - There is a new object you can place on the vessels. Its main goal is to let you change how much lift your vessel has. Pressing + and - raises and lowers its height. There is a minimum and maximum amount of lift. Important notice: right now the default value is set to max, so pressing + won't appear to do anything until you lower yourself. Also, the burners' lift doesn't get saved in the save file yet; it will next week.

Cleanup - changed some outdated values and variable names.

Save system - added the terrain, and placing/ breaking to the save system.



WEEK 4:

Changes:

Ships - The blueprint table is a new placable that, when you press E to interact with it, shows a list of prefabs to place in your world. The screen zooms out to let you place the ship in the world. Once the ship is placed, it's fully interactable. The ships now have better float physics; they use a lift and weight system, where the balloons actually count towards their lift.

Ropes - Rope is now able to be used and crafted; click the starting point and then click the end point. It only works on two separate ships. Use the knife item to cut the rope and get it back. Rope bridges are a variation of rope; however, you can walk on them, and they don't sag. All these new items have recipes as well.

UI - New 8-slot custom hotbar texture, with a selected slot indicator. The hotbar now fades away after a couple of seconds of no interaction. The inventory now has new art, just more polished versions of the original default textures. Pause menu has a "dev" items switch that lets you toggle if you want the test items when you start a new game.

Save system - All the new things are hooked up with the save system; still plan on reworking it soon.



WEEK 3:

Changes:

Building - Craft workbenches and wood platforms, and hold them to place them on the ship you are standing on. If it turns red, then you can't place it. It's ranged.

Breaking - Holding the axe lets you break things that you placed down, like the planks or the workbench. It gives you the item back. You have to hold down the left mouse button for it to start breaking.

Saving - A very hardcoded save system; it has an auto-save that triggers on things that you change in the world, like placing, using, moving, etc. It stores it in a JSON file and remembers your progress even if you reload the tab, which I think is pretty neat. I am for sure gonna have to make some big changes to it because I have to manually add a new category every time I want to add something new.

Day Night - 300-second day-night cycle. It cycles through a gradient and tints everything on screen. Pressing F3 skips ahead a bit.

Lanterns - Have a point light now so they look better + new texture.



WEEK 2:

Added a working inventory system. Pressing Tab will open it.

There are two tabs: Crafting and Storage.

In the crafting menu, you can choose a recipe to craft (only 1 right now)

In the storage menu, you can choose one of the storage containers by hovering over the player's pockets (will improve visuals next week). These pockets have 4 slots each; you can pick up and drag items from one pocket to another, or to the hotbar. Items will automatically fill in their respective stack and will default to the hotbar.

The debris in the clouds now does something. If you collect enough, you can craft a fishing rod (pointless now because you already start with one). These materials include things like sticks, rocks, and string.

My attempt at this week's theme: Antique.

I added a "unique" item type. Uniques can randomly and rarely spawn in the cloud layer below; there can only be 1 on screen at all times. Once you collect one of these uniques, you can never catch it again.

The two uniques in the game right now are a pocket watch and a rare coin. Neither has any uses but looks cool. I plan on expanding this system.

The player now has proper textures and animations! I used Aseprite to make them, but importing them into Godot was giving me some grief. I had Claude make a quick script for importing them.

There are two animations: idle and walking.

When the player flips directions (walking left, walking right), they now have a smooth flipping animation. It's a little intense when you move your mouse across the screen a lot, but I think it's better than it just teleporting.



WEEK 1:

This update was mainly focused on simple gameplay systems, for example:

Fishing, debris floating in the cloud layer, inventory, holding items, QoL, and more.

The main addition was the fishing mechanic. Right now, holding out your fishing rod and clicking will toss out your line; holding right-click will begin to lower it down. Once you reach the cloud layer below, items will start drifting across the screen. Once you hook one of these items, you can pull it back up to the player using left-click. You will then pick up the item, and it will appear in your inventory.

Items can stack if they allow it, such as apples and pears.



Credits:

Pixel font: https://managore.itch.io/m3x6

Fruit sprite sheet: https://melancholyg.itch.io/16x16-pixel-art-food-sprites
