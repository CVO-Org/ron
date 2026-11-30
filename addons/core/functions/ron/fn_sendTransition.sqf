#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Sends a transition event (watch, fade, sound) to the players who take part in the RON:
* everyone, or only the requester's group when the player check setting is "Own group only".
*
* Arguments:
* 0: Event name <STRING>
* 1: Event arguments <ARRAY>
*
* Return Value:
* None
*
* Example:
* [QGVAR(EH_basic_fade), ["TOBLACK", 14]] call ron_core_fnc_sendTransition
*
* Public: No
*/

params ["_event", ["_args", []]];

private _targets = missionNamespace getVariable [QGVAR(transitionTargets), []];

if (_targets isEqualTo []) then {
    [_event, _args] call CBA_fnc_globalEvent;
} else {
    [_event, _args, _targets] call CBA_fnc_targetEvent;
};
