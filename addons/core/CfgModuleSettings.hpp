// "RON Mission Settings" module - included in CfgVehicles after CfgModules.hpp
// One attribute per setting, named like the setting. Name and tooltip are the setting's own.
// Left on "CBA setting" (or empty), the CBA setting applies. fn_moduleSettings reads the attributes.

#define SETTING_PROPERTY(NAME) QUOTE(DOUBLES(PVAR(moduleSettings),NAME))
#define SETTING_NAME(NAME) CSTRING(DOUBLES(set,NAME))
#define SETTING_TOOLTIP(NAME) CSTRING(TRIPLES(set,NAME,desc))

// yes / no: 2 CBA setting, 0 no, 1 yes - KEY: the setting's stringtable key, when it differs from its name
#define SETTING_BOOL(NAME) SETTING_BOOL_KEY(NAME,NAME)
#define SETTING_BOOL_KEY(NAME,KEY) class NAME: Combo { \
    property = SETTING_PROPERTY(NAME); \
    displayName = SETTING_NAME(KEY); \
    tooltip = SETTING_TOOLTIP(KEY); \
    typeName = "NUMBER"; \
    defaultValue = "2"; \
    class Values { \
        class cba { name = CSTRING(module_settings_useCBA); value = 2; }; \
        class yes { name = CSTRING(module_settings_yes); value = 1; }; \
        class no  { name = CSTRING(module_settings_no);  value = 0; }; \
    }; \
}

// number or text: empty = CBA setting
#define SETTING_EDIT(NAME) class NAME: Edit { \
    property = SETTING_PROPERTY(NAME); \
    displayName = SETTING_NAME(NAME); \
    tooltip = SETTING_TOOLTIP(NAME); \
    typeName = "STRING"; \
    defaultValue = "''"; \
}

// list: "" CBA setting, else one of the setting's values
#define SETTING_LIST_BEGIN(NAME) class NAME: Combo { \
    property = SETTING_PROPERTY(NAME); \
    displayName = SETTING_NAME(NAME); \
    tooltip = SETTING_TOOLTIP(NAME); \
    typeName = "STRING"; \
    defaultValue = "''"; \
    class Values { \
        class cba { name = CSTRING(module_settings_useCBA); value = ""; };
#define SETTING_LIST_VALUE(CLASS,VALUE,TEXT) class CLASS { name = CSTRING(TEXT); value = VALUE; };
#define SETTING_LIST_END }; };

class PVAR(moduleSettings): Module_F {
    scope = 2;
    scopeCurator = 0;
    displayName = CSTRING(module_settings);
    category = QPVAR(modules);
    icon = PATH_TO_ADDON(logo.paa);
    function = QFUNC(moduleSettings);
    functionPriority = 0;
    isGlobal = 0;
    isTriggerActivated = 0;
    isDisposable = 1;
    is3DEN = 1;

    class Attributes: AttributesBase {
        // 1. General
        SETTING_LIST_BEGIN(displayMode)
            SETTING_LIST_VALUE(watch,"WATCH",set_displayMode_mode_1_watch)
            SETTING_LIST_VALUE(digital,"DIGITAL",set_displayMode_mode_2_digital)
            SETTING_LIST_VALUE(none,"NONE",set_displayMode_mode_3_none)
        SETTING_LIST_END
        SETTING_BOOL(confirmation_enabled);
        SETTING_EDIT(confirmation_time);

        // 2. Mode
        SETTING_LIST_BEGIN(timeFrame_Mode)
            SETTING_LIST_VALUE(night,"NIGHT",set_timeFrame_mode_1_NightToSunrise)
            SETTING_LIST_VALUE(day,"DAY",set_timeFrame_mode_2_DayToSunset)
            SETTING_LIST_VALUE(custom,"CUSTOM",set_timeFrame_mode_3_Custom)
        SETTING_LIST_END

        // 3. Conditions
        SETTING_BOOL(condition_didRonRecently);
        SETTING_EDIT(condition_didRonRecently_duration);
        SETTING_LIST_BEGIN(condition_playerCheck)
            SETTING_LIST_VALUE(all,"ALL",set_condition_playerCheck_all)
            SETTING_LIST_VALUE(group,"GROUP",set_condition_playerCheck_group)
        SETTING_LIST_END
        SETTING_EDIT(condition_playerDistance);
        SETTING_EDIT(interruption_location_types);
        SETTING_EDIT(interruption_location_distance);
        SETTING_EDIT(suppress_supressed_cooldown);
        SETTING_EDIT(interruption_enemy_inner_radius);

        // 4. Interruption
        SETTING_BOOL_KEY(interruption_enabled,enable);
        SETTING_EDIT(interruption_chance_min);
        SETTING_EDIT(interruption_chance_max);
        SETTING_EDIT(interruption_enemy_outer_radius);
        SETTING_BOOL(interruption_enemy_side_east);
        SETTING_BOOL(interruption_enemy_side_west);
        SETTING_BOOL(interruption_enemy_side_guer);
        SETTING_EDIT(interruption_enemy_size_min);
        SETTING_EDIT(interruption_enemy_size_max);
        SETTING_LIST_BEGIN(interruption_enemy_source)
            SETTING_LIST_VALUE(auto,"AUTO",set_interruption_enemy_source_auto)
            SETTING_LIST_VALUE(setting,"SETTING",set_interruption_enemy_source_setting)
        SETTING_LIST_END
        SETTING_EDIT(interruption_enemy_classes);
        SETTING_EDIT(interruption_weight_patrol);
        SETTING_EDIT(interruption_weight_alarm);
        SETTING_EDIT(interruption_weight_attack);

        class ModuleDescription: ModuleDescription {};
    };

    class ModuleDescription: ModuleDescription {
        description = CSTRING(module_settings_desc);
    };
};
