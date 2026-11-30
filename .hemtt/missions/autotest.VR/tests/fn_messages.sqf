/*
* Author: Zorn
* Suite: chat message variants (fn_randomMessage, #63).
*
* Return Value:
* Tests <ARRAY>
*
* Public: No
*/

[
    ["Every variant has a text", {
        params ["_ctx"];
        ["msg_wakeUp"] call ron_core_fnc_randomMessage; // builds the lists
        private _lists = missionNamespace getVariable ["ron_core_messages", createHashMap];
        ["message lists", count _lists >= 14, count _lists] call autotest_fnc_check;

        private _missing = [];
        { { if !(isLocalized _x) then { _missing pushBack _x } } forEach _y } forEach _lists;
        ["all variants localized", _missing isEqualTo [], _missing] call autotest_fnc_check;
    }],

    ["Picks different variants", {
        params ["_ctx"];
        private _picked = [];
        for "_i" from 1 to 60 do { _picked pushBackUnique (["msg_wakeUp"] call ron_core_fnc_randomMessage) };
        private _list = (missionNamespace getVariable ["ron_core_messages", createHashMap]) getOrDefault ["msg_wakeUp", []];
        ["more than one variant in 60 picks", count _picked > 1, _picked] call autotest_fnc_check;
        ["only keys of the list", _picked findIf { !(_x in _list) } == -1, _picked] call autotest_fnc_check;
        ["a key localize can read", isLocalized (_picked select 0), _picked select 0] call autotest_fnc_check;
    }],

    ["Type messages and unknown names", {
        params ["_ctx"];
        {
            private _key = [format ["msg_interruptionType_%1", _x]] call ron_core_fnc_randomMessage;
            [format ["%1 has a message", _x], isLocalized _key, _key] call autotest_fnc_check;
        } forEach ["patrol", "alarm", "attack"];
        ["unknown name gives an empty key", ["msg_doesNotExist"] call ron_core_fnc_randomMessage, ""] call autotest_fnc_checkEqual;
    }]
]
