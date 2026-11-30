# RemainOverNight System

[![Steam Subscriptions](https://img.shields.io/steam/subscriptions/3438988923?style=for-the-badge&logo=steam&label=Steam%20Workshop&color=%23690000)](https://steamcommunity.com/sharedfiles/filedetails/?id=3438988923) [![Discord Invite](https://img.shields.io/discord/1422294842897203200?label=Discord&logo=discord&logoColor=white&style=for-the-badge&color=darkgreen "Join Andx & Zorns Mods Discord")](https://discord.gg/ag4v6kxYAa)


This mod provides the players with a system that allows them to initialises a Remain Over Night Time Skip themselves, no Zeus shenanigans needed.

It also supports "Interruptions", meaning the players RON attempt could be interrupted by an enemy patrol strolling by.

Its highly inspired by the RON scenes expierenced during the SOG:PF Campaign Missions.

Several Conditions are being checked when attempting to RON
**Inital Checks**
- Initiator needs to be Squadlead
- It needs to be night time between sunset and sunrise.
**Further Checks**
- All players need to be within a certain range to the Initiator
- Outside of Minimum Distance to nearby Enemies
- Outside of Minimum Distance to nearby Villages
- No player has been under fire (suppressed) for a certain amount of time


## Dependencies
### Mods
CBA_A3

## Supported Mods
ACE3
### Supported DLCs
SOG:Prarie Fire

## Server Requirements
This mods needs to be loaded on both, the server and all clients.

## Planned Features
- ~~Instead of all players needing to be near the Initiator, they only need to be near their squadleader.~~ Implemented: setting "Players to Check" - "Own group only"
- ~~Integration of Blacklisted Areas. Bascially means that, if the player is within a certain area (Position & Range), they will not be accounted for the proximity check. (For example, at spawn/base )~~ Implemented

## Maybe Features
- Predefined area's for RON Spots, meaning RON only possible at these locations



## Links
- [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3438988923)
- [Github](https://github.com/CVO-Org/vn-ron)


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

### How to blacklist area's from the "are all players nearby" check
The "RON Ignore Players Area" module does the same with an area instead of a marker and a radius.
useful for homebase / respawn area or similar.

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

### How to overwrite the Interruption Chance Check:
```sqf
missionNamespace setVariable [
    "ron_api_interruption_overwrite",
    true, // boolean - true: force interruption - false: force no interuption
    true
];
```

### How to block the RON Action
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
### Custom Mode: Target Time
Target time for the Custom RON Mode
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

