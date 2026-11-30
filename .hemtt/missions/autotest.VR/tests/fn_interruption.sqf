/*
* Author: Zorn
* Suite: interruption types (fn_interruption, #23), patrol spawn without S.O.G. (#42) and the
* interruption chance overwrite with its legacy fallback (fn_interrupt_chance, #38).
* Restores the weights and the API variables in its last test.
*
* Return Value:
* Tests <ARRAY>
*
* Public: No
*/

[
    ["False alarm spawns nothing", {
        params ["_ctx"];
        _ctx set ["weights", [ron_core_set_interruption_weight_patrol, ron_core_set_interruption_weight_alarm, ron_core_set_interruption_weight_attack]];

        ron_core_set_interruption_weight_patrol = 0;
        ron_core_set_interruption_weight_alarm = 1;
        ron_core_set_interruption_weight_attack = 0;

        ([player] call ron_core_fnc_interruption) params ["_group", "_type"];
        ["type", _type, "ALARM"] call autotest_fnc_checkEqual;
        ["no group", isNull _group] call autotest_fnc_check;
    }],

    ["Patrol walks past", {
        params ["_ctx"];
        ron_core_set_interruption_weight_patrol = 1;
        ron_core_set_interruption_weight_alarm = 0;
        ron_core_set_interruption_weight_attack = 0;

        ([player] call ron_core_fnc_interruption) params ["_group", "_type"];
        ["type", _type, "PATROL"] call autotest_fnc_checkEqual;
        ["group spawned", !isNull _group] call autotest_fnc_check;
        if (isNull _group) exitWith {};

        private _min = ["ron_core_set_interruption_enemy_size_min"] call ron_core_fnc_getSetting;
        private _max = ["ron_core_set_interruption_enemy_size_max"] call ron_core_fnc_getSetting;
        private _count = count units _group;
        ["size within the settings", _count >= _min && { _count <= _max }, [_count, _min, _max]] call autotest_fnc_check;
        ["side is an enemy side", side _group in (call ron_core_fnc_getEnemySides), side _group] call autotest_fnc_check;

        private _distance = (leader _group) distance2D player;
        ["spawned 150-350 m away", _distance > 140 && { _distance < 360 }, _distance] call autotest_fnc_check;
        ["walks past and away (2+ waypoints)", count waypoints _group >= 3, count waypoints _group] call autotest_fnc_check;

        { deleteVehicle _x } forEach units _group;
    }],

    ["Probing attack moves on the camp", {
        params ["_ctx"];
        ron_core_set_interruption_weight_patrol = 0;
        ron_core_set_interruption_weight_alarm = 0;
        ron_core_set_interruption_weight_attack = 1;

        ([player] call ron_core_fnc_interruption) params ["_group", "_type"];
        ["type", _type, "ATTACK"] call autotest_fnc_checkEqual;
        ["group spawned", !isNull _group] call autotest_fnc_check;
        if (isNull _group) exitWith {};

        ["search and destroy waypoint", waypointType [_group, 1], "SAD"] call autotest_fnc_checkEqual;
        private _distance = (waypointPosition [_group, 1]) distance2D player;
        ["waypoint at the camp", _distance < 35, _distance] call autotest_fnc_check;

        { deleteVehicle _x } forEach units _group;
    }],

    ["All weights 0 means patrol", {
        params ["_ctx"];
        ron_core_set_interruption_weight_patrol = 0;
        ron_core_set_interruption_weight_alarm = 0;
        ron_core_set_interruption_weight_attack = 0;

        ([player] call ron_core_fnc_interruption) params ["_group", "_type"];
        ["type", _type, "PATROL"] call autotest_fnc_checkEqual;
        if (!isNull _group) then { { deleteVehicle _x } forEach units _group };
    }],

    ["Overwrite API and legacy fallback (#38)", {
        params ["_ctx"];
        missionNamespace setVariable ["ron_api_interruption_overwrite", true];
        ["forced by ron_api_interruption_overwrite = true", [player] call ron_core_fnc_interrupt_chance, true] call autotest_fnc_checkEqual;

        missionNamespace setVariable ["ron_api_interruption_overwrite", false];
        ["prevented by ron_api_interruption_overwrite = false", [player] call ron_core_fnc_interrupt_chance, false] call autotest_fnc_checkEqual;

        missionNamespace setVariable ["ron_api_interruption_overwrite", nil];
        missionNamespace setVariable ["vn_ron_interruption_overwrite", true];
        ["legacy vn_ron_interruption_overwrite is read", [player] call ron_core_fnc_interrupt_chance, true] call autotest_fnc_checkEqual;

        missionNamespace setVariable ["ron_api_interruption_overwrite", false];
        ["the new variable wins over the legacy one", [player] call ron_core_fnc_interrupt_chance, false] call autotest_fnc_checkEqual;

        missionNamespace setVariable ["ron_api_interruption_overwrite", nil];
        missionNamespace setVariable ["vn_ron_interruption_overwrite", nil];
    }],

    ["Restore", {
        params ["_ctx"];
        (_ctx getOrDefault ["weights", [6, 3, 1]]) params ["_patrol", "_alarm", "_attack"];
        ron_core_set_interruption_weight_patrol = _patrol;
        ron_core_set_interruption_weight_alarm = _alarm;
        ron_core_set_interruption_weight_attack = _attack;
        ["weights restored", [ron_core_set_interruption_weight_patrol, ron_core_set_interruption_weight_alarm, ron_core_set_interruption_weight_attack], [_patrol, _alarm, _attack]] call autotest_fnc_checkEqual;
    }],

    ["Patrol units from enemies nearby (#59)", {
        params ["_ctx"];
        private _old = [ron_core_set_interruption_enemy_source, ron_core_set_interruption_weight_patrol, ron_core_set_interruption_weight_alarm, ron_core_set_interruption_weight_attack];
        ron_core_set_interruption_enemy_source = "AUTO";
        ron_core_set_interruption_weight_patrol = 1;
        ron_core_set_interruption_weight_alarm = 0;
        ron_core_set_interruption_weight_attack = 0;

        private _enemy = ["O_Soldier_TL_F", east, 500, 45] call autotest_helper_fnc_spawnUnit;
        ([player] call ron_core_fnc_interruption) params ["_group", "_type"];
        private _types = (units _group) apply { typeOf _x };
        ["patrol spawned", _types isNotEqualTo [], _types] call autotest_fnc_check;
        ["all of the nearby enemy's type", _types findIf { _x != "O_Soldier_TL_F" } == -1, _types] call autotest_fnc_check;
        ["side of the nearby enemy", side _group, east] call autotest_fnc_checkEqual;

        { deleteVehicle _x } forEach units _group;
        deleteVehicle _enemy;
        _old params ["_source", "_patrol", "_alarm", "_attack"];
        ron_core_set_interruption_enemy_source = _source;
        ron_core_set_interruption_weight_patrol = _patrol;
        ron_core_set_interruption_weight_alarm = _alarm;
        ron_core_set_interruption_weight_attack = _attack;
    }],

    ["Patrol units from enemies anywhere (#59)", {
        params ["_ctx"];
        private _old = [ron_core_set_interruption_enemy_source, ron_core_set_interruption_weight_patrol, ron_core_set_interruption_weight_alarm, ron_core_set_interruption_weight_attack];
        ron_core_set_interruption_enemy_source = "AUTO";
        ron_core_set_interruption_weight_patrol = 1;
        ron_core_set_interruption_weight_alarm = 0;
        ron_core_set_interruption_weight_attack = 0;

        private _enemy = ["O_Soldier_SL_F", east, 2500, 90] call autotest_helper_fnc_spawnUnit;
        ([player] call ron_core_fnc_interruption) params ["_group", "_type"];
        private _types = (units _group) apply { typeOf _x };
        ["all of the distant enemy's type", _types isNotEqualTo [] && { _types findIf { _x != "O_Soldier_SL_F" } == -1 }, _types] call autotest_fnc_check;

        { deleteVehicle _x } forEach units _group;
        deleteVehicle _enemy;
        _old params ["_source", "_patrol", "_alarm", "_attack"];
        ron_core_set_interruption_enemy_source = _source;
        ron_core_set_interruption_weight_patrol = _patrol;
        ron_core_set_interruption_weight_alarm = _alarm;
        ron_core_set_interruption_weight_attack = _attack;
    }],

    ["Patrol units from the classname setting (#59)", {
        params ["_ctx"];
        private _old = [ron_core_set_interruption_enemy_source, ron_core_set_interruption_weight_patrol, ron_core_set_interruption_weight_alarm, ron_core_set_interruption_weight_attack];
        ron_core_set_interruption_enemy_source = "SETTING";
        ron_core_set_interruption_weight_patrol = 1;
        ron_core_set_interruption_weight_alarm = 0;
        ron_core_set_interruption_weight_attack = 0;

        // an enemy nearby is ignored: the units come from the setting (or vanilla soldiers without S.O.G.)
        private _enemy = ["O_Soldier_TL_F", east, 500, 45] call autotest_helper_fnc_spawnUnit;
        ([player] call ron_core_fnc_interruption) params ["_group", "_type"];
        private _types = (units _group) apply { typeOf _x };
        private _setting = (["ron_core_set_interruption_enemy_classes"] call ron_core_fnc_getSetting) splitString ", ";
        private _allowed = (_setting select { isClass (configFile >> "CfgVehicles" >> _x) }) + ["O_Soldier_F", "O_Soldier_AR_F", "O_Soldier_GL_F", "O_medic_F"];
        ["patrol spawned", _types isNotEqualTo [], _types] call autotest_fnc_check;
        ["only units of the setting or the vanilla fallback", _types findIf { !(_x in _allowed) } == -1, _types] call autotest_fnc_check;

        { deleteVehicle _x } forEach units _group;
        deleteVehicle _enemy;
        _old params ["_source", "_patrol", "_alarm", "_attack"];
        ron_core_set_interruption_enemy_source = _source;
        ron_core_set_interruption_weight_patrol = _patrol;
        ron_core_set_interruption_weight_alarm = _alarm;
        ron_core_set_interruption_weight_attack = _attack;
    }]
]
