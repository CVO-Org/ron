#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Returns the alive units of the given sides within a radius, including vehicle crews and static weapon gunners.
* The side is the side of the unit's group, not of its class, so units of any mod are found.
*
* Arguments:
* 0: Center <ARRAY> - position
* 1: Sides <ARRAY or SIDE> (default: [east])
* 2: Radius <NUMBER> (default: 100) - 2D distance
*
* Return Value:
* Units <ARRAY of OBJECTS>
*
* Example:
* [getPos player, [east], 150] call ron_core_fnc_nearbyUnits
*
* Public: No
*/

params [
    ["_pos", [], [[]], [2,3]],
    ["_sides", [east]],
    ["_distance", 100]
];

if !(_sides isEqualType []) then { _sides = [_sides] };
if (_sides isEqualTo []) exitWith { [] };

// area syntax: [center, a, b, angle, isRectangular] - alive only, including crew
([_pos, _distance, _distance, 0, false] nearEntities [["CAManBase"], false, true, true]) select { side group _x in _sides }
