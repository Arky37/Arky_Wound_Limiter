arky_wl_fnc_preWoundSnapshot = compileScript ["\arky_wound_limiter\functions\fnc_preWoundSnapshot.sqf"];
arky_wl_fnc_limitUnitWounds = compileScript ["\arky_wound_limiter\functions\fnc_limitUnitWounds.sqf"];
arky_wl_fnc_refreshDamageTypes = compileScript ["\arky_wound_limiter\functions\fnc_refreshDamageTypes.sqf"];

private _generalCategory = ["Arky Wound Limiter", "General"];

[
    "arky_wl_enabled",
    "CHECKBOX",
    ["Enable Arky Wound Limiter", "Enables or disables the mod"],
    _generalCategory,
    true,
    1,
    { call arky_wl_fnc_refreshDamageTypes }
] call CBA_fnc_addSetting;

[
    "arky_wl_targetScope",
    "LIST",
    ["Who should the mod apply to?", "Should the mod apply only to players or everyone?"],
    _generalCategory,
    [[0, 1], ["Players and AI", "Players"], 0],
    1,
    { call arky_wl_fnc_refreshDamageTypes }
] call CBA_fnc_addSetting;

[
    "arky_wl_typeGrouping",
    "LIST",
    ["Wound Type Grouping", "Should the limit apply only to the wound type in general or limit each severity (minor, medium and large) separately?"],
    _generalCategory,
    [[0, 1], ["Limit per wound type", "Limit per wound type and severity"], 0],
    1
] call CBA_fnc_addSetting;

private _partSections = [
    ["head", "Head Caps (-1 = Unlimited, 0 = None)", "the Head"],
    ["torso", "Torso Caps (-1 = Unlimited, 0 = None)", "the Torso"],
    ["arms", "Arm Caps (-1 = Unlimited, 0 = None)", "each Arm"],
    ["legs", "Leg Caps (-1 = Unlimited, 0 = None)", "each Leg"]
];
private _prettyNames = createHashMapFromArray [
    ["Abrasion", "Abrasion"],
    ["Avulsion", "Avulsion"],
    ["Contusion", "Contusion"],
    ["Crush", "Crush"],
    ["Cut", "Cut"],
    ["Laceration", "Laceration"],
    ["VelocityWound", "Velocity Wound"],
    ["PunctureWound", "Puncture Wound"],
    ["ThermalBurn", "Thermal Burn"],
    ["KAT_ChemicalBurn", "Chemical Burn"]
];
private _woundClasses = "true" configClasses (configFile >> "ACE_Medical_Injuries" >> "wounds");

{
    _x params ["_partKey", "_subCat", "_partPhrase"];
    private _capsCategory = ["Arky Wound Limiter", _subCat];

    {
        private _className = configName _x;
        private _displayName = _prettyNames getOrDefault [_className, (_className splitString "_") joinString " "];

        [
            format ["arky_wl_cap_%1_%2", _partKey, _className],
            "SLIDER",
            [_displayName, format ["Maximum %1 wounds on %2 (1-32). -1 = Unlimited, 0 = Disabled.", _displayName, _partPhrase]],
            _capsCategory,
            [-1, 32, 4, -1],
            1,
            { call arky_wl_fnc_refreshDamageTypes }
        ] call CBA_fnc_addSetting;
    } forEach _woundClasses;
} forEach _partSections;
