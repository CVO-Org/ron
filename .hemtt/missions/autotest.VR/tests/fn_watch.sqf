/*
* Author: Zorn
* Suite: RON's watch screen (ron_RscDisplayWatch and one subclass per watch, ron_core_fnc_watch).
* The screen test writes "SHOT | <name>" lines: a watcher outside the game can capture the window then.
*
* Return Value:
* Tests <ARRAY>
*
* Public: No
*/

[
    ["Display classes in config", {
        params ["_ctx"];
        ["ron_RscDisplayWatch exists", isClass (configFile >> "ron_RscDisplayWatch")] call autotest_fnc_check;

        private _class = { ["getDisplayClass", [_this]] call ron_core_fnc_watch };
        ["no watch: the base screen", "" call _class, "ron_RscDisplayWatch"] call autotest_fnc_checkEqual;
        ["unknown item: the base screen", "ron_noSuchItem" call _class, "ron_RscDisplayWatch"] call autotest_fnc_checkEqual;
        ["vanilla ItemWatch: the base screen", "ItemWatch" call _class, "ron_RscDisplayWatch"] call autotest_fnc_checkEqual;
        if (isClass (configFile >> "CfgWeapons" >> "vn_b_item_watch")) then {
            ["S.O.G. watch: its own screen", "vn_b_item_watch" call _class, "ron_RscDisplayWatch_vn_b_item_watch"] call autotest_fnc_checkEqual;
        };
        if (isClass (configFile >> "CfgWeapons" >> "SPE_GER_ItemWatch")) then {
            ["Spearhead watch: the base screen (no moving hands)", "SPE_GER_ItemWatch" call _class, "ron_RscDisplayWatch"] call autotest_fnc_checkEqual;
        };

        // every watch screen inherits the base screen and sets a model
        {
            private _model = getText (_x >> "Objects" >> "Watch" >> "model");
            [format ["%1 has a model", configName _x], _model != "", _model] call autotest_fnc_check;
        } forEach ("(configName _x) find 'ron_RscDisplayWatch_' == 0" configClasses configFile);
    }],

    ["Watch screen per worn watch: face and hands", {
        params ["_ctx"];
        if !(hasInterface) exitWith { ["needs an interface"] call autotest_fnc_skip };

        private _oldDate = date;
        private _oldWatch = player getSlotItemName 610;

        private _items = [
            "ItemWatch", "vn_b_item_watch", "CSLA_Prim_enl", "US85_watch",
            "gm_watch_kosei_80", "gm_watch_kosei_80_gold", "gm_watch_kosei_80_slv", "gm_watch_kosei_80_blu",
            "gm_watch_kosei_80_red", "gm_watch_kosei_80_grn", "gm_watch_gub_f455_gm",
            "SPE_GER_ItemWatch", "SPE_US_ItemWatch"
        ] select { isClass (configFile >> "CfgWeapons" >> _x) };

        {
            private _item = _x;
            if (_oldWatch != "") then { player unlinkItem _oldWatch };
            player linkItem _item;

            setDate [2035, 6, 15, 10, 10];
            private _display = ["watch_display", [true]] call ron_core_fnc_watch;
            [format ["%1: screen open", _item], !isNull _display] call autotest_fnc_check;
            ["watch_fade", ["TOBLACK", "BACKGROUND", 0]] call ron_core_fnc_watch;

            private _ctrl = _display displayCtrl 1000;
            [format ["%1: %2 | %3 | scale %4", _item, ["getDisplayClass", [_item]] call ron_core_fnc_watch, ctrlModel _ctrl, ctrlModelScale _ctrl]] call autotest_fnc_log;

            {
                _x params ["_view", "_time"];
                setDate ([2035, 6, 15] + _time);
                uiSleep 3;
                [format ["SHOT | watch_%1_%2", _item, _view]] call autotest_fnc_log;
                uiSleep 1.5;
            } forEach [["1010", [10, 10]], ["0340", [3, 40]]];

            ["watch_display", [false]] call ron_core_fnc_watch;
            uiSleep 0.5;
            player unlinkItem _item;
        } forEach _items;

        if (_oldWatch != "") then { player linkItem _oldWatch };
        setDate _oldDate;
    }, 240],

    ["Watch screen: date windows on different dates", {
        params ["_ctx"];
        if !(hasInterface) exitWith { ["needs an interface"] call autotest_fnc_skip };

        private _oldDate = date;
        private _oldWatch = player getSlotItemName 610;

        // the watches with a date window
        private _items = ["ItemWatch", "vn_b_item_watch", "gm_watch_kosei_80", "gm_watch_gub_f455_gm"] select { isClass (configFile >> "CfgWeapons" >> _x) };
        // weekday / day / month all differ: WED 3 Jan, WED 24 Jul, MON 31 Dec
        private _dates = [["20350103", [2035, 1, 3, 10, 10]], ["19680724", [1968, 7, 24, 10, 10]], ["20351231", [2035, 12, 31, 10, 10]]];

        {
            private _item = _x;
            if (_oldWatch != "") then { player unlinkItem _oldWatch };
            player linkItem _item;
            {
                _x params ["_label", "_date"];
                // set before opening, and again while open: either may be what the window reads
                setDate _date;
                private _display = ["watch_display", [true]] call ron_core_fnc_watch;
                ["watch_fade", ["TOBLACK", "BACKGROUND", 0]] call ron_core_fnc_watch;
                setDate _date;
                uiSleep 3;
                [format ["date now: %1", date]] call autotest_fnc_log;
                [format ["SHOT | date_%1_%2", _item, _label]] call autotest_fnc_log;
                uiSleep 1.5;
                ["watch_display", [false]] call ron_core_fnc_watch;
                uiSleep 0.5;
            } forEach _dates;
            player unlinkItem _item;
        } forEach _items;

        ["watches shown", _items isNotEqualTo [], count _items] call autotest_fnc_check;
        if (_oldWatch != "") then { player linkItem _oldWatch };
        setDate _oldDate;
    }, 180],

    ["A whole RON in WATCH mode shows and closes the watch screen", {
        params ["_ctx"];
        if !(hasInterface) exitWith { ["needs an interface"] call autotest_fnc_skip };

        private _oldDate = date;
        private _settings = [ron_core_set_displayMode, ron_core_set_timeFrame_Mode, ron_core_set_condition_didRonRecently];
        ron_core_set_displayMode = "WATCH";
        ron_core_set_timeFrame_Mode = "CUSTOM";
        ron_core_set_condition_didRonRecently = true;
        missionNamespace setVariable ["ron_API_custom_targetTime", (dayTime + 4) mod 24];
        missionNamespace setVariable ["ron_api_interruption_overwrite", false];

        autotest_ron_finished = false;
        private _id = ["ron_finished", { autotest_ron_finished = true }] call CBA_fnc_addEventHandler;

        [player] call ron_core_fnc_ron_request;

        private _opened = [{ !isNull (uiNamespace getVariable ["ron_core_watchDisplay", displayNull]) }, 10] call autotest_fnc_waitFor;
        ["watch screen opened", _opened] call autotest_fnc_check;
        if (_opened) then {
            private _display = uiNamespace getVariable ["ron_core_watchDisplay", displayNull];
            private _expected = ["getDisplayClass", [player getSlotItemName 610]] call ron_core_fnc_watch;
            private _model = getText (configFile >> _expected >> "Objects" >> "Watch" >> "model");
            ["the worn watch's model", toLowerANSI ctrlModel (_display displayCtrl 1000), toLowerANSI (_model select [1])] call autotest_fnc_checkEqual;
        };

        private _done = [{ autotest_ron_finished }, 70] call autotest_fnc_waitFor;
        ["RON finished within 70 s", _done] call autotest_fnc_check;
        ["watch screen closed by the end", isNull (uiNamespace getVariable ["ron_core_watchDisplay", displayNull])] call autotest_fnc_check;

        ["ron_finished", _id] call CBA_fnc_removeEventHandler;
        _settings params ["_display", "_mode", "_cooldown"];
        ron_core_set_displayMode = _display;
        ron_core_set_timeFrame_Mode = _mode;
        ron_core_set_condition_didRonRecently = _cooldown;
        missionNamespace setVariable ["ron_API_custom_targetTime", nil];
        missionNamespace setVariable ["ron_api_interruption_overwrite", nil];
        missionNamespace setVariable ["ron_condition_didRONRecently", false, true];
        setDate _oldDate;
    }, 120]
]
