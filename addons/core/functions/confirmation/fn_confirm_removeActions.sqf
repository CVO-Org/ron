#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Removes the "Accept RON" / "Decline RON" actions, if there are any.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call ron_core_fnc_confirm_removeActions
*
* Public: No
*/

private _unit = missionNamespace getVariable [QGVAR(confirmActionsUnit), objNull];
{ _unit removeAction _x } forEach (missionNamespace getVariable [QGVAR(confirmActions), []]);

GVAR(confirmActions) = [];
GVAR(confirmActionsUnit) = objNull;
