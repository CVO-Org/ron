#include "..\..\script_component.hpp"

/*
* Author: Zorn
* global hint function for cba Events - localized on each client, so everyone reads their own language
*
* Arguments:
* 0: Stringtable key <STRING>
*
* Return Value:
* None
*
* Example:
* ["STR_ron_core_msg_wakeUp"] call ron_core_fnc_hint
*
* Public: No
*/

if !(hasInterface) exitWith {};

params [["_key", "", [""]]];

systemChat localize _key;
