#define COMPONENT core


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Core


#include "\zrn\ron\addons\main\script_mod.hpp"
#include "\zrn\ron\addons\main\script_macros.hpp"

// Settings: the value of the "RON Mission Settings" module if it sets one, else the CBA setting (fn_getSetting)
#define GETSET(var1) ([QSET(var1)] call FUNC(getSetting))

// Values derived from settings - built where they are used, so module values apply to them as well
#define ENEMY_SIDES (call FUNC(getEnemySides))
#define ENEMY_SIZE [GETSET(interruption_enemy_size_min), GETSET(interruption_enemy_size_max)]
#define ENEMY_CLASSES (GETSET(interruption_enemy_classes) splitString ", ")
#define LOCATION_TYPES (GETSET(interruption_location_types) splitString ", ")
