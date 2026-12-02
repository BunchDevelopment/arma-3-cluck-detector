class CfgPatches {
    class cluck_detector {
        name = "Cluck Detector";
        units[] = {};
        weapons[] = {"cluck_detector_chicken"};
        requiredVersion = 2.12;
        requiredAddons[] = {"A3_Weapons_F"};
        author = "Brandon";
        version = "1.0.0";
        versionStr = "1.0.0";
        versionAr[] = {1, 0, 0};
    };
};

class CfgSounds {
    class cluck_detector_near {
        name = "cluck_detector_near";
        sound[] = {"\a3\sounds_f\ambient\animals\hen1.wss", 1.8, 1.2};
        titles[] = {};
    };
    class cluck_detector_close {
        name = "cluck_detector_close";
        sound[] = {"\a3\sounds_f\ambient\animals\hen2.wss", 1.6, 1.05};
        titles[] = {};
    };
    class cluck_detector_mid {
        name = "cluck_detector_mid";
        sound[] = {"\a3\sounds_f\ambient\animals\hen3.wss", 1.4, 1};
        titles[] = {};
    };
    class cluck_detector_far {
        name = "cluck_detector_far";
        sound[] = {"\a3\sounds_f\ambient\animals\hen1.wss", 1.2, 0.9};
        titles[] = {};
    };
};

// Same shape ACE's detector loop reads. Harmless when ACE is not loaded.
// Arrays are near-to-far; ACE reverses them when it caches the detector.
class ACE_detector {
    class detectors {
        class cluck_detector_chicken {
            detectorPosition[] = {0.5, 0, 0.08};
            radius = 3.5;
            sounds[] = {"cluck_detector_near", "cluck_detector_close", "cluck_detector_mid", "cluck_detector_far"};
            soundDistances[] = {0, 0.5, 1.25, 2};
            soundIntervals[] = {0.32, 0.5, 0.8, 1.15};
            soundIntervalDistances[] = {0, 0.75, 1.25, 2};
        };
    };
};

class CfgWeapons {
    class Pistol;
    class Pistol_Base_F: Pistol {
        class WeaponSlotsInfo;
        class Single;
    };

    class cluck_detector_chicken: Pistol_Base_F {
        author = "Brandon";
        scope = 2;
        scopeCurator = 2;
        scopeArsenal = 2;
        displayName = "Chicken on a Stick";
        descriptionShort = "Sidearm. Clucks faster as the chicken gets closer to a mine. No lights and no markers.";
        model = "\A3\Weapons_F\empty.p3d";
        picture = "\A3\Weapons_F\Items\data\UI\gear_minedetector_CA.paa";
        UiPicture = "\A3\Weapons_F\Items\data\UI\gear_minedetector_CA.paa";
        magazines[] = {"FakeMagazine"};
        magazineWell[] = {};
        recoil = "empty";
        cursor = "";
        cursorAim = "";
        weaponInfoType = "RscWeaponEmpty";
        drySound[] = {"", 1, 1, 0};
        reloadMagazineSound[] = {"", 1, 1, 0};
        changeFiremodeSound[] = {"", 1, 1, 0};

        class WeaponSlotsInfo: WeaponSlotsInfo {
            holsterScale = 0;
            mass = 28;
            class CowsSlot {};
            class MuzzleSlot {};
            class PointerSlot {};
        };

        class Single: Single {
            sounds[] = {};
            reloadTime = 1;
            dispersion = 0.02;
            recoil = "empty";
            recoilProne = "empty";
            minRange = 0;
            minRangeProbab = 0;
            midRange = 0;
            midRangeProbab = 0;
            maxRange = 0;
            maxRangeProbab = 0;
        };
    };
};

class CfgFunctions {
    class cluck_detector {
        tag = "cluck";
        class boot {
            class postInit {
                file = "\cluck_detector\scripts\fn_postInit.sqf";
                postInit = 1;
            };
        };
    };
};
