/*
    Chicken on a Stick
    Visuals are local props. Detection feedback is audio only.
    With ACE, the ACE detector loop owns the audio.
*/

if (!hasInterface) exitWith {};

cluck_detector_weapon = "cluck_detector_chicken";
cluck_detector_ace = isClass (configFile >> "CfgPatches" >> "ace_minedetector");
cluck_detector_visuals = createHashMap;
cluck_detector_lastSound = createHashMap;
cluck_detector_mineKinds = [
    "MineBase",
    "MineGeneric",
    "TimeBombCore",
    "PipeBombBase",
    "DirectionalBombBase",
    "BoundingMineBase"
];

// Hand-bone offsets: [right, forward, up]. Nudge these if the perch looks wrong.
cluck_detector_stickOffset = [0, 0.14, 0.02];
cluck_detector_chickenOffset = [0, 0.48, 0.1];

cluck_detector_fnc_profile = {
    private _cfg = configFile >> "ACE_detector" >> "detectors" >> cluck_detector_weapon;
    private _position = getArray (_cfg >> "detectorPosition");
    private _sounds = getArray (_cfg >> "sounds");
    private _soundDistances = getArray (_cfg >> "soundDistances");
    private _intervals = getArray (_cfg >> "soundIntervals");
    private _intervalDistances = getArray (_cfg >> "soundIntervalDistances");
    reverse _sounds;
    reverse _soundDistances;
    reverse _intervals;
    reverse _intervalDistances;
    [
        _position param [0, 0.5],
        getNumber (_cfg >> "radius"),
        _sounds,
        _soundDistances,
        _intervals,
        _intervalDistances
    ]
};

cluck_detector_fnc_isMine = {
    params ["_obj"];
    if (isNull _obj) exitWith { false };
    if (((getModelInfo _obj) select 0) == "empty.p3d") exitWith { false };
    private _hit = false;
    {
        if (_obj isKindOf _x) exitWith { _hit = true };
    } forEach cluck_detector_mineKinds;
    _hit
};

cluck_detector_fnc_viewMode = {
    params ["_obj"];
    if !(_obj isKindOf "CAManBase") exitWith { "GROUND" };
    if (_obj == player && {cameraView == "INTERNAL"}) exitWith { "EYES" };
    "HAND"
};

cluck_detector_fnc_placeVisual = {
    params ["_obj", "_stick", "_chicken"];
    switch ([_obj] call cluck_detector_fnc_viewMode) do {
        case "EYES": {
            // First person hides things parented to the body, so perch it on the camera.
            _stick attachTo [_obj, [0.16, 0.4, -0.18], "camera", true];
            _chicken attachTo [_obj, [0.18, 0.74, -0.22], "camera", true];
        };
        case "GROUND": {
            _stick attachTo [_obj, [0, 0, 0.05]];
            _chicken attachTo [_obj, [0, 0, 0.62]];
        };
        default {
            _stick attachTo [_obj, cluck_detector_stickOffset, "RightHand", true];
            _chicken attachTo [_obj, cluck_detector_chickenOffset, "RightHand", true];
        };
    };
};

cluck_detector_fnc_makeVisual = {
    params ["_obj"];
    private _pos = getPosASL _obj;
    private _stick = createSimpleObject ["a3\signs_f\signt\pole_f.p3d", _pos];
    private _chicken = createSimpleObject ["a3\animals_f_beta\chicken\cock_f.p3d", _pos];
    if (isNull _stick || {isNull _chicken}) exitWith {
        { if (!isNull _x) then { deleteVehicle _x } } forEach [_stick, _chicken];
        diag_log "[cluck_detector] Could not create the chicken or the stick.";
        []
    };

    _stick setObjectScale 0.42;
    [_obj, _stick, _chicken] call cluck_detector_fnc_placeVisual;
    [_stick, _chicken, [_obj] call cluck_detector_fnc_viewMode]
};

cluck_detector_fnc_dropVisual = {
    params ["_id"];
    {
        if (_x isEqualType objNull && {!isNull _x}) then { deleteVehicle _x };
    } forEach (cluck_detector_visuals getOrDefault [_id, []]);
    cluck_detector_visuals deleteAt _id;
};

cluck_detector_fnc_syncVisuals = {
    private _wanted = createHashMap;

    {
        if (alive _x && {currentWeapon _x isEqualTo cluck_detector_weapon}) then {
            private _id = netId _x;
            if (_id != "") then { _wanted set [_id, _x] };
        };
    } forEach allUnits;

    {
        if (!isNull _x && {"cluck_detector_chicken" in weaponCargo _x}) then {
            private _id = netId _x;
            if (_id != "") then { _wanted set [_id, _x] };
        };
    } forEach (entities [["GroundWeaponHolder", "WeaponHolderSimulated", "WeaponHolder"], [], true, true]);

    {
        if !(_x in _wanted) then { [_x] call cluck_detector_fnc_dropVisual };
    } forEach (keys cluck_detector_visuals);

    {
        private _obj = _wanted get _x;
        if (_x in cluck_detector_visuals) then {
            private _entry = cluck_detector_visuals get _x;
            private _mode = [_obj] call cluck_detector_fnc_viewMode;
            if ((_entry select 2) != _mode) then {
                [_obj, _entry select 0, _entry select 1] call cluck_detector_fnc_placeVisual;
                _entry set [2, _mode];
            };
        } else {
            private _made = [_obj] call cluck_detector_fnc_makeVisual;
            if (_made isNotEqualTo []) then {
                cluck_detector_visuals set [_x, _made];
            };
        };
    } forEach (keys _wanted);
};

cluck_detector_fnc_distance = {
    params ["_unit", "_forward", "_radius"];
    private _dir = _unit weaponDirection cluck_detector_weapon;
    if ((vectorMagnitude _dir) < 0.01) then { _dir = vectorDir _unit };
    private _sel = _unit selectionPosition "granat";
    if (_sel isEqualTo [0, 0, 0]) then { _sel = _unit selectionPosition "RightHand" };
    private _point = (_unit modelToWorld _sel) vectorAdd (_dir vectorMultiply _forward);

    private _best = 1e9;
    {
        if ([_x] call cluck_detector_fnc_isMine) then {
            private _distance = _point distance _x;
            if (_distance < _best) then { _best = _distance };
        };
    } forEach nearestObjects [_point, [], _radius];

    if (_best > 1e8) then { -1 } else { _best }
};

cluck_detector_fnc_cluck = {
    params ["_unit", "_profile"];
    _profile params ["_forward", "_radius", "_sounds", "_soundDistances", "_intervals", "_intervalDistances"];

    private _distance = [_unit, _forward, _radius] call cluck_detector_fnc_distance;
    if (_distance < 0) exitWith {};

    private _id = netId _unit;
    private _now = time;
    private _intervalIndex = _intervalDistances findIf { _distance >= _x };
    if (_intervalIndex < 0) exitWith {};
    if (_now - (cluck_detector_lastSound getOrDefault [_id, -10]) < (_intervals select _intervalIndex)) exitWith {};

    private _soundIndex = _soundDistances findIf { _distance >= _x };
    if (_soundIndex < 0) exitWith {};

    cluck_detector_lastSound set [_id, _now];
    private _sound = _sounds select _soundIndex;
    private _cfg = getArray (configFile >> "CfgSounds" >> _sound >> "sound");
    _cfg params ["_file", "_volume", "_pitch"];
    if (_volume isEqualType "") then { _volume = 1.5 };
    playSound3D [_file, _unit, false, getPosASL _unit, _volume, _pitch, 22];
};

[] spawn {
    waitUntil { !isNull player };
    private _profile = call cluck_detector_fnc_profile;
    private _drawn = false;
    private _tick = 0;

    while { true } do {
        if (_tick % 4 == 0) then {
            call cluck_detector_fnc_syncVisuals;
        };

        if (cluck_detector_ace) then {
            private _out = alive player && { currentWeapon player isEqualTo cluck_detector_weapon };
            if (_out && {!_drawn} && {!isNil "ace_minedetector_fnc_activateDetector"}) then {
                [player] call ace_minedetector_fnc_activateDetector;
            };
            _drawn = _out;
        } else {
            {
                if (alive _x && {currentWeapon _x isEqualTo cluck_detector_weapon} && {player distance _x < 40}) then {
                    [_x, _profile] call cluck_detector_fnc_cluck;
                };
            } forEach allUnits;
        };

        _tick = _tick + 1;
        uiSleep 0.05;
    };
};
