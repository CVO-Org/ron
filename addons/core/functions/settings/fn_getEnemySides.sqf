#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Returns the sides that count as enemy, from the three "Enemy Side" settings (module value or CBA setting).
*
* Arguments:
* None
*
* Return Value:
* Sides <ARRAY>
*
* Example:
* call ron_core_fnc_getEnemySides
*
* Public: No
*/

private _sides = [];
if (GETSET(interruption_enemy_side_east)) then { _sides pushBack east };
if (GETSET(interruption_enemy_side_west)) then { _sides pushBack west };
if (GETSET(interruption_enemy_side_guer)) then { _sides pushBack independent };
_sides
