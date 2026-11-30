# RemainOverNight

[![Steam Subscriptions](https://img.shields.io/steam/subscriptions/3438988923?style=for-the-badge&logo=steam&label=Steam%20Workshop&color=%23690000)](https://steamcommunity.com/sharedfiles/filedetails/?id=3438988923) [![Discord Invite](https://img.shields.io/discord/1422294842897203200?label=Discord&logo=discord&logoColor=white&style=for-the-badge&color=darkgreen "Join Andx & Zorns Mods Discord")](https://discord.gg/ag4v6kxYAa)

Let your group skip the night (or the day) on their own, with no Zeus needed. The group leader starts a Remain Over Night (RON), the screen fades to the passing hours on a watch, and the group wakes up at sunrise.

The night isn't always quiet: an enemy patrol may walk past the camp and the watch post wakes everybody up early.

Inspired by the RON scenes of the S.O.G. Prairie Fire campaign.

## How to Use
As group leader:
- Double-click your watch in the inventory, or
- with ACE3, use the ACE Self-Interaction Menu: **Attempt to Remain Over Night**.

You need a watch in the watch slot for the inventory option.

With the addon option **Group Confirmation**, the other players of the group are asked first and accept or decline in their action menu. The RON only starts when all of them accept.

## Conditions
The option is only shown to the group leader, and only in the time window of the chosen mode:
- **Night to Sunrise** (default): between sunset and one hour before sunrise. Skips to sunrise.
- **Day to Sunset**: between sunrise and one hour before sunset. Skips to sunset.
- **Custom**: at any time. Skips to a time the mission sets.

When you start it, RON only begins if all of these are true (the distances and times are defaults, all of them are addon options):
- All players are within 25 m of the group leader. Dead players, Zeus and players in areas the mission excludes, such as the base, don't count. An addon option limits this to the leader's own group: then only that group sees the watch, and the others only notice that time has passed.
- No enemies within 150 m, including vehicle crews.
- No village or town within 300 m.
- No player has been shot at in the last 3 minutes.
- The group didn't RON in the last hour (the cooldown can also be turned off).
- The group wasn't interrupted in the last 5 minutes.

If a condition isn't met, a chat message tells you which one.

## Interruptions
- The more enemy groups are within 1000 m, and the closer and bigger they are, the higher the chance of an interruption: between 5% and 75%.
- When interrupted, the night is cut short, the watch post wakes everybody and you get control right away. Then one of these happens:
  - **Patrol**: 3 to 10 enemies spawn 150 to 350 m away and walk past the camp.
  - **False alarm**: nobody is there.
  - **Probing attack**: the enemies move on the camp, ready for combat.
- The patrol is made of the same unit types as the enemies in your mission: the enemy infantry near the camp, else anywhere on the map. Without any, the classnames from the addon options are used (S.O.G. Viet Cong by default, vanilla soldiers without S.O.G.).
- The enemy sides, group size, chances, the weights of the three types and where the units come from are addon options.

## The Watch
- **Watch** (default): a close-up of the watch you wear, with the hands running through the night. Works without any DLC. The S.O.G. Prairie Fire, CSLA Iron Curtain and Global Mobilization watches are shown as themselves, any other watch as the vanilla one.
- **Digital watch**: the time as text on screen.
- **None**: only a fade to black and back.

The watch close-up blocks player input while it is shown. With the digital watch or none, players can still move and act during the RON, so stay together.

Other mods and missions can add a close-up for their own watches, see [CfgWatches.hpp](addons/core/CfgWatches.hpp).

## Requirements
- [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997)
- Optional: [ACE3](https://steamcommunity.com/sharedfiles/filedetails/?id=463939057) for the ACE Self-Interaction option.
- Optional: [ZEN - Zeus Enhanced](https://steamcommunity.com/sharedfiles/filedetails/?id=1779063631) for the Zeus modules.

The mod has to be loaded on the server and on all clients. All settings are under **Addon Options → Remain Over Night**.

## For Mission Makers And Zeus

### Area modules (Eden)
Under **Systems → Modules → Remain Over Night**. Each module has an area (ellipse or rectangle) that you set in its attributes.

| Module | Effect |
|---|---|
| RON Allowed Area | Once at least one is placed, a RON can only be started inside one of them. |
| RON Forbidden Area | A RON can never be started inside it, also when it lies within an allowed area. |
| RON Ignore Players Area | Players inside don't need to be near the leader, e.g. at the base or a respawn point. |

Without any allowed area, a RON can be started anywhere outside the forbidden areas.

The modules fill public arrays of [area arrays](https://community.bistudio.com/wiki/inArea) `[center, a, b, angle, isRectangle]`, which scripts can also change:
`ron_areas_allowed`, `ron_areas_forbidden`, `ron_areas_ignorePlayers`

```sqf
// allow RON in a 300 m circle around the marker "ronSpot" - on the server
private _areas = missionNamespace getVariable ["ron_areas_allowed", []];
_areas pushBack [getMarkerPos "ronSpot", 300, 300, 0, false];
missionNamespace setVariable ["ron_areas_allowed", _areas, true];
```

### Mission settings module (Eden)
**RON Mission Settings**, in the same module category, holds the RON settings of this mission as module attributes - one per CBA setting, with the same names.

- Every value set in the module replaces the CBA setting for this mission, also a server-forced one, so the mission behaves the same on every server.
- Left on "CBA setting" (yes/no and lists) or empty (numbers and texts), the CBA setting applies. A mission can override only some values.
- Only one per mission: Eden warns when a second one is placed, and at mission start only the first one is used (the RPT says so).
- Nothing is written into CBA or the server profile. Changing a setting in Addon Options during the mission still works for every value the module leaves to CBA.

CBA's own **Addon Options → Mission** tab in Eden does the same for all CBA settings of all mods; the module keeps RON's settings next to the other RON modules and travels with the module when it is copied into another mission.

Scripts read a setting the same way: `["ron_core_set_condition_playerDistance"] call ron_core_fnc_getSetting`.

### Zeus modules (ZEN)
With [ZEN - Zeus Enhanced](https://steamcommunity.com/sharedfiles/filedetails/?id=1779063631) loaded, Zeus gets these modules in the category **Remain Over Night**:

| Module | Effect |
|---|---|
| Block / Allow RON | toggles `ron_api_block` |
| RON Interruptions | by chance (addon options), always or never - sets `ron_api_interruption_overwrite` |
| RON Custom Target Time | the time a RON skips to in the "Custom" mode - sets `ron_api_custom_targetTime` |
| RON Area | adds an allowed, forbidden or ignore-players circle at the module position, or removes all RON areas |

### Exclude areas from the "all players nearby" check
Useful for the base, a respawn area or similar. The "RON Ignore Players Area" module does the same with an area instead of a marker and a radius.

```sqf
missionNamespace setVariable [
    "ron_api_blacklist_playerDistance",
    createHashMapFromArray [
        // [markerName as String, radius of blacklist]
        ["ourHomebaseMarkerName", 500],
        ["ourRespawnAreaMarkerName", 1000]
    ],
    true
];
```

### Force or prevent an interruption
```sqf
missionNamespace setVariable [
    "ron_api_interruption_overwrite",
    true, // boolean - true: force interruption - false: force no interruption
    true
];
```

### Block RON
```sqf
missionNamespace setVariable [
    "ron_api_block",
    true, // type or value does not matter
    true
];
```
```sqf
missionNamespace setVariable [
    "ron_api_block",
    nil, // nil'ing the var on every client will remove the block
    true
];
```

### Custom mode: target time
The time a RON skips to in the Custom mode.
```sqf
missionNamespace setVariable [
    "ron_api_custom_targetTime",
    6.5, // number - 0..24 - reference: https://community.bistudio.com/wiki/dayTime
    true
];
```

### Events
The server raises these CBA events on every machine (`CBA_fnc_globalEvent`), so missions and other mods can react to a RON:

| Event | Arguments | When |
|---|---|---|
| `ron_started` | requester `<OBJECT>`, mode `<STRING>` ("NIGHT", "DAY" or "CUSTOM") | the RON begins |
| `ron_interrupted` | requester `<OBJECT>`, patrol `<GROUP>` (grpNull when none spawned), type `<STRING>` ("PATROL", "ALARM" or "ATTACK") | the RON got interrupted, right after the patrol spawned |
| `ron_finished` | requester `<OBJECT>`, interrupted `<BOOL>` | the transition is over and a new RON can be started |

```sqf
// e.g. in initPlayerLocal.sqf: rested after a quiet night
["ron_finished", {
    params ["_requester", "_interrupted"];
    if (!_interrupted) then { player setFatigue 0 };
}] call CBA_fnc_addEventHandler;
```

## Found an Issue?
Please report it on [GitHub Issues](https://github.com/CVO-Org/ron/issues). Attach your RPT file and describe step by step how to make the problem happen again.

## Contribute
Pull requests are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Credits
- Skippie
- OverlordZorn

## Links
- [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3438988923)
- [Releases](https://github.com/CVO-Org/ron/releases)
- [Discord](https://discord.gg/ag4v6kxYAa)
