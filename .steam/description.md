<!-- Steam Workshop description, converted to BBCode on every full release.
     Edits on the Workshop page are overwritten - change this file instead. -->

# Support the Project
![Support the Project](https://i.imgur.com/3Qd4tiO.gif)

# [Join Our Discord!](https://discord.gg/ag4v6kxYAa)

# Found an Issue?
Please report it on GitHub: [github.com/CVO-Org/ron/issues](https://github.com/CVO-Org/ron/issues)
Attach your RPT file and describe step by step how to make the problem happen again. Without that, a bug is very hard to fix.

# RemainOverNight
Let your group skip the night (or the day) on their own, with no Zeus needed. The group leader starts a Remain Over Night (RON), the screen fades to the passing hours on a watch, and the group wakes up at sunrise.

The night isn't always quiet: an enemy patrol may walk past the camp and the watch post wakes everybody up early.

Inspired by the RON scenes of the S.O.G. Prairie Fire campaign.

# How to Use
As group leader:
- Double-click your watch in the inventory, or
- with ACE3, use the ACE Self-Interaction Menu: **Attempt to Remain Over Night**.

You need a watch in the watch slot for the inventory option.

With the addon option **Group Confirmation**, the other players of the group are asked first and accept or decline in their action menu. The RON only starts when all of them accept.

# Conditions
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

# Interruptions
- The more enemy groups are within 1000 m, and the closer and bigger they are, the higher the chance of an interruption: between 5% and 75%.
- When interrupted, the night is cut short, the watch post wakes everybody and you get control right away. Then one of these happens:
  - **Patrol**: 3 to 10 enemies spawn 150 to 350 m away and walk past the camp.
  - **False alarm**: nobody is there.
  - **Probing attack**: the enemies move on the camp, ready for combat.
- The patrol is made of the same unit types as the enemies in your mission: the enemy infantry near the camp, else anywhere on the map. Without any, the classnames from the addon options are used (S.O.G. Viet Cong by default, vanilla soldiers without S.O.G.).
- The enemy sides, group size, chances, the weights of the three types and where the units come from are addon options.

# The Watch
- **Watch** (default): a close-up of the watch you wear, with the hands running through the night. Works without any DLC. The S.O.G. Prairie Fire, CSLA Iron Curtain and Global Mobilization watches are shown as themselves, any other watch as the vanilla one.
- **Digital watch**: the time as text on screen.
- **None**: only a fade to black and back.

The watch close-up blocks player input while it is shown. With the digital watch or none, players can still move and act during the RON, so stay together.

# What you need
- [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997)
- Optional: [ACE3](https://steamcommunity.com/sharedfiles/filedetails/?id=463939057) for the ACE Self-Interaction option.
- Optional: [ZEN - Zeus Enhanced](https://steamcommunity.com/sharedfiles/filedetails/?id=1779063631) for the Zeus modules.

# For Server Admins
- The mod has to be loaded on the server and on all clients.
- All settings are under **Addon Options - Remain Over Night**.

# For Mission Makers and Zeus
Eden modules under **Systems → Modules → Remain Over Night**:
- **RON Allowed Area**: once placed, RON is only possible inside an allowed area
- **RON Forbidden Area**: RON is never possible inside
- **RON Ignore Players Area**: players inside, e.g. at the base, don't need to be near the leader
- **RON Mission Settings**: the RON settings of this mission in one place. Every value set there replaces the CBA setting, also a server-forced one.

Zeus modules with [ZEN - Zeus Enhanced](https://steamcommunity.com/sharedfiles/filedetails/?id=1779063631), category **Remain Over Night**: block or allow RON, set interruptions to always or never, set the target time of the Custom mode, and add RON areas live.

With a few lines of script you can also:
- exclude areas such as the base from the "all players nearby" check
- force or prevent an interruption
- block RON for a part of the mission
- set the target time of the Custom mode

[Scripting API on GitHub](https://github.com/CVO-Org/ron#for-mission-makers-and-zeus)

# Contribute
Pull requests are welcome: [Contributing](https://github.com/CVO-Org/ron/blob/main/CONTRIBUTING.md)

# Credits
- Skippie
- OverlordZorn

# Links
- [GitHub: RemainOverNight](https://github.com/CVO-Org/ron) and its [releases](https://github.com/CVO-Org/ron/releases)
