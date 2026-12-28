class EScopeAttachment extends EWeaponAttachment
	native;

#exec OBJ LOAD FILE=..\Sounds\SCX_FisherGadget.uax

enum eUseViewDir
{
	eUseViewDir_None,
	eUseViewDir_AsIs,
	eUseViewDir_AddAccuracy,
};

var() Array<float>	FOVs;					// not to be designer vars eventually
var() Array<float>	ZoomLevel;				// not to be designer vars eventually
var	int				FOVIndex;
var	Rotator			ScopeNoisedRotation;
var	bool			bScopeMode;
var bool			bCheckBreathing;
var	ESniperNoise	Sn;
var	float			LastScopeModeTime;
var EPlayerController Epc;

native(2045) final function ToggleScope(bool b);
native(2046) final function eUseViewDir GetViewDir(out rotator ViewRot);

function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Create noise
	Sn = new class'ESniperNoise';
	if (Sn == None)
		Log("ERROR: SniperNoise could not be spawned for" @ self);
	Sn.Level = Level;

	Epc = EPlayerController(Weapon.Controller);
}

event Recoil(optional float extraScale)
{
	if (bScopeMode)
		Sn.Recoil(Epc, extraScale);
}

event ResetNoise();

// bModify=true .. actual zooming (will have delta), false=Init
function bool Zoom(bool bReset, optional float delta)
{
	local float zSpeed;
	local int InitialFOV;

	InitialFOV = FOVIndex;

	zSpeed = 20;

	if (bReset)
	{
		FOVIndex = 0;
	}
	// Progressive zoom
	else if (delta > 0)
	{
		FOVs[0] = GetZoom() - zSpeed * delta;
		FOVs[0] = FClamp(FOVs[0], default.FOVs[FOVs.Length - 1], default.FOVs[0]);
		//log("Progressive zoom" @ FOVs[0]);
	}
	// Step zoom
	else
	{
		FOVIndex++;
		// cycle back to first
		if (FOVIndex > FOVs.Length - 1)
			FOVIndex = 0;
	}

	if (InitialFOV != FOVIndex)
		Epc.ePawn.PlaySound(Sound'FisherEquipement.Play_FN2000Zoom', SLOT_Interface);

	// modify vision fov
	Epc.SetCameraFOV(Epc, GetZoom());
	return true;
}

function bool ZoomIn()
{
	local int InitialFOV;
	InitialFOV = FOVIndex;

	FOVIndex++;
	if (FOVIndex > FOVs.Length - 1)
		FOVIndex = FOVs.Length - 1;

	if (InitialFOV != FOVIndex)
		Epc.ePawn.PlaySound(Sound'FisherEquipement.Play_FN2000Zoom', SLOT_Interface);

	// modify vision fov
	Epc.SetCameraFOV(Epc, GetZoom());
	return true;
}

function bool ZoomOut()
{
	local int InitialFOV;
	InitialFOV = FOVIndex;

	FOVIndex--;
	if (FOVIndex < 0)
		FOVIndex = 0;

	if (InitialFOV != FOVIndex)
		Epc.ePawn.PlaySound(Sound'FisherEquipement.Play_FN2000Zoom', SLOT_Interface);

	// modify vision fov
	Epc.SetCameraFOV(Epc, GetZoom());
	return true;
}

function float GetZoom()
{
	return FOVs[FOVIndex];
}

function float GetZoomLevel()
{
	local int iFOV;

	// Progressive
	if (FOVs[0] != default.FOVs[0])
	{
		for (iFOV = 1; iFOV < FOVs.Length; ++iFOV)
		{
			if (FOVs[0] > FOVs[iFOV])
			{
				return ZoomLevel[iFOV - 1];
			}
		}

		// Default
		return ZoomLevel[FOVs.Length - 1];
	}
	else
	{
		return ZoomLevel[FOVIndex];
	}
}

function float GetZoomModifier()
{
	local float minZ, maxZ, f;
	f = GetZoom() / Epc.DesiredFOV;
	return f;
}

function UpdateScopeNoise(float DeltaTime)
{
	if (bScopeMode)
	{
		ScopeNoisedRotation = Epc.Rotation;
		Sn.Update(DeltaTime, Epc, bCheckBreathing);
		ScopeNoisedRotation += (Sn.GetNoise() * GetZoomModifier());
		LastScopeModeTime = Level.TimeSeconds;
	}
	else
	{
		// 2.0 is safety delay before reseting
		if (Sn != None &&
			(LastScopeModeTime + 2.0) < Level.TimeSeconds)
		{
			Sn.ResetFatigue();
			LastScopeModeTime = 1000000.0;
		}

		if (Sn != None &&
			LastScopeModeTime < Level.TimeSeconds)
		{
			if (Epc.Pawn.IsPlaying(Sound'FisherVoice.Play_Sq_FisherHeartBeat'))
				Epc.Pawn.PlaySound(Sound'FisherVoice.Stop_Sq_FisherHeartBeat', SLOT_SFX);

			if (Epc.m_holdingBreath)
				Epc.m_holdingBreath = false;
		}
	}
}

event float GetFatigueLevel()
{
	return Sn.fatigueLevel;
}

function Tick(float deltaTime)
{
	UpdateScopeNoise(deltaTime);
}

cpptext
{
	virtual UBOOL GetFireEnd( FVector &fireEnd );
	virtual eUseViewDir GetViewDir( FRotator &viewRot );
	virtual void ToggleScope( UBOOL b );
}

defaultproperties
{
    bCheckBreathing=True
    AttachOffset=(X=2.0000000,Y=0.0000000,Z=10.0000000)
    AttachName="scope"
}