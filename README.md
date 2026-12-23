![](media/banner-a8b75542eb.png)
![](media/badges-en-ec1c57158c.png)

Make the zone as hard or as forgiving as you like: sliders for hunger, thirst and stamina drain, stack sizes and weapon sway, all in one mod.

> **Still in active development.** These mods are new, so bugs can slip through. If something breaks, a comment saying what happened (with your UE4SS.log, see the [troubleshooting guide](https://github.com/SkillerDankOP/misery-mod-hub/blob/main/docs/troubleshooting.md)) helps most. Replies can take a little while, thanks for your patience.

## Features
- **Hunger, thirst and stamina drain**: each from 0% to 300% of the game's own rate, in 5% steps. 0% stops that need from draining; 50% halves it.
- **Stack size multiplier**: 1x to 10x the stack limit of items that already stack, such as ammo, scrap or ash. Items that never stack, such as weapons and clothes, stay single.
- **Weapon sway**: 0% to 200% of the sway of held items and aimed guns. 0% holds them still.
- **Live**: every change applies within a second, without reloading the save.
- **Nothing permanent**: set a slider back to 100% (or 1x), press Reset to defaults, or turn the mod off, and the game's own values come back. The values are never written into your save.

## Co-op
- **Hunger, thirst and stamina drain**: host and single-player only, for the host's own character. On a guest the mod leaves them alone, because the host's game runs the needs.
- **Stack size**: host and single-player only. The host's game decides how items stack, so on a guest the mod leaves stacks alone; the host's setting applies to everyone.
- **Weapon sway**: works for everyone, guests included, each with their own setting.
- Co-op is untested so far.

## Requirements
- [MISERY Mod Hub](https://steamcommunity.com/sharedfiles/filedetails/?id=3847015797): subscribe and run its installer once. Settings are under Settings, then Mods.

## Notes
- Stacks you already merged while the multiplier was high stay as they are when you lower it again; new items follow the new limit.
- The Hub warns you if Slower Needs, Bigger Stacks or No Sway is also on, since they change the same values.
- Item use speed is not included: the game ties eating and drinking to their animations and has no setting for it.
- Settings live in %LOCALAPPDATA%\MISERY\Saved\MiseryMods.settings.txt

## More Hub mods
- [Storage Overhaul: Sort, Deposit, Base Overview](https://steamcommunity.com/sharedfiles/filedetails/?id=3847015855)
- [UI Scale and Fonts](https://steamcommunity.com/sharedfiles/filedetails/?id=3847015899)
- [Placement Grid](https://steamcommunity.com/sharedfiles/filedetails/?id=3847015938)
- [Survival Info: Base Board, Alerts, Crops, Fuel](https://steamcommunity.com/sharedfiles/filedetails/?id=3847287835)
- [Map and Compass: Large Map, Mini-map, Markers](https://steamcommunity.com/sharedfiles/filedetails/?id=3847362725)
- [Chronicle: Run Journal and Survival Stats](https://steamcommunity.com/sharedfiles/filedetails/?id=3847981590)
- [Dev Tools: Inspector, Lua Console and Teleport for Modders](https://steamcommunity.com/sharedfiles/filedetails/?id=3853765158)
- [Quick Use Wheel: Food, Drinks and Meds on a Key](https://steamcommunity.com/sharedfiles/filedetails/?id=3853765178)
- [Zone Director: Distress Signals, Hunting Packs, Storm Fronts and Guarded Stashes](https://steamcommunity.com/sharedfiles/filedetails/?id=3853765212)
- [Ambience: Horror Sounds for Night, Storms, Bunkers and Emissions](https://steamcommunity.com/sharedfiles/filedetails/?id=3861469394)

## Source and issues
[github.com/SkillerDankOP/misery-survival-tuning](https://github.com/SkillerDankOP/misery-survival-tuning)

## Steam Workshop
[Survival Tuning: Needs Drain, Stack Size and Weapon Sway Sliders](https://steamcommunity.com/sharedfiles/filedetails/?id=3853765196)
