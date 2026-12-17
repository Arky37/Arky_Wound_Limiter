if (isNil "arky_wl_origDamageWoundDetails" || {isNil "ace_medical_damage_damageTypeDetails"}) exitWith {};

private _applyGlobalFilter = (missionNamespace getVariable ["arky_wl_enabled", true])
    && {(missionNamespace getVariable ["arky_wl_targetScope", 0]) == 0};

{
    private _details = ace_medical_damage_damageTypeDetails get _x;
    if (isNil "_details") then { continue; };

    if (_applyGlobalFilter) then {
        private _filtered = _y select {
            private _wName = _x select 0;
            (round (missionNamespace getVariable [format ["arky_wl_cap_head_%1", _wName], -1]) != 0)
                || {round (missionNamespace getVariable [format ["arky_wl_cap_torso_%1", _wName], -1]) != 0}
                || {round (missionNamespace getVariable [format ["arky_wl_cap_arms_%1", _wName], -1]) != 0}
                || {round (missionNamespace getVariable [format ["arky_wl_cap_legs_%1", _wName], -1]) != 0}
        };
        _details set [3, _filtered];
    } else {
        _details set [3, +_y];
    };
} forEach arky_wl_origDamageWoundDetails;
