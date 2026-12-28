class EGameplayObjectLight extends EGameplayObject
	native;


enum eLgtLinkType
{
	LLT_Normal,
	LLT_Inverted,
};

struct native sLinkedLight
{
	var() ELight		Light;
	var() eLgtLinkType	LType;
	var() bool			MakeBase;
};

var(GOLight)	array<sLinkedLight>	LinkedLights;		// Redefined array of all linked lights
var(GOLight)	Actor				LightBeam;
var(GOLight)	bool				bUseOwnerPower;
var(GOLight)	float				FlickeringTime;
var				float				DefaultHeatIntensity;
var				float				InitialHeatIntensity;
var				int					iStatusFlags;


var(Display)(AdSystem) editinline EAdInfoObject AdSystemData; // AdClient info

native(1280) final function TurnLight(bool bOn, AIEventType evenType);

function TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector HitNormal, vector Momentum, EDamageType DamageType, optional int PillTag)
{
	Super.TakeDamage(Damage, EventInstigator, HitLocation, HitNormal, Momentum, DamageType, PillTag);
	if (HitPoints != InitialHitPoints)
		Destructed();
}

//------------------------------------------------------------------------
// Description
//		Turns on and off lights
//------------------------------------------------------------------------
function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
{
	// Manage trigger from SwitchObject
	switch (EventID)
	{
		case 'Activate':
		case 'SwitchOn':
			TurnOn(AI_CHANGED_LIGHT_SWITCHED, EventInstigator);
			break;

		case 'Deactivate':
		case 'SwitchOff':
			TurnOff(AI_CHANGED_LIGHT_SWITCHED, EventInstigator);
			break;

		case 'SwitchDestructed':
			// This looks hacky...
			TurnOff(AI_CHANGED_LIGHT_OUT, EventInstigator);
			GotoState('s_Destructed');
			return;
	}

	Super.Trigger(Other, EventInstigator, EventID);
}

//------------------------------------------------------------------------
// Description
//		Turn off upon pickup
//------------------------------------------------------------------------
function bool NotifyPickup(Controller Instigator)
{
	TurnOff(AI_CHANGED_LIGHT_SWITCHED, Instigator.Pawn);
	return Super.NotifyPickup(Instigator);
}

//------------------------------------------------------------------------
// Description
//		If we explicitely want to turn lights on/off
//------------------------------------------------------------------------
event TurnOn(optional AIEventType type, optional pawn EventInstigator)
{
	//log("TurnOn");
	if (!HasPower())
	{
		//log("NO POWER!!!");
		return;
	}

	// Get default maps HeatIntensity
	if (default.HeatIntensity != 0)
		DefaultHeatIntensity = default.HeatIntensity;
	else
		DefaultHeatIntensity = 0.8f;
	InitialHeatIntensity = 0;

	TurnLight(true, type);
	ObjectState = EObjectState_default;
	bEEVActive = true;

	if (LightBeam != None)
		LightBeam.bHidden = false;

	Instigator = EventInstigator;

	if (type == AI_NONE)
		return;

	//Instigated by the Player
	if (EventInstigator != None && EventInstigator.bIsPlayerPawn)
	{
		if (Owner != None && Owner.InitialState == 's_Off')// Can't be turned on without an Owner (ESwitchObject)
		{
			Level.AddChange(self, type);
		}
		else
		{
			// Take me off list
			RemoveChangedActor();
		}
	}
	//Instigated by the NPC
	else if (EventInstigator == None)//else if (EventInstigator != None && EventInstigator.bIsNPCPawn)
	{
		// Don't ever change this value when object has not been script initialized yet
		// As this will change all other linked lights state
		//log("TurnOn Owner=" @ Owner @ "Owner.InitialState=" @ Owner.InitialState);
		if (Owner != None && Owner.bScriptInitialized && Owner.InitialState == 's_Off')
		{
			Owner.InitialState = 's_On';
		}
	}
}

//------------------------------------------------------------------------
// Description
//		If we explicitely want to turn lights on/off
//------------------------------------------------------------------------
function TurnOff(AIEventType type, optional pawn EventInstigator)
{
	local bool bStateAsChanged;
	//log("TurnOff type" @ type);
	if (ObjectState != EObjectState_off)
		bStateAsChanged = true;
	else
		bStateAsChanged = false;

	DefaultHeatIntensity = 0;
	if (default.HeatIntensity != 0)
		InitialHeatIntensity = default.HeatIntensity;
	else
		InitialHeatIntensity = 0.8f;

	TurnLight(false, type);
	ObjectState = EObjectState_off;
	bEEVActive = false;

	if (LightBeam != None)
		LightBeam.bHidden = true;

	Instigator = EventInstigator;

	if (type == AI_CHANGED_MALFUNCTIONING || type == AI_NONE)
		return;

	//Instigated by Sam
	//log("bStateAsChanged" @ bStateAsChanged @ "EventInstigator" @ EventInstigator @ "Owner" @ Owner @ "Owner.InitialState" @ Owner.InitialState);
	if (bStateAsChanged)
	{
		if ((EventInstigator != None && EventInstigator.bIsPlayerPawn) &&	// Is player
			(Owner == None || Owner.InitialState != 's_Off') ||
			type == AI_CHANGED_LIGHT_OUT)				// Shot off (damaged) or switched off from Owner (SwitchObject)
		{
			Level.AddChange(self, type);
		}
		else
		{
			// Take me off list
			RemoveChangedActor();
		}
	}
}

state s_Destructed
{
	function BeginState()
	{
		Global.TurnOff(AI_CHANGED_LIGHT_OUT, Instigator);
		ObjectState = EObjectState_damaged;
		Super.BeginState();
	}

	// Can't interact with light object anymore
	function TurnOn(AIEventType _Type, optional pawn EventInstigator);
	function TurnOff(AIEventType _Type, optional pawn EventInstigator);

	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
	}
}

state s_Malfunctioning
{
	function EndState()
	{
		local int j;

		//Stop malfunctioning sounds
		for (j = 0; j < StopMalfuncSounds.Length; j++)
			PlaySound(StopMalfuncSounds[j]);

		Super.EndState();
	}

	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		// Manage trigger from SwitchObject
		switch (EventID)
		{
			case 'Activate':
			case 'SwitchOn':
				TurnOn(AI_NONE, EventInstigator);
				break;

			case 'Deactivate':
			case 'SwitchOff':
				ReturnFromMalfunctionning();
				TurnOff(AI_NONE, EventInstigator);
				break;

			case 'SwitchDestructed':
				// This looks hacky...
				TurnOff(AI_CHANGED_LIGHT_OUT, EventInstigator);
				GotoState('s_Destructed');
				break;
		}

		Super.Trigger(Other, EventInstigator, EventID);
	}

begin:
	// Make light flicker for FlickeringTime secs
	// then completely turn off everything
	Sleep(FlickeringTime);
	TurnOff(AI_CHANGED_MALFUNCTIONING, Instigator);

	// Preview flickering for 1 fraction of second at 25 secs
	Sleep(MalfunctionTime - 2 * FlickeringTime - 3);
	TurnOn();
	bEEVActive = false;
	Sleep(0.2);
	TurnOff(AI_CHANGED_MALFUNCTIONING, Instigator);
	Sleep(2.8);

	// Will turn back on flickering 2 secs before switching back to normal state
	// Lights stop flickering when we get out of this state
	TurnOn();
	bEEVActive = false;
}

cpptext
{
	enum eLightFlags
	{
		ELF_On			= 0x00001,
		ELF_Flicker		= 0x00002,
		ELF_Destroyed	= 0x00004,
	};

	virtual void PreBuild();
	virtual void PreBeginPlay();
	virtual void PostBeginPlay();
	virtual void PostPropEditChange(FName ChangedProp);
	virtual void SelectLinked(TArray<AActor*> &LinkedActors);
	virtual UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
	virtual void CheckForErrors();
#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif
	virtual EValidToActorReturn ValidToActor(AActor* actor, INT currentStep=0, UBOOL bCheckLuminosity=true, INT* NextStep=NULL );

	void TurnLight( UBOOL bOn, const AIEventType &eventType );
	void MakeFlicker( UBOOL bOn );
	virtual UBOOL HasPower();
	virtual void SetMalfunctionning( UBOOL bOn );
	virtual void LinkedChangedActor(TArray<AActor*> &LinkedChangedActor, UBOOL bRemovingFromList);

	virtual class CAdClientTargetInterface* GetAdSpot()
    {
        if (AdSystemData)
            return reinterpret_cast<CAdClientTargetInterface*>(AdSystemData->m_SpotPtr);
        return NULL;
    }
    virtual void SetAdSpot(const CAdClientTargetInterface* spotPtr)
    {
        if (AdSystemData)
            AdSystemData->m_SpotPtr = reinterpret_cast<INT>(spotPtr);
    }
    virtual bool IsPublicityTarget()
    {
        if (AdSystemData)
        {
			return true;
        }

		return false;
    }
    virtual bool HasAdvertisement()
    {
        if (AdSystemData)
        {
			return true;
        }

		return false;
    }
    virtual void GetDefaultPubTextureName(const TCHAR*& textureName)
    {
        if (AdSystemData)
            textureName = *AdSystemData->DefaultPubTextureName;
    }
    virtual void GetPublicityTargetName(const TCHAR*& targetName)
    {
        if (AdSystemData)
            targetName = *AdSystemData->PublicityTargetName;
    }
	virtual void AdvertisementDestroyed()
    {
        if(AdSystemData) AdSystemData->Destroy();
        AdSystemData = 0;
    }
}

defaultproperties
{
    bUseOwnerPower=True
    FlickeringTime=2.0000000
    bCheckSum=False
    bEEVActive=True
    bElectricObject=True
    bIgnoreOCP=False
    MalfunctionTime=24.0000000
    bShatterable=True
    bDestroyWhenDestructed=False
}