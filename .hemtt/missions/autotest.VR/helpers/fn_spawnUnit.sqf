/*
* Author: Zorn
* Test helper: spawns a unit of a class into a new group of a side, at a distance from the player.
* The unit doesn't move or shoot. Delete it with deleteVehicle; the group is deleted when empty.
*
* Arguments:
* 0: Class <STRING>
* 1: Side of the group <SIDE>
* 2: Distance from the player <NUMBER>
* 3: Direction from the player <NUMBER> (default: 0)
*
* Return Value:
* Unit <OBJECT>
*
* Example:
* ["O_Soldier_F", east, 50] call autotest_helper_fnc_spawnUnit;
*
* Public: No
*/

params ["_class", "_side", "_distance", ["_direction", 0]];

private _group = createGroup [_side, true];
private _unit = _group createUnit [_class, player getPos [_distance, _direction], [], 0, "CAN_COLLIDE"];
_unit disableAI "MOVE";
_unit disableAI "TARGET";
_unit disableAI "AUTOTARGET";
_unit
