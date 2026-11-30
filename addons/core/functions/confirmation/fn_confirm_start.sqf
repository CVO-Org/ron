#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Runs on the leader's client after the conditions passed: starts the RON right away, or first asks
* the other players of the group when "Group Confirmation" is enabled.
* The RON only starts when all of them accept in time - then the conditions are checked again.
*
* Arguments:
* 0: Leader <OBJECT>
*
* Return Value:
* None
*
* Example:
* [player] call ron_core_fnc_confirm_start
*
* Public: No
*/

params ["_leader"];

if !(GETSET(confirmation_enabled)) exitWith { [_leader] call FUNC(ron_request) };

private _members = (units group _leader) select { isPlayer _x && { alive _x } && { _x isNotEqualTo _leader } };
if (_members isEqualTo []) exitWith { [_leader] call FUNC(ron_request) };

if (!isNil QGVAR(confirmPending)) exitWith { systemChat LLSTRING(msg_confirmPending) };
GVAR(confirmPending) = true;
GVAR(confirmAnswers) = createHashMap;

private _timeout = GETSET(confirmation_time);
[QGVAR(EH_confirmAsk), [_leader, _timeout], _members] call CBA_fnc_targetEvent;
systemChat LLSTRING(msg_confirmAsking);

private _evaluate = {
    params ["_leader", "_members"];
    GVAR(confirmPending) = nil;

    private _declined = _members select { !(GVAR(confirmAnswers) getOrDefault [netId _x, false]) };
    if (_declined isNotEqualTo []) exitWith {
        systemChat format [LLSTRING(msg_confirmDeclined), _declined apply { name _x } joinString ", "];
    };

    // the group agreed - the situation may have changed while waiting
    if ([getPos _leader] call FUNC(canRON)) then { [_leader] call FUNC(ron_request) };
};

[
    { count GVAR(confirmAnswers) >= count (_this select 1) },
    _evaluate,
    [_leader, _members],
    _timeout,
    _evaluate
] call CBA_fnc_waitUntilAndExecute;
