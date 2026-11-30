#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Eden area modules: stores the module's area in the public list of its type, read by fn_canRON.
*
* - ron_areas_allowed:       once at least one exists, RON is only possible inside one of them
* - ron_areas_forbidden:     RON is never possible inside one of them, also within an allowed area
* - ron_areas_ignorePlayers: players inside don't count for the "all players nearby" check
*
* Each entry is an area array: [center, a, b, angle, isRectangle] (see inArea).
*
* Arguments:
* 0: Module logic <OBJECT>
* 1: Synced units <ARRAY> (unused)
* 2: Activated <BOOL>
*
* Return Value:
* None
*
* Example:
* - (called by the module)
*
* Public: No
*/

params [["_logic", objNull, [objNull]], ["_units", [], [[]]], ["_activated", true, [true]]];

if (!isServer || { !_activated } || { isNull _logic }) exitWith {};

private _variable = switch (typeOf _logic) do {
    case QPVAR(moduleAreaAllowed):       { QPVAR(areas_allowed) };
    case QPVAR(moduleAreaForbidden):     { QPVAR(areas_forbidden) };
    case QPVAR(moduleAreaIgnorePlayers): { QPVAR(areas_ignorePlayers) };
    default { "" };
};
if (_variable isEqualTo "") exitWith {};

(_logic getVariable ["objectArea", [200, 200, 0, false, -1]]) params ["_a", "_b", "", "_isRectangle"];

private _areas = missionNamespace getVariable [_variable, []];
_areas pushBack [getPosATL _logic, _a, _b, getDir _logic, _isRectangle];
missionNamespace setVariable [_variable, _areas, true];
