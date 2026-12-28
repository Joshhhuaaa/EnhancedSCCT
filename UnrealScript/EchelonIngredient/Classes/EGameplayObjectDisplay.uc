class EGameplayObjectDisplay extends EGameplayObjectLight
	native;

var() int		ScreenMaterialIndex;
var() Material	OffMaterial,			// Defaults to black
				MalfunctionMaterial;
var	  Material	BackupScreenMaterial,	// If off, don't change display, store it temporarly here
				DefaultScreenMaterial;	// If there's a default Skins[ScreenMaterialIndex], keep it
var() bool		bUseStateAsDamaged;
var   bool		bForceNoImage;
var   bool		NoTurnOnSound;
var	  bool		bAdTexActive;

function ChangeDisplay(optional Material newMaterial, optional bool bClear, optional bool bAdTex)
{
	//log("*** Global ChangeDisplay mat:" $ newMaterial $ " clear:" $ bClear $ " BackupScreenMaterial:" $ BackupScreenMaterial $ " bForceNoImage:" $ bForceNoImage);
	bAdTexActive = bAdTex;
	if (bClear)
	{
		if (DefaultScreenMaterial != None)
			Skins[ScreenMaterialIndex] = DefaultScreenMaterial;
		else
			Skins.Remove(0, Skins.Length);
	}
	if (bForceNoImage)
		Skins[ScreenMaterialIndex] = OffMaterial;
	else if (newMaterial != None)
		Skins[ScreenMaterialIndex] = newMaterial;
	//log("Global ChangeDisplay mat:" $ newMaterial $ " clear:" $ bClear $ " BackupScreenMaterial:" $ BackupScreenMaterial);
}

function ChangeMalfunctionEVENT(name eventID)
{
	if (eventID == 'EVENT_Malfunction')
	{
		DefaultScreenMaterial = MalfunctionMaterial;
		ChangeDisplay(, true);
	}
}

auto state() s_DisplayOn
{
	function BeginState()
	{
		//log(self @ "s_DisplayOn");
		TurnOn(AI_CHANGED_LIGHT_SWITCHED);

		// Reset display (maybe to backup material)
		//log("BeginOn current:" $ Skins[ScreenMaterialIndex] $ " BackupScreenMaterial:" $ BackupScreenMaterial);
		ChangeDisplay(BackupScreenMaterial, BackupScreenMaterial == None);
		BackupScreenMaterial = None;

		if (!NoTurnOnSound)
		{
			PlaySound(AttackTurnOn, SLOT_SFX);
			if (bStaticMasking)
				AddSoundRequest(TurnOnEvent, SLOT_SFX, AttackDelay, GetdBValueFromIntensity(MaskingIntensity), true);
			else
				AddSoundRequest(TurnOnEvent, SLOT_SFX, AttackDelay);
		}

		SwitchState = true;

		if (TurnOnEvent == None) //To make sure the ambient sound doesn't restart...
			bOff = false;
	}
	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
		ChangeMalfunctionEVENT(EventID);
		if (EventID == '' || EventID == 'Deactivate' || EventID == 'Toggle')
			GotoState('s_DisplayOff');
	}
}

state() s_DisplayOff
{
	Ignores Malfunction;

	function BeginState()
	{
		//log(self @ "s_DisplayOff");
		TurnOff(AI_CHANGED_LIGHT_SWITCHED);
		//log("BeginOff current:" $ Skins[ScreenMaterialIndex] $ " BackupScreenMaterial:" $ BackupScreenMaterial);
		if (Skins.Length > ScreenMaterialIndex)
			BackupScreenMaterial = Skins[ScreenMaterialIndex];
		ChangeDisplay(OffMaterial);

		FlushRequests();

		if (TurnOffEvent != None)
			PlaySound(TurnOffEvent, SLOT_SFX);
		else
			PlaySound(AmbientStopSound, SLOT_SFX);

		PlaySound(MaskingStopLoopSound);
		bInAmbientRange = false;
		PlayMasking = false;
		bOff = true;
		SwitchState = false;
	}
	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
		ChangeMalfunctionEVENT(EventID);
		if (EventID == '' || EventID == 'Activate' || EventID == 'Toggle')
			GotoState('s_DisplayOn');
	}

	function ChangeDisplay(optional Material newMaterial, optional bool bClear, optional bool bAdTex)
	{
		//log("*** OFF ChangeDisplay:" $ newMaterial $ " clear:" $ bClear $ " BackupScreenMaterial:" $ BackupScreenMaterial);
		Global.ChangeDisplay(OffMaterial);
		if (newMaterial != OffMaterial || bClear)
			BackupScreenMaterial = newMaterial;
		//log("OFF ChangeDisplay:" $ newMaterial $ " clear:" $ bClear $ " BackupScreenMaterial:" $ BackupScreenMaterial);
	}
}

state s_Malfunctioning
{
	function BeginState()
	{
		//log(self @ "s_Malfunctioning");
		Super.BeginState();
		ChangeDisplay(MalfunctionMaterial);
	}
	function TurnOn(optional AIEventType type, optional pawn EventInstigator)
	{
		Super.TurnOn(type, EventInstigator);
		ChangeDisplay(MalfunctionMaterial);
	}
	function TurnOff(AIEventType type, optional pawn EventInstigator)
	{
		Super.TurnOff(type, EventInstigator);
		ChangeDisplay(OffMaterial);
	}
	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
		ChangeMalfunctionEVENT(EventID);
	}
	function ReturnFromMalfunctionning()
	{
		if (DontStopAmbientWhenMalfunc && (TurnOnEvent == AmbientPlaySound))
			NoTurnOnSound = true;

		GotoState('s_DisplayOn');
	}
}

state s_Destructed
{
	function BeginState()
	{
		//log(self @ "s_Destructed");
		// TurnOff called in Super::BeginState()
		if (!bUseStateAsDamaged)
			ChangeDisplay(OffMaterial);
		else
		{
			DefaultScreenMaterial = None;
			ChangeDisplay(, true);
		}
		Super.BeginState();
	}
}

cpptext
{
	virtual void PostBeginPlay();
	virtual UBOOL CollectTextures(TArray<UTexture*> &tex, const FZoneBits *_zonebits);

	 virtual bool HasAdvertisement()
    {
        if (AdSystemData && bAdTexActive)
        {
			return true;
        }

		return false;
    }
}

defaultproperties
{
    ScreenMaterialIndex=1
    OffMaterial=SCX_basic_material'Ingredients_Tex.Sfx.SCX_Default_Black'
    bUseOwnerPower=False
    MalfunctionTime=10.0000000
    bDynSkinOverwrite=True
    InteractionClass=Class'EchelonIngredient.ETriggerInteraction'
}