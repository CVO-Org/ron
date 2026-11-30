#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Watch transition on the client: the watch screen (fn_watch) of the watch the player wears.
*
* Arguments:
* 0: Mode, see fn_watch <STRING>
* 1: Arguments <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["watch_display", [true]] call ron_core_fnc_watch_client;
*
* Public: No
*/

if !(hasInterface) exitWith {};

params [ "_mode", "_args" ];

[_mode, _args] call FUNC(watch);
