/*
* Author: Zorn
* Suite: enemy detection (fn_nearbyUnits), used by the conditions and the interruption chance (#28).
*
* Return Value:
* Tests <ARRAY>
*
* Public: No
*/

[
    ["Finds the given sides only", {
        params ["_ctx"];
        private _east = ["O_Soldier_F", east, 60, 0] call autotest_helper_fnc_spawnUnit;
        private _west = ["B_Soldier_F", west, 60, 180] call autotest_helper_fnc_spawnUnit;

        private _found = [getPos player, [east], 150] call ron_core_fnc_nearbyUnits;
        ["east soldier found", _east in _found, _found] call autotest_fnc_check;
        ["west soldier not found", !(_west in _found), _found] call autotest_fnc_check;

        private _both = [getPos player, [east, west], 150] call ron_core_fnc_nearbyUnits;
        ["both with both sides", _east in _both && { _west in _both }, _both] call autotest_fnc_check;

        ["no sides, no units", [getPos player, [], 150] call ron_core_fnc_nearbyUnits, []] call autotest_fnc_checkEqual;

        deleteVehicle _east;
        deleteVehicle _west;
    }],

    ["Side of the group, not of the class", {
        params ["_ctx"];
        // a NATO soldier in an east group counts as east
        private _unit = ["B_Soldier_F", east, 60] call autotest_helper_fnc_spawnUnit;
        ["group is east", side group _unit, east] call autotest_fnc_checkEqual;
        private _found = [getPos player, [east], 150] call ron_core_fnc_nearbyUnits;
        ["found as east", _unit in _found, _found] call autotest_fnc_check;
        deleteVehicle _unit;
    }],

    ["Vehicle crews are found", {
        params ["_ctx"];
        private _vehicle = createVehicle ["O_MRAP_02_hmg_F", player getPos [90, 90], [], 0, "CAN_COLLIDE"];
        createVehicleCrew _vehicle;
        private _crew = crew _vehicle;
        private _found = [getPos player, [east], 150] call ron_core_fnc_nearbyUnits;
        ["the whole crew is found", _crew isNotEqualTo [] && { _crew findIf { !(_x in _found) } == -1 }, [_crew, _found]] call autotest_fnc_check;
        { deleteVehicle _x } forEach _crew;
        deleteVehicle _vehicle;
    }],

    ["Dead and distant units are ignored", {
        params ["_ctx"];
        private _dead = ["O_Soldier_F", east, 60] call autotest_helper_fnc_spawnUnit;
        private _far = ["O_Soldier_F", east, 300, 90] call autotest_helper_fnc_spawnUnit;
        _dead setDamage 1;
        uiSleep 0.5;

        private _found = [getPos player, [east], 150] call ron_core_fnc_nearbyUnits;
        ["dead soldier not found", !(_dead in _found), _found] call autotest_fnc_check;
        ["soldier at 300 m not found within 150 m", !(_far in _found), _found] call autotest_fnc_check;
        ["but within 400 m", _far in ([getPos player, [east], 400] call ron_core_fnc_nearbyUnits)] call autotest_fnc_check;

        deleteVehicle _dead;
        deleteVehicle _far;
    }]
]
