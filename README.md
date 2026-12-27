# Voluntary Exile

![Original Exile logo](menu/logo.png)

Voluntary Exile is a development fork of [Exile](https://codeberg.org/Mantar/Exile), originally created by Dokimi and developed by the Exile Team.

Developed for Luanti 5.10+.

The project explores the possibilities of wilderness survival, geographical discovery, habitation and the development of civilization within a voxel-based world.

**CAUTION:** *Some people may find parts of this game difficult or disturbing.*

## Development Objectives

Voluntary Exile seeks to build upon the existing foundations of Exile while exploring the following areas:

- **Character development:** More intentional character creation, customization and development.
- **Geographical discovery:** Investigation and development of world generation, including geographical correspondence with Minecraft and Mineclonia.
- **Habitation and civilization:** Exploration of the progression from individual wilderness survival toward established habitation and civilization.
- **Documentation:** Development of a comprehensive player manual and systematic documentation of the game world, its materials, processes and relationships.
- **Semantic and museal research:** Exploration of the applicability of CIDOC CRM to the description and understanding of voxel-based worlds.
- **Preservation:** Maintenance of source history, attribution, licensing and the continuity of development.

These are development objectives rather than claims of presently implemented functionality.

Voluntary Exile is maintained independently by [Voxel World Development](https://github.com/Voxel-World-Development).

## Installation

Voluntary Exile is currently distributed as a development repository on GitHub.

Clone the repository, including its bundled dependencies:

```sh
git clone --recurse-submodules https://github.com/Voxel-World-Development/voluntary-exile.git voluntary_exile
```

Place the resulting `voluntary_exile` directory in the `games` directory of your Luanti user data directory.

Typical user data locations include:

- Windows: `%APPDATA%\Minetest`
- Linux: `~/.minetest`
- Linux Flatpak: `~/.var/app/net.minetest.Minetest/.minetest`

The original Exile game remains independently available through Luanti's ContentDB.

Voluntary Exile can be installed alongside Exile without replacing it.

## Gameplay
Challenging, at times brutal, wilderness survival with simple technology.
Use your wits to find food, water, and shelter before succumbing to the elements, while exploring the mysterious world, and developing your capacities to endure your exile.

### Features
*Player health effects* — Hypothermia, exhaustion, disease, …
*Dynamic natural world* — Seasonal weather, erosion, water flows through soil, …
*Plausible building materials* — Make shelters from the rain, kilns, smelters, …
And much more!

## World Settings
Valleys is the standard `mapgen` for _Exile_. `Carpathian` is also supported, for a somewhat more difficult and slower-paced game.

`Flat` mostly works, many biomes are altitude dependent, therefore many plants will be unavailable. Enable it in `game.conf` if you’d like to try it anyway.

## Gameplay Guide
Many different strategies might work, and part of the fun is figuring out what does, and catastrophically does not, work. &smile; &frown;

Here are some early steps you might pass though:
1. **Craft**   basic tools. **Find** a suitable camp site quickly before you get tired.
1. **Build**   a bed to rest in, plus shelter, and maybe fires for warmth.
1. **Weave**   rudimentary clothing and blankets to begin improving your rest rate.
1. **Make**    a kiln, and fire pots. **Harvest** wild foods from trees while you wait.
1. **Collect** water with pots, and build up a freshwater supply, into a cistern if needed.
1. **Farm**    food plants, herbs, and fibrous canes to build up supplies.
1. **Explore** and gather mineral resources for more advanced tools.

You start in spring. Maybe some pangs of winter linger, so beware the night.
Enjoy the rains while you can. Soon the hot, dry weather of summer will arrive.
Running out of water, or becoming exhausted from the heat, is a real risk.
After that will come the sub-zero conditions of winter.
Starvation and freezing are hard to avoid without preparation.

### Some Tips and Tricks
- **Beds**           are important: If you’re exhausted you get hypothermia/heat stroke.
                     Get under shelter in a nice temperature.
- **Time**:          Do your crafting, organizing, planning while you rest.
- **Weather**:       Extremes sap your energy.
                     Like real life, walking around in a snowstorm is a bad idea!
- **Temperature**:   Build a shelter, with a fire place or lots of torches.
                     You can also go underground; caves sufficiently deep are safe from weather.
- **Water**:         You can drink cave drips (click them).
                     Water pots collect rain water.
                     Some plants, and food quench your thirst.
                     If you’re desperate, you can try to melt ice,
                     or dig a seepage pit in wet ground and wait for water to flow into it.
- **Food**:          Eat things and see if you live!
                     You can catch animals with clubs (right-click while wielding).
- **Clothing**:      Simple grass clothing can be woven quickly, and can be a lifesaver.
                     Better clothes can be made by soaking bundles of the right kind of plants.
- **Farming**:       Digging tools also can till soil.
                     Punching depleted agricultural soils with fertilizers will restore them.
- **Illness**:       Keep an eye on “health effects.”
                     You may have eaten something bad, or have a terrible disease.
- **Drugs**:         Some plants have useful medicinal effects.
                     Be careful not to overdose, however.
- **Spelunking**:    Go deep enough underground and you might find something….
- **Woodcutting**:   Hardwood trees are more difficult to cut than soft wood.
                     You will need better tools for those.
- **Climbing**:      Build stairs and shelters around your base.
                     This will save you energy and protect you from extremes.
                     You can use sticks to build a ladder, or a pole to shimmy up,
                     to get to high places, or descend if you’re careful.
- **Environment**:   Not every step in crafting can be done at a work station.
                     Some things need to be fired, or soaked in water, etc.
- **Industry**:      Build ovens, kilns, furnaces the same as you would for real.
                     Start a fire with access to air, and a sealed chamber that gets heated up.
- **Fires**:         Blocks are hotter than slabs. Charcoal is hotter than wood.
                     Fires can be temporarily extinguished by punching while them holding sediment.
- **Charcoal**:      Make it as you would for real — make a wood fire sealed up to limit airflow.
- **Glassmaking**:   Sand and wood-ash can be made into green glass.
                     The ash must be soaked, dried, and roasted to make clear glass —
                     Glass can be melted onto iron trays to make panes for real windows!
- **Iron smelting**: This is hard. It needs plenty of charcoal,
                     and a space below the iron mixture for slag to drain out.

## Settings for Multiplayer
The variable `time_speed` defaults to `72`, and at this rate a player who logs on at 8:00 AM every day will get a change in season every 2.5 days.

Changing speed to `60` will make days last 24 minutes and a new season every real-world day, but he will see the seasons in reverse. At `time_speed` of `96`, days last only 15 minutes, but the player might see spring (year 1) on day 1, summer (year 2) on day 2, etc.

If you're compiling your own Luanti, it may be useful to edit src/server/luaentity_sao.cpp to remove lines 367-370, removing the code from `actionstream << puncher->getDescription` through `") punched "` on down to ` << std::endl;` as that code will result in a great deal of unwanted log messages caused by animals attacking each other.

The utilities folder contains a *nix startup script, named startexile.sh. Edit the file to customize the paths, and run it with "./startexile.sh" and "./startexile.sh close" to shut the server down.

## Mods for Multiplayer
- [Wield3d](https://github.com/stujones11/wield3d) is recommended.
- [Visual Harm 1ndicators](https://codeberg.org/Mantar/vis_harm_1nd) will add hp bars over the heads of mobs and players
- [Unicode Signs](https://content.minetest.net/packages/cora/ucsigns/) allows players to craft signs from logs
- [Dynamic Input Held Eating](https://content.minetest.net/packages/TPH/tph_eating/) alters eating to require holding the button down
- [Hypertrace](https://codeberg.org/Mantar/hypertrace) was used in debugging and developing the tutorial

v0.4.0 renamed the minimal mod to exile_game to avoid name collision with other games. Older mods that have not been updated to work with v0.4.0 may still depend on "minimal." If you need to, the utilities/ folder contains a minimal mod which
can be installed to satisfy the dependency.

## Development

Voluntary Exile is open-source software and is currently in an early stage of independent development.

The project retains the source history of upstream Exile and maintains independent mirrors of its Git submodules.

Upstream Exile is technically in Alpha. Its developers have taken care to maintain compatibility with existing worlds between releases. Voluntary Exile does not yet guarantee compatibility with existing Exile worlds or between its own development revisions.

Worlds from Exile versions prior to v0.4.0 require scanning to import them. This can be done with an external library such as lua-sql, or on the fly by activating LBMs. See the instructions included in the game.

Project repositories:

- [Voluntary Exile — GitHub](https://github.com/Voxel-World-Development/voluntary-exile)
- [Upstream Exile — Codeberg](https://codeberg.org/Mantar/Exile)

Issues specific to Voluntary Exile should be reported to its GitHub repository. Issues specific to upstream Exile should be reported to its Codeberg repository.

## Credits

Exile was originally created by Dokimi, and is now developed by the Exile Team.

Gratitude is due to all those whose mods have been adapted for use in Exile (see the `mods/` directories for details).

Thanks also to all who have given feedback, fixes, etc.

The original authorship and contributions are preserved in the inherited Git history, copyright notices and attribution records.

See the [upstream Exile repository](https://codeberg.org/Mantar/Exile) for the original project and its contributors.

Voluntary Exile is independently developed and maintained by Voxel World Development.

## Licensing

Voluntary Exile inherits its licensing from upstream Exile.

The main project is distributed under the GNU General Public License, version 3. See [LICENSE.txt](LICENSE.txt).

Individual components, bundled dependencies and media assets may be subject to separate licenses. Their respective copyright notices, licensing declarations and attribution requirements remain applicable.

All inherited copyright notices, license files and attribution records are to be preserved.

Voluntary Exile's development will respect the licensing requirements of upstream Exile and of any additional software or assets incorporated into the project.
