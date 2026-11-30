#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Returns the value of a setting: the value of the "RON Mission Settings" module when it sets one,
* else the CBA setting. Nothing is written into CBA or the profile.
* Use the GETSET(name) macro instead of reading the CBA setting variable (SET macro) directly.
*
* Arguments:
* 0: Setting variable name <STRING>, e.g. "ron_core_set_condition_playerDistance"
*
* Return Value:
* Value <ANY>
*
* Example:
* ["ron_core_set_condition_playerDistance"] call ron_core_fnc_getSetting
*
* Public: Yes
*/

params [["_name", "", [""]]];

// hashmap keys are case sensitive, setting variables are not
private _value = (missionNamespace getVariable [QPVAR(moduleSettings), createHashMap]) get toLower _name;

if (isNil "_value") then { missionNamespace getVariable _name } else { _value }
