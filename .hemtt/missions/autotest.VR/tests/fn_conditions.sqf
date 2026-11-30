/*
* Author: Zorn
* Suite: the conditions checked when a RON is started (fn_canRON) at the player's position.
* Each test restores what it changed.
*
* Return Value:
* Tests <ARRAY>
*
* Public: No
*/

[
    ["Clear position passes", {
        params ["_ctx"];
        private _pos = getPos player;
        private _types = (["ron_core_set_interruption_location_types"] call ron_core_fnc_getSetting) splitString ", ";
        private _locations = nearestLocations [_pos, _types, ["ron_core_set_interruption_location_distance"] call ron_core_fnc_getSetting];
        if (_locations isNotEqualTo []) exitWith { ["a village is near the player on this terrain"] call autotest_fnc_skip };

        ["nothing in the way", [_pos] call ron_core_fnc_canRON] call autotest_fnc_check;
    }],

    ["Forbidden area blocks (#44)", {
        params ["_ctx"];
        private _old = missionNamespace getVariable ["ron_areas_forbidden", []];

        missionNamespace setVariable ["ron_areas_forbidden", [[getPos player, 50, 50, 0, false]]];
        ["refused inside a forbidden area", !([getPos player] call ron_core_fnc_canRON)] call autotest_fnc_check;

        missionNamespace setVariable ["ron_areas_forbidden", [[player getPos [1000, 0], 50, 50, 0, false]]];
        ["a forbidden area elsewhere doesn't matter", [getPos player] call ron_core_fnc_canRON] call autotest_fnc_check;

        missionNamespace setVariable ["ron_areas_forbidden", _old];
    }],

    ["Allowed areas (#44)", {
        params ["_ctx"];
        private _old = missionNamespace getVariable ["ron_areas_allowed", []];

        missionNamespace setVariable ["ron_areas_allowed", [[player getPos [1000, 0], 50, 50, 0, false]]];
        ["refused outside every allowed area", !([getPos player] call ron_core_fnc_canRON)] call autotest_fnc_check;

        missionNamespace setVariable ["ron_areas_allowed", [[player getPos [1000, 0], 50, 50, 0, false], [getPos player, 50, 50, 0, true]]];
        ["possible inside one of them", [getPos player] call ron_core_fnc_canRON] call autotest_fnc_check;

        private _oldForbidden = missionNamespace getVariable ["ron_areas_forbidden", []];
        missionNamespace setVariable ["ron_areas_forbidden", [[getPos player, 20, 20, 0, false]]];
        ["forbidden wins over allowed", !([getPos player] call ron_core_fnc_canRON)] call autotest_fnc_check;

        missionNamespace setVariable ["ron_areas_forbidden", _oldForbidden];
        missionNamespace setVariable ["ron_areas_allowed", _old];
    }],

    ["Enemies nearby block (#28)", {
        params ["_ctx"];
        private _unit = ["O_Soldier_F", east, 60] call autotest_helper_fnc_spawnUnit;
        ["refused with an enemy soldier at 60 m", !([getPos player] call ron_core_fnc_canRON)] call autotest_fnc_check;
        deleteVehicle _unit;

        private _vehicle = createVehicle ["O_MRAP_02_hmg_F", player getPos [90, 180], [], 0, "CAN_COLLIDE"];
        private _crew = createVehicleCrew _vehicle;
        ["vehicle has a crew", count crew _vehicle > 0, count crew _vehicle] call autotest_fnc_check;
        ["refused with an enemy vehicle crew at 90 m", !([getPos player] call ron_core_fnc_canRON)] call autotest_fnc_check;
        { deleteVehicle _x } forEach crew _vehicle;
        deleteVehicle _vehicle;

        uiSleep 0.5;
        ["possible again once they are gone", [getPos player] call ron_core_fnc_canRON] call autotest_fnc_check;
    }],

    ["State flags block", {
        params ["_ctx"];
        {
            _x params ["_variable", "_name"];
            missionNamespace setVariable [_variable, true];
            [format ["refused while %1", _name], !([getPos player] call ron_core_fnc_canRON)] call autotest_fnc_check;
            missionNamespace setVariable [_variable, false];
        } forEach [
            ["ron_condition_inContact", "a player was shot at recently (#25)"],
            ["ron_suppress_gotInterrupted", "the last RON got interrupted"],
            ["ron_condition_didRONRecently", "in the cooldown after a RON"]
        ];
        ["possible again with all flags cleared", [getPos player] call ron_core_fnc_canRON] call autotest_fnc_check;
    }],

    ["Legacy player blacklist is read (#38)", {
        params ["_ctx"];
        // the player himself is the only player: a blacklist around him leaves nobody to check - RON still possible
        createMarker ["autotest_ron_base", getPos player];
        missionNamespace setVariable ["vn_ron_blacklist_playerDistance", createHashMapFromArray [["autotest_ron_base", 100]]];
        ["possible with a legacy blacklist", [getPos player] call ron_core_fnc_canRON] call autotest_fnc_check;
        ["the mission's API hashmap is not changed", isNil "ron_api_blacklist_playerDistance"] call autotest_fnc_check;
        missionNamespace setVariable ["vn_ron_blacklist_playerDistance", nil];
        deleteMarker "autotest_ron_base";
    }]
]
