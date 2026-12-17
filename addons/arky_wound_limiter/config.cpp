class CfgPatches
{
	class arky_wound_limiter
	{
		name = "Arky Wound Limiter";
		author = "Arkana";
		units[] = {};
		weapons[] = {};
		requiredVersion = 2.0;
		requiredAddons[] =
		{
			"cba_main",
			"ace_medical_damage",
			"ace_medical_status"
		};
	};
};

class Extended_PreInit_EventHandlers
{
	class arky_wound_limiter
	{
		init = "call compileScript ['\arky_wound_limiter\XEH_preInit.sqf']";
	};
};

class Extended_PostInit_EventHandlers
{
	class arky_wound_limiter
	{
		init = "call compileScript ['\arky_wound_limiter\XEH_postInit.sqf']";
	};
};
