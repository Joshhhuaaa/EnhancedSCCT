class ERumble extends Object native;

var	float heavyRumble;		// current strength
var	float heavyDuration;	// how long it sgould last
var	float heavyBuildup;		// how much to add every frame

var	float lightRumble;		// current strength
var	float lightDuration;	// how long it sgould last
var	float lightBuildup;		// how much to add every frame

var bool lightNeedsStartup;
var bool heavyNeedsStartup;
var bool lightSet;
var bool heavySet;
var PlayerController ownerCtrl;

function Shake(float duration, float Strenth, optional float Buildup)
{
//	log("Shake " $ duration $ " str=" $ Strenth $ " build=" $ Buildup $ " owner=" $ ownerCtrl $ " pawn=" $ ownerCtrl.Pawn $ " heal=" $ ownerCtrl.Pawn.Health);
	if (ownerCtrl != None && ownerCtrl.Pawn != None && ownerCtrl.Pawn.Health <= 0)
		return;

	// 0.3 is the starting point of the heavy motor. If calling for smaller value, will need a warm up
	heavyNeedsStartup = ((heavyRumble == 0.0) && (Strenth < 0.3));

//	log("shouldShake ");
	if (heavySet)
	{
		heavyRumble = FMax(heavyRumble, FClamp(Strenth, 0.0, 1.0));
	}
	else
	{
		heavyRumble = FClamp(Strenth, 0.0, 1.0);
		heavySet = true;
	}
	heavyDuration = duration;
	heavyBuildup = Buildup;
}

function Vibrate(float duration, float Strenth, optional float Buildup)
{
//	log("Vibrate " $ duration $ " str=" $ Strenth $ " build=" $ Buildup $ " owner=" $ ownerCtrl $ " pawn=" $ ownerCtrl.Pawn $ " heal=" $ ownerCtrl.Pawn.Health);
	if (ownerCtrl != None && ownerCtrl.Pawn != None && ownerCtrl.Pawn.Health <= 0)
		return;

	// 0.3 is the starting point of the light motor. If calling for smaller value, will need a warm up
	lightNeedsStartup = ((lightRumble == 0.0) && (Strenth < 0.3));

//	log("shouldvibrate ");
	if (lightSet)
	{
		lightRumble = FMax(lightRumble, FClamp(Strenth, 0.0, 1.0));
	}
	else
	{
		lightRumble = FClamp(Strenth, 0.0, 1.0);
		lightSet = true;
	}
	lightDuration = duration;
	lightBuildup = Buildup;
}

event Reset()
{
	heavyRumble = 0.0;
	heavyDuration = 0.0;
	heavyBuildup = 0.0;
	lightRumble = 0.0;
	lightDuration = 0.0;
	lightBuildup = 0.0;
	heavyNeedsStartup = false;
	lightNeedsStartup = false;
	lightSet = false;
	heavySet = false;
}

// Called every frame in APlayerController::Tick
event Update(float deltaTime, out float lRumble, out float hRumble)
{
	lRumble = lightRumble;
	hRumble = heavyRumble;

	if (heavyNeedsStartup)
	{
		hRumble = 0.8;
		heavyNeedsStartup = false;
	}
	if (lightNeedsStartup) // 0.3 is the starting point of the heavy motor
	{
		lRumble = 0.6;
		lightNeedsStartup = false;
	}

	lightRumble = FClamp(lightRumble + lightBuildup * deltaTime, 0.0, 1.0);
	heavyRumble = FClamp(heavyRumble + heavyBuildup * deltaTime, 0.0, 1.0);

	lightDuration -= deltaTime;
	if (lightDuration <= 0.0)
	{
		lightDuration = 0.0;
		lightRumble = 0.0;
		lightBuildup = 0.0;
	}

	heavyDuration -= deltaTime;
	if (heavyDuration <= 0.0)
	{
		heavyDuration = 0.0;
		heavyRumble = 0.0;
		heavyBuildup = 0.0;
	}
	lightSet = false;
	heavySet = false;
}

