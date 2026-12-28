class EComputerSystem extends EGameplayObject
	native;

struct native sBootSequence
{
	var() Material	Screen;
	var() Sound		Sound;
	var() float		Time;
};

var(Computer)(Parts) EGameplayObject		Mouse;
var(Computer)(Parts) EGameplayObjectDisplay	Monitor;
var(Computer)(Parts) EGameplayObject		Keyboard;
var(Computer)		 float					PowerSaveAfter;
var(Computer)		 Material				ScreenSaver;
var(Computer)		 array<sBootSequence>	BootSequences;
var(Computer)		 bool					bNoShutDown,
											bNoKbrdAnimation,
											bAlwaysInteractive;
var(Computer)(Laptop)bool					bIsLaptop;
var(Computer)(Laptop)int					ScreenMaterialIndex;
var(Computer)(Laptop)Material				OffMaterial,			// Defaults to black
											MalfunctionMaterial;
var(Computer)(Laptop)bool					bUseStateAsDamaged;
var(Computer)(Link)	 array<Actor>			LinkedObjects;

var(Computer)(Hacking) export editinline array<ComputerAccessComponent>	NormalAccess;
var(Computer)(Hacking) export editinline array<ComputerAccessComponent>	SecureAccess;

var(Display)(AdSystem) editinline EAdInfoObject AdSystemData; // AdClient info

var int				CurrentBootSequence;
var bool			bSecureAccessUnlocked;

native(1654) final function StopMusics();

function Destructed()
{
	// Remove all skin reference
	WakeUp();
	ChangeMonitor(, true, true);

	// Kill all link
	Keyboard = None;
	Monitor = None;
	Mouse = None;

	Super.Destructed();
}
function ChangeMonitor(optional Material newMaterial, optional bool bClear, optional bool bForceNoImage, optional bool bAdTex)
{
	if (Monitor != None)
	{
		Monitor.bForceNoImage = bForceNoImage;
		Monitor.ChangeDisplay(newMaterial, bClear, bAdTex);
	}
	if (bIsLaptop)
	{
		if (bClear)
			Skins.Remove(0, Skins.Length);
		if (bForceNoImage && !bUseStateAsDamaged)
			Skins[ScreenMaterialIndex] = OffMaterial;
		else if (newMaterial != None)
			Skins[ScreenMaterialIndex] = newMaterial;
	}
}

function WakeUp()
{
	//Log("wake up");

	// Remove screen saver
	ChangeMonitor(, true);
}

function PowerSave()
{
	//Log("power save");

	// Activate screen saver
	ChangeMonitor(ScreenSaver, , , true);
}

function bool Boot()
{
	//Log("Boot");
	if (CurrentBootSequence >= BootSequences.Length ||
		BootSequences[CurrentBootSequence].Screen == None ||
		BootSequences[CurrentBootSequence].Time == 0)
		return false;

	ChangeMonitor(BootSequences[CurrentBootSequence].Screen);

	return true;
}

function ReceiveMessage(EGameplayObject Sender, EGOMsgEvent Event)
{
	// If shooting monitor, wake me up & unlink
	if (Sender == Monitor && (Event == GOEV_Destructed || Event == GOEV_TakeDamage))
	{
		WakeUp();
		Monitor = None;
	}

	// Try to pass msg to owner
	Super.ReceiveMessage(Sender, Event);
}


function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
{
	local int i;

	//log("EComputerSystem function Trigger." @ EventID);
	if (EventID != 'TurnComputerOn' && EventID != 'TurnComputerOff')
		Super.Trigger(Other, EventInstigator, EventID);

	if (EventID == 'Activate' || EventID == 'Deactivate')
	{
		for (i = 0; i < LinkedObjects.Length; ++i)
			LinkedObjects[i].Trigger(self, None, EventID);
	}

	if (EventID == 'TurnComputerOff')
	{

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
	else if (EventID == 'TurnComputerOn')
	{
		PlaySound(AttackTurnOn, SLOT_SFX);
		if (bStaticMasking)
			AddSoundRequest(TurnOnEvent, SLOT_SFX, AttackDelay, GetdBValueFromIntensity(MaskingIntensity), true);
		else
			AddSoundRequest(TurnOnEvent, SLOT_SFX, AttackDelay);

		SwitchState = true;

		if (TurnOnEvent == None)
			bOff = false;
	}
}

state() s_Off
{
	Ignores Malfunction;

	function BeginState()
	{
		//Log("s_Off");
		bEEVActive = false;
		HeatIntensity = 0.f;

		// Turn off monitor
		ChangeMonitor(, true, true);

		//Stop Sounds if they are playing
		StopMusics();

		if ((InitialState == 's_Off') && Keyboard != None)
		{
			Keyboard.RemoveChangedActor();
		}
		else if ((InitialState == '' || InitialState == 's_InUse') && Keyboard != None)
		{
			Level.AddChange(Keyboard, AI_CHANGED_DEVICE_OFF);
		}
	}
	function EndState()
	{
		bEEVActive = true;
	}

	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		//log("EComputerSystem state s_Off function Trigger.");
		Global.Trigger(Other, EventInstigator, EventID);
		if (EventID == 'TurnComputerOn' && HasPower())
			GotoState('s_Boot');
	}
}

state s_Boot
{
	function BeginState()
	{
		//Log("s_Boot");
		HeatIntensity = default.HeatIntensity;
		if ((InitialState == '' || InitialState == 's_InUse') && Keyboard != None)
		{
			Keyboard.RemoveChangedActor();
		}
		else if (InitialState == 's_Off' && Keyboard != None)
		{
			Level.AddChange(Keyboard, AI_CHANGED_DEVICE_ON);
		}
	}
	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		//log("EComputerSystem state s_Boot function Trigger.");
		Global.Trigger(Other, EventInstigator, EventID);
		if (EventID == 'TurnComputerOff')
			GotoState('s_Off');
	}

Begin:
	CurrentBootSequence = -1;

NextBootSequence:
	CurrentBootSequence++;
	if (Boot())
	{
		PlaySound(BootSequences[CurrentBootSequence].Sound);
		Sleep(BootSequences[CurrentBootSequence].Time);
		Goto('NextBootSequence');
	}
	else
	{
		GotoState('s_Idle', 'Touch');
	}
}

state() s_InUse
{
	function BeginState()
	{
		//Log("s_InUse");
		HeatIntensity = default.HeatIntensity;
	}

	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		//log("EComputerSystem state s_InUse function Trigger.");
		Global.Trigger(Other, EventInstigator, EventID);
		if (EventID == 'TurnComputerOff')
			GotoState('s_Off');
		else
			GotoState('s_Idle', 'Touch');
	}

Begin:
	WakeUp();
}

auto state s_Idle
{
	function BeginState()
	{
		//log("s_Idle");
		HeatIntensity = default.HeatIntensity;
	}

	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		//log("EComputerSystem state s_Idle function Trigger.");
		Global.Trigger(Other, EventInstigator, EventID);
		if (EventID == 'TurnComputerOff' || EventID == 'TriggedByAI')
			GotoState('s_Off');
		else if (EventID == 'AIUse')
			GotoState('s_InUse');
		else
			GotoState(, 'Touch');
	}

	function ReceiveMessage(EGameplayObject Sender, EGOMsgEvent Event)
	{
		// If shooting mouse, wake me up
		if (Sender == Mouse && (Event == GOEV_TakeDamage || Event == GOEV_Destructed))
			GotoState(, 'Touch');

		// If interacting or shooting keyboard, wake me up
		if (Sender == Keyboard)
			GotoState(, 'Touch');

		// Try to pass msg to owner
		Global.ReceiveMessage(Sender, Event);
	}

	function Timer()
	{
		PowerSave();
	}

Touch:
	WakeUp();
	SetTimer(PowerSaveAfter, false);
	Stop;

Begin:
	Timer();
}

state s_Malfunctioning
{
	function BeginState()
	{
		Super.BeginState();
		if (Monitor != None)
			Monitor.Malfunction();
		if (bIsLaptop)
			ChangeMonitor(MalfunctionMaterial);

		if (Mouse != None)
			Mouse.Malfunction();
		if (Keyboard != None)
			Keyboard.Malfunction();
	}
	function EndState()
	{
		Super.EndState();
		if (Monitor != None)
			Monitor.ReturnFromMalfunctionning();
		if (Mouse != None)
			Mouse.ReturnFromMalfunctionning();
		if (Keyboard != None)
			Keyboard.ReturnFromMalfunctionning();
	}
	function ReturnFromMalfunctionning()
	{
		GotoState('s_Idle', 'Touch');
	}
}

cpptext
{
	virtual void PreBeginPlay();
	virtual void PostScriptDestroyed();
	virtual void CheckForErrors();
	virtual void EEVed( const eEEVActions &action, APlayerController *epc );
	virtual void EEVAborted( APlayerController *epc );
	virtual void Hacked( const eGOMsgEvent &event, AEPlayerController *hacker );
	virtual void SetPower( UBOOL bOn, APawn *pawnInstigator );
	virtual void Destructed();
	virtual void ReplaceActorWithNewActor(AActor* Actor, AActor* NewActor);
	virtual UBOOL CollectTextures(TArray<UTexture*> &tex, const FZoneBits *_zonebits = NULL);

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
        if (AdSystemData && bIsLaptop)
            return true;

        return false;
    }
    virtual bool HasAdvertisement()
    {
        if (AdSystemData && bIsLaptop)
			return true;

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
    PowerSaveAfter=15.000000
    OffMaterial=SCX_basic_material'Ingredients_Tex.Sfx.SCX_Default_Black'
    eEEVAction=eEEVActions_RemoteAccess
    eHackingLevel=HDIFF_1
    bEEVActive=True
    bElectricObject=True
    bIgnoreOCP=False
    HeatIntensity=0.300000
    InteractionClass=Class'EchelonIngredient.EComputerInteraction'
}
