// One watch screen per watch: the engine moves the hands only for the model the screen was created with,
// so a watch can't be swapped in by script (ctrlSetModel) - each gets a display class with its model in config.
//
// fn_watch opens ron_RscDisplayWatch_<item> for the watch the player wears (CfgWeapons class name), else the one
// of the item's nearest parent that has a class, else ron_RscDisplayWatch itself (the vanilla watch).
// Other mods and missions add their watches the same way:
//
//   class ron_RscDisplayWatch;
//   class ron_RscDisplayWatch_myWatchItem: ron_RscDisplayWatch {
//       class Objects: Objects {
//           class Watch: Watch {
//               model = "\my\addon\watch_ui.p3d";
//               scale = 2;
//           };
//       };
//   };

#define WATCH_SCREEN(item,p3d,size) \
class DOUBLES(PVAR(RscDisplayWatch),item): PVAR(RscDisplayWatch) { \
    class Objects: Objects { \
        class Watch: Watch { \
            model = p3d; \
            scale = size; \
        }; \
    }; \
}

// S.O.G. Prairie Fire: its close-up model
WATCH_SCREEN(vn_b_item_watch,"\vn\weapons_f_vietnam\items\watch\vn_watch.p3d",1.8);

// CSLA Iron Curtain: the models without _mag (the item's _mag model lies face-down)
WATCH_SCREEN(CSLA_Prim_enl,"\csla_misc\watches\csla_watch.p3d",2);
WATCH_SCREEN(CSLA_Prim_ofc,"\csla_misc\watches\csla_watch.p3d",2);
WATCH_SCREEN(US85_watch,"\csla_misc\watches\us_watch.p3d",2);

// Global Mobilization: the models without _mag
WATCH_SCREEN(gm_watch_kosei_80,"\gm\gm_weapons\gm_items\gm_watch_kosei_80_blk.p3d",2);
WATCH_SCREEN(gm_watch_kosei_80_gold,"\gm\gm_weapons\gm_items\gm_watch_kosei_80_gold.p3d",2);
WATCH_SCREEN(gm_watch_kosei_80_slv,"\gm\gm_weapons\gm_items\gm_watch_kosei_80_slv.p3d",2);
WATCH_SCREEN(gm_watch_kosei_80_blu,"\gm\gm_weapons\gm_items\gm_watch_kosei_80_blu.p3d",2);
WATCH_SCREEN(gm_watch_kosei_80_red,"\gm\gm_weapons\gm_items\gm_watch_kosei_80_red.p3d",2);
WATCH_SCREEN(gm_watch_kosei_80_grn,"\gm\gm_weapons\gm_items\gm_watch_kosei_80_grn.p3d",2);
WATCH_SCREEN(gm_watch_gub_f455_gm,"\gm\gm_weapons\gm_items\gm_watch_gub_f455_gm.p3d",2);

// Spearhead 1944: no screen - its watch models have no moving hands, so its watches show the vanilla watch.
// (Its item models lie face-down: a screen for them would need direction[] = {0,0,-1}; up[] = {0,1,0};)
