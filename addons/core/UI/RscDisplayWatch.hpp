// RON's watch screen: a close-up of the watch the player wears, over a black background.
// Built like Old Man's rest screen (RscDisplayOMRest) and S.O.G.'s RscDisplaySOGWatch, without needing either.
// fn_watch opens it (or the class of the worn watch, CfgWatches.hpp) and fades the layers.
class PVAR(RscDisplayWatch) {
    idd = -1;
    enableSimulation = 1;
    onLoad = QUOTE([ARR_2('onLoad',_this)] call FUNC(watch));
    onUnload = QUOTE([ARR_2('onUnload',_this)] call FUNC(watch));
    // Esc: the KeyDown handler from onLoad opens the pause menu instead of closing the watch
    onKeyDown = "(_this select 1) isEqualTo 1";

    class ControlsBackground {
        class Background {
            idc = 999;
            type = 0;
            style = 0;
            x = "safezoneXAbs";
            y = "safezoneY";
            w = "safezoneWAbs";
            h = "safezoneH";
            colorBackground[] = {0, 0, 0, 0.9};
            colorText[] = {1, 1, 1, 1};
            font = "RobotoCondensed";
            sizeEx = 0.04;
            text = "";
            shadow = 0;
        };
    };

    class Controls {
        // full black on top of the watch: fades in for the transition to black
        class Overlay {
            idc = 1002;
            type = 0;
            style = 0;
            x = "safezoneXAbs";
            y = "safezoneY";
            w = "safezoneWAbs";
            h = "safezoneH";
            fade = 1;
            colorBackground[] = {0, 0, 0, 1};
            colorText[] = {1, 1, 1, 1};
            font = "RobotoCondensed";
            sizeEx = 0.04;
            text = "";
            shadow = 0;
        };
    };

    class Objects {
        // the vanilla watch; the classes in CfgWatches.hpp inherit this and set their own model
        class Watch {
            idc = 1000;
            type = 81;
            model = "\a3\Ui_f\objects\Watch.p3d";
            scale = 2;
            position[] = {0, 0, 0.15};
            positionBack[] = {0.0475, -0.0575, 0.225};
            direction[] = {0, 0, 1};
            up[] = {0, 1, 0};
            inBack = 0;
            enableZoom = 0;
            zoomDuration = 0.5;
            selectionDate1 = "date1";
            selectionDate2 = "date2";
            selectionDay = "day";
            movingEnable = 0;
            access = 0;
            shadow = 0;
            // as in RscDisplayOMRest and RscDisplaySOGWatch: the close-up watch models animate on this source
            class AnimationSources {
                class Threat_Level_Source {
                    source = "user";
                    initPhase = 0.005;
                    animPeriod = 1;
                };
            };
        };
    };
};
