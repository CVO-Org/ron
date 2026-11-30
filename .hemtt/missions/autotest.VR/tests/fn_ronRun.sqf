/*
* Author: Zorn
* Suite: a whole RON from the request to the end, through the CBA events (#22), in the NONE display mode.
* - a quiet night: time skipped, everything reset afterwards
* - an interrupted night (false alarm): the players wake up right away (#27)
* Restores settings, API variables, flags and the date in its last test.
*
* Return Value:
* Tests <ARRAY>
*
* Public: No
*/

[
    ["Quiet night: start to end", {
        params ["_ctx"];
        _ctx set ["date", date];
        _ctx set ["settings", [ron_core_set_displayMode, ron_core_set_timeFrame_Mode, ron_core_set_interruption_weight_patrol, ron_core_set_interruption_weight_alarm, ron_core_set_interruption_weight_attack]];

        // the cooldown setting may be off in the local profile - the test needs it on
        [format ["cooldown setting in this profile: %1", ron_core_set_condition_didRonRecently]] call autotest_fnc_log;
        _ctx set ["cooldownSetting", ron_core_set_condition_didRonRecently];
        ron_core_set_condition_didRonRecently = true;

        ron_core_set_displayMode = "NONE";
        ron_core_set_timeFrame_Mode = "CUSTOM";
        missionNamespace setVariable ["ron_API_custom_targetTime", (dayTime + 4) mod 24];
        missionNamespace setVariable ["ron_api_interruption_overwrite", false];

        autotest_ron_events = [];
        private _ids = ["ron_started", "ron_interrupted", "ron_finished"] apply {
            [_x, compile format ["autotest_ron_events pushBack [%1, _this, diag_tickTime]", str _x]] call CBA_fnc_addEventHandler
        };
        _ctx set ["eventIds", _ids];

        private _startTime = dayTime;
        private _timeMultiplier = timeMultiplier;
        [player] call ron_core_fnc_ron_request;

        private _done = [{ autotest_ron_events findIf { _x select 0 == "ron_finished" } > -1 }, 70] call autotest_fnc_waitFor;
        ["finished within 70 s", _done] call autotest_fnc_check;

        private _names = autotest_ron_events apply { _x select 0 };
        ["events in order", _names, ["ron_started", "ron_finished"]] call autotest_fnc_checkEqual;
        if (_names isEqualTo ["ron_started", "ron_finished"]) then {
            ["ron_started: mode", (autotest_ron_events select 0 select 1) select 1, "CUSTOM"] call autotest_fnc_checkEqual;
            ["ron_finished: not interrupted", (autotest_ron_events select 1 select 1) select 1, false] call autotest_fnc_checkEqual;
        };

        private _skipped = (dayTime - _startTime + 24) mod 24;
        ["about 4 h passed", _skipped > 3 && { _skipped < 5 }, _skipped] call autotest_fnc_check;
        ["a new RON can be started", isNil "ron_core_RONinProgress"] call autotest_fnc_check;
        ["cooldown is active", missionNamespace getVariable ["ron_condition_didRONRecently", false]] call autotest_fnc_check;

        private _restored = [{ timeMultiplier == (_this select 0) }, 30, [_timeMultiplier]] call autotest_fnc_waitFor;
        ["time multiplier restored", _restored, [timeMultiplier, _timeMultiplier]] call autotest_fnc_check;

        missionNamespace setVariable ["ron_condition_didRONRecently", false, true];
    }, 150],

    ["Interrupted night: wake up right away (#27)", {
        params ["_ctx"];
        ron_core_set_displayMode = "NONE";
        ron_core_set_timeFrame_Mode = "CUSTOM";
        ron_core_set_interruption_weight_patrol = 0;
        ron_core_set_interruption_weight_alarm = 1;
        ron_core_set_interruption_weight_attack = 0;
        missionNamespace setVariable ["ron_API_custom_targetTime", (dayTime + 4) mod 24];
        missionNamespace setVariable ["ron_api_interruption_overwrite", true];

        autotest_ron_events = [];
        if (isNil { _ctx get "eventIds" }) exitWith { ["event handlers of the first test missing"] call autotest_fnc_skip };

        [player] call ron_core_fnc_ron_request;

        private _done = [{ autotest_ron_events findIf { _x select 0 == "ron_finished" } > -1 }, 70] call autotest_fnc_waitFor;
        ["finished within 70 s", _done] call autotest_fnc_check;

        private _interrupted = autotest_ron_events select { _x select 0 == "ron_interrupted" };
        private _finished = autotest_ron_events select { _x select 0 == "ron_finished" };
        ["ron_interrupted raised", count _interrupted, 1] call autotest_fnc_checkEqual;
        if (_interrupted isEqualTo [] || { _finished isEqualTo [] }) exitWith {};

        ["type is a false alarm", (_interrupted select 0 select 1) select 2, "ALARM"] call autotest_fnc_checkEqual;
        ["ron_finished: interrupted", (_finished select 0 select 1) select 1, true] call autotest_fnc_checkEqual;

        private _wakeUp = (_finished select 0 select 2) - (_interrupted select 0 select 2);
        ["over within 15 s of the interruption", _wakeUp < 15, _wakeUp] call autotest_fnc_check;
        ["blocked for 5 minutes after an interruption", missionNamespace getVariable ["ron_suppress_gotInterrupted", false]] call autotest_fnc_check;

        missionNamespace setVariable ["ron_suppress_gotInterrupted", false, true];
    }, 120],

    ["Restore", {
        params ["_ctx"];
        {
            [["ron_started", "ron_interrupted", "ron_finished"] select _forEachIndex, _x] call CBA_fnc_removeEventHandler;
        } forEach (_ctx getOrDefault ["eventIds", []]);

        (_ctx getOrDefault ["settings", ["DIGITAL", "NIGHT", 6, 3, 1]]) params ["_display", "_mode", "_patrol", "_alarm", "_attack"];
        ron_core_set_displayMode = _display;
        ron_core_set_timeFrame_Mode = _mode;
        ron_core_set_interruption_weight_patrol = _patrol;
        ron_core_set_interruption_weight_alarm = _alarm;
        ron_core_set_interruption_weight_attack = _attack;

        ron_core_set_condition_didRonRecently = _ctx getOrDefault ["cooldownSetting", true];
        missionNamespace setVariable ["ron_API_custom_targetTime", nil];
        missionNamespace setVariable ["ron_api_interruption_overwrite", nil];
        setDate (_ctx getOrDefault ["date", date]);
        autotest_ron_events = nil;

        ["display mode restored", ron_core_set_displayMode, _display] call autotest_fnc_checkEqual;
    }]
]
