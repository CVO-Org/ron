#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Finds the unit types for an interruption patrol among the enemies that are actually in the mission:
* 1. AI infantry of the enemy sides near the position (outer radius setting) - the closest one decides the side
* 2. AI infantry of an enemy side anywhere on the map
* Duplicates are kept, so common unit types are picked more often.
* Returns no classes when there is no such unit - the caller falls back to the classname setting.
*
* Arguments:
* 0: Position <ARRAY>
* 1: Enemy sides <ARRAY>
*
* Return Value:
* [side, classnames] <ARRAY>
*
* Example:
* [getPos player, [east]] call ron_core_fnc_getPatrolUnits
*
* Public: No
*/

params ["_pos", "_sides"];

if (_sides isEqualTo []) exitWith { [east, []] };

// AI infantry on foot - crews, pilots and players don't make a believable patrol
private _isInfantry = { !isPlayer _x && { isNull objectParent _x } };

// 1. near the position
private _near = ([_pos, _sides, GETSET(interruption_enemy_outer_radius)] call FUNC(nearbyUnits)) select _isInfantry;
if (_near isNotEqualTo []) exitWith {
    private _closest = ([_near, [], { _x distance2D _pos }, "ASCEND"] call BIS_fnc_sortBy) select 0;
    private _side = side group _closest;
    [_side, (_near select { side group _x == _side }) apply { typeOf _x }]
};

// 2. anywhere on the map
private _all = allUnits select { alive _x && { side group _x in _sides } && _isInfantry };
if (_all isNotEqualTo []) exitWith {
    private _side = side group selectRandom _all;
    [_side, (_all select { side group _x == _side }) apply { typeOf _x }]
};

[selectRandom _sides, []]
