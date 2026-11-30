
/*
here, you put in your CBA Settings so they are available in the editor!

https://github.com/CBATeam/CBA_A3/wiki/CBA-Settings-System#create-a-custom-setting-for-mission-or-mod

MACROS Used:
SETLSTRING(test) -> [LSTRING(set_test), LSTRING(set_test_desc)] -> STR_prefix_component_set_test // STR_prefix_component_set_test_desc


SET(test) -> ADDON_set_test
QSET(test) -> "ADDON_set_test"
*/

[
    QSET(interruption_enabled),                //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "CHECKBOX",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(enable),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    true,                                    //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {},                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;


[
    QSET(interruption_chance_min),                //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "SLIDER",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(interruption_chance_min),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],
                                            //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    [0, 1, 0.05, 1, true],                    //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {},                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;


[
    QSET(interruption_chance_max),                //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "SLIDER",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(interruption_chance_max),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    [0, 1, 0.75, 1, true],                    //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {},                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;


[
    QSET(interruption_enemy_outer_radius),                //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "SLIDER",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(interruption_enemy_outer_radius),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    [500, 3500, 1000, 0],                    //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {},                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;



PVAR(interruption_enemy_sides) = [];
[
    QSET(interruption_enemy_side_east),        //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "CHECKBOX",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(interruption_enemy_side_east),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    true,                                    //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {
        if (_this) then {
            PVAR(interruption_enemy_sides) pushBackUnique east;
        } else {
            PVAR(interruption_enemy_sides) = PVAR(interruption_enemy_sides) - [east];
        };
    },                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;


[
    QSET(interruption_enemy_side_west),        //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "CHECKBOX",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(interruption_enemy_side_west),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    false,                                    //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {
        if (_this) then {
            PVAR(interruption_enemy_sides) pushBackUnique west;
        } else {
            PVAR(interruption_enemy_sides) = PVAR(interruption_enemy_sides) - [west];
        };
    },                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;


[
    QSET(interruption_enemy_side_guer),        //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "CHECKBOX",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(interruption_enemy_side_guer),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    false,                                    //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {
        if (_this) then {
            PVAR(interruption_enemy_sides) pushBackUnique independent;
        } else {
            PVAR(interruption_enemy_sides) = PVAR(interruption_enemy_sides) - [independent];
        };
    },                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;




PVAR(interruption_enemy_size) = [3, 10];
[
    QSET(interruption_enemy_size_min),        //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "SLIDER",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(interruption_enemy_size_min),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    [1, 10, 3, 0],                        //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {
        PVAR(interruption_enemy_size) set [0,_this];
    },                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;


[
    QSET(interruption_enemy_size_max),        //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "SLIDER",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(interruption_enemy_size_max),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    [2, 24, 10, 0],                        //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {
        PVAR(interruption_enemy_size) set [1,_this];
    },                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;


// Where the patrol's unit types come from: the enemies in the mission, or the classname setting (fn_getPatrolUnits)
[
    QSET(interruption_enemy_source),
    "LIST",
    SETLSTRING(interruption_enemy_source),
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],
    [["AUTO", "SETTING"], [LSTRING(set_interruption_enemy_source_auto), LSTRING(set_interruption_enemy_source_setting)], 0],
    1,
    {},
    false
] call CBA_fnc_addSetting;

// Interruption types - the weights decide how often each type happens (fn_interruption)
[
    QSET(interruption_weight_patrol),
    "SLIDER",
    SETLSTRING(interruption_weight_patrol),
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],
    [0, 10, 6, 0],
    1,
    {},
    false
] call CBA_fnc_addSetting;

[
    QSET(interruption_weight_alarm),
    "SLIDER",
    SETLSTRING(interruption_weight_alarm),
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],
    [0, 10, 3, 0],
    1,
    {},
    false
] call CBA_fnc_addSetting;

[
    QSET(interruption_weight_attack),
    "SLIDER",
    SETLSTRING(interruption_weight_attack),
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],
    [0, 10, 1, 0],
    1,
    {},
    false
] call CBA_fnc_addSetting;

[
    QSET(interruption_enemy_classes),        //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "EDITBOX",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(interruption_enemy_classes),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_4Interruption)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    "vn_o_men_vc_local_03, vn_o_men_vc_local_14, vn_o_men_vc_local_09, vn_o_men_vc_local_11, vn_o_men_vc_local_07",
                                            //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {
        PVAR(interruption_enemy_classes) = _this splitString ", ";
    },                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;

// TimeFrame

[
    QSET(timeFrame_Mode),        //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "LIST",                                //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(timeFrame_Mode),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_2mode)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    [["NIGHT", "DAY", "CUSTOM"], [LSTRING(set_timeFrame_mode_1_NightToSunrise), LSTRING(set_timeFrame_mode_2_DayToSunset), LSTRING(set_timeFrame_mode_3_Custom)], 0],
                                            //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {},                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;


[
    QSET(displayMode),                        //    _setting     - Unique setting name. Matches resulting variable name <STRING>
    "LIST",                                    //    _settingType - Type of setting. Can be "CHECKBOX", "EDITBOX", "LIST", "SLIDER", "COLOR" or "TIME" <STRING>
    SETLSTRING(displayMode),
                                            //    _title       - Display name or display name + tooltip (optional, default: same as setting name) <STRING, ARRAY>
    [LSTRING(set_cat_main), LSTRING(set_cat_1general)],                //    _category    - Category for the settings menu + optional sub-category <STRING, ARRAY>
    [["WATCH","DIGITAL", "NONE"], [LSTRING(set_displayMode_mode_1_watch), LSTRING(set_displayMode_mode_2_digital), LSTRING(set_displayMode_mode_3_none)] ],        //    _valueInfo   - Extra properties of the setting depending of _settingType. See examples below <ANY>
    1,                                        //    _isGlobal    - 1: all clients share the same setting, 2: setting can't be overwritten (optional, default: 0) <NUMBER>
    {},                                        //    _script      - Script to execute when setting is changed. (optional) <CODE>
    false                                    //    _needRestart - Setting will be marked as needing mission restart after being changed. (optional, default false) <BOOL>
] call CBA_fnc_addSetting;

// Group confirmation: the other players of the leader's group have to accept before the RON starts
[
    QSET(confirmation_enabled),
    "CHECKBOX",
    SETLSTRING(confirmation_enabled),
    [LSTRING(set_cat_main), LSTRING(set_cat_1general)],
    false,
    1,
    {},
    false
] call CBA_fnc_addSetting;

[
    QSET(confirmation_time),
    "SLIDER",
    SETLSTRING(confirmation_time),
    [LSTRING(set_cat_main), LSTRING(set_cat_1general)],
    [10, 60, 20, 0],
    1,
    {},
    false
] call CBA_fnc_addSetting;

