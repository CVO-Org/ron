// Eden modules - included in CfgVehicles
// - area modules: the area of each module is stored by fn_moduleArea on the server and checked by fn_canRON
// - mission settings module: its values are read by fn_getSetting before the CBA settings (fn_moduleSettings)

class Logic;
class Module_F: Logic {
    class AttributesBase {
        class Edit;
        class Combo;
        class ModuleDescription;
    };
    class ModuleDescription;
};

class PVAR(moduleAreaBase): Module_F {
    scope = 1;
    scopeCurator = 0;
    category = QPVAR(modules);
    icon = PATH_TO_ADDON(logo.paa);
    function = QFUNC(moduleArea);
    functionPriority = 1;
    isGlobal = 0;
    isTriggerActivated = 0;
    isDisposable = 1;
    is3DEN = 0;

    canSetArea = 1;
    canSetAreaShape = 1;
    canSetAreaHeight = 0;
    class AttributeValues {
        size3[] = {200, 200, -1};
        isRectangle = 0;
    };

    class Attributes: AttributesBase {
        class ModuleDescription: ModuleDescription {};
    };
};

class PVAR(moduleAreaAllowed): PVAR(moduleAreaBase) {
    scope = 2;
    displayName = CSTRING(module_areaAllowed);
    class ModuleDescription: ModuleDescription {
        description = CSTRING(module_areaAllowed_desc);
    };
};

class PVAR(moduleAreaForbidden): PVAR(moduleAreaBase) {
    scope = 2;
    displayName = CSTRING(module_areaForbidden);
    class ModuleDescription: ModuleDescription {
        description = CSTRING(module_areaForbidden_desc);
    };
};

class PVAR(moduleAreaIgnorePlayers): PVAR(moduleAreaBase) {
    scope = 2;
    displayName = CSTRING(module_areaIgnorePlayers);
    class ModuleDescription: ModuleDescription {
        description = CSTRING(module_areaIgnorePlayers_desc);
    };
};
