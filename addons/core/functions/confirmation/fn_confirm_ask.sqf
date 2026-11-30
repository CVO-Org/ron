#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Runs on a group member's client: the leader asks to remain over night.
* Adds "Accept RON" and "Decline RON" to the action menu until the player answers or the time is up.
*
* Arguments:
* 0: Leader <OBJECT>
* 1: Time to answer in seconds <NUMBER>
*
* Return Value:
* None
*
* Example:
* [leader player, 20] call ron_core_fnc_confirm_ask
*
* Public: No
*/

if !(hasInterface) exitWith {};

params ["_leader", "_timeout"];

call FUNC(confirm_removeActions); // an older question that is still open

systemChat format [LLSTRING(msg_confirmAsk), name _leader];

private _answer = {
    params ["_target", "_caller", "_actionId", "_arguments"];
    _arguments params ["_leader", "_accepted"];
    [QGVAR(EH_confirmAnswer), [player, _accepted], _leader] call CBA_fnc_targetEvent;
    call FUNC(confirm_removeActions);
};

GVAR(confirmActions) = [
    player addAction [format ["<t color='#9be38f'>%1</t>", LLSTRING(action_confirmAccept)], _answer, [_leader, true],  10, true, true],
    player addAction [format ["<t color='#e38f8f'>%1</t>", LLSTRING(action_confirmDecline)], _answer, [_leader, false], 10, true, true]
];
GVAR(confirmActionsUnit) = player;

[FUNC(confirm_removeActions), [], _timeout] call CBA_fnc_waitAndExecute;
