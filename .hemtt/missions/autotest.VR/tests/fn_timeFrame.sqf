/*
* Author: Zorn
* Suite: when RON is available (fn_checkTimeFrame) and how far it skips (fn_getTimeToSkip), per mode.
* Restores the date, the mode setting and the API variables in its last test.
*
* Return Value:
* Tests <ARRAY>
*
* Public: No
*/

[
    ["Night to sunrise", {
        params ["_ctx"];
        _ctx set ["date", date];
        _ctx set ["mode", ron_core_set_timeFrame_Mode];
        ron_core_set_timeFrame_Mode = "NIGHT";

        date call BIS_fnc_sunriseSunsetTime params ["_sunrise", "_sunset"];
        _ctx set ["sun", [_sunrise, _sunset]];
        ["sunrise and sunset on this terrain", _sunrise > 1 && { _sunset > _sunrise }, [_sunrise, _sunset]] call autotest_fnc_check;

        [23] call autotest_helper_fnc_setTime;
        ["available at 23:00", call ron_core_fnc_checkTimeFrame] call autotest_fnc_check;

        private _skip = call ron_core_fnc_getTimeToSkip;
        private _arrival = (dayTime + _skip) mod 24;
        ["skips to sunrise", abs (_arrival - _sunrise) < 0.05, [_skip, _arrival, _sunrise]] call autotest_fnc_check;

        [12] call autotest_helper_fnc_setTime;
        ["not available at 12:00", !(call ron_core_fnc_checkTimeFrame)] call autotest_fnc_check;

        [_sunrise - 0.5] call autotest_helper_fnc_setTime;
        ["not available in the last hour before sunrise", !(call ron_core_fnc_checkTimeFrame), dayTime] call autotest_fnc_check;
    }],

    ["Day to sunset", {
        params ["_ctx"];
        (_ctx getOrDefault ["sun", [6, 18]]) params ["_sunrise", "_sunset"];
        ron_core_set_timeFrame_Mode = "DAY";

        [12] call autotest_helper_fnc_setTime;
        ["available at 12:00", call ron_core_fnc_checkTimeFrame] call autotest_fnc_check;

        private _skip = call ron_core_fnc_getTimeToSkip;
        ["skips to sunset", abs ((dayTime + _skip) - _sunset) < 0.05, [_skip, _sunset]] call autotest_fnc_check;

        [23] call autotest_helper_fnc_setTime;
        ["not available at 23:00", !(call ron_core_fnc_checkTimeFrame)] call autotest_fnc_check;

        [_sunset - 0.5] call autotest_helper_fnc_setTime;
        ["not available in the last hour before sunset", !(call ron_core_fnc_checkTimeFrame), dayTime] call autotest_fnc_check;
    }],

    ["Custom target time", {
        params ["_ctx"];
        ron_core_set_timeFrame_Mode = "CUSTOM";
        missionNamespace setVariable ["ron_API_custom_targetTime", 6.5];

        [23] call autotest_helper_fnc_setTime;
        ["available at any time", call ron_core_fnc_checkTimeFrame] call autotest_fnc_check;

        private _skip = call ron_core_fnc_getTimeToSkip;
        ["23:00 to 06:30 is 7.5 h", abs (_skip - 7.5) < 0.05, _skip] call autotest_fnc_check;
    }],

    ["Block API", {
        params ["_ctx"];
        ron_core_set_timeFrame_Mode = "CUSTOM";

        missionNamespace setVariable ["ron_API_block", true];
        ["blocked while ron_API_block is set", !(call ron_core_fnc_checkTimeFrame)] call autotest_fnc_check;

        missionNamespace setVariable ["ron_API_block", nil];
        ["available again without it", call ron_core_fnc_checkTimeFrame] call autotest_fnc_check;
    }],

    ["Restore", {
        params ["_ctx"];
        ron_core_set_timeFrame_Mode = _ctx getOrDefault ["mode", "NIGHT"];
        missionNamespace setVariable ["ron_API_custom_targetTime", nil];
        missionNamespace setVariable ["ron_API_block", nil];
        setDate (_ctx getOrDefault ["date", date]);
        ["mode restored", ron_core_set_timeFrame_Mode, _ctx getOrDefault ["mode", "NIGHT"]] call autotest_fnc_checkEqual;
    }]
]
