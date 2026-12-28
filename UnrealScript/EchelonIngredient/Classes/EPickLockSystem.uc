class EPickLockSystem extends EGameplayObject
	native;

#exec OBJ LOAD FILE=..\Sounds\FisherFoley.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Sam.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Keypad.uax

enum eTelemDeviceState
{
	eTELEMSTATE_Idle,
	eTELEMSTATE_Transfering,
	eTELEMSTATE_Transferred,
};

enum eTelemLedAction
{
	eTELEMACT_On,
	eTELEMACT_Off,
	eTELEMACT_Toggle,
};

// pick lock variable
var int					CurrentPin;
var ePickLockQuadrant	CurrentQuadrant;
var float				PrevF, PrevS;
var float				fTimeElapsedInQuadrant;
var int					TiltInQuadrant;
var EPlayerController	PickLocker;

// Mirror picklock info from picked object
var stPickLockInfo		PickLockSetting;

// Telemetric
var int					C_LIGHT_LINK,
						C_LIGHT_TRANSFER,
						C_LIGHT_READY;
var bool				bUseTelemetric;
var eTelemDeviceState	eDeviceState;
var int					iBlinkTimes;

var float				PickLockTimer;

var Sound StartLockPick;
var Sound ReleasePine;
var Sound FindPine;
var Sound TryLockPick;
var Sound OpenLock;

struct native stLockPickMeshBone
{
	var() EGameplayObject		Object;
	var() editconst name		Bone;
	var() editconst StaticMesh	Mesh;
};

var() editconst array<stLockPickMeshBone>	LinkedParts;
var() editconst stLockPickMeshBone			TelemetricBase,
											TelemetricMale,
											TelemetricFemale;

//------------------------------------------------------------------------
// Description
//		Move picks around
//------------------------------------------------------------------------
function MoveAxis(float aUpDown, float aLeftRight)
{
	local ePickLockQuadrant Quadrant;
	Quadrant = FindCurrentQuadrant(aUpDown, aLeftRight);

	//
	// No movement upon restarting telemetric
	if (bUseTelemetric && eDeviceState == eTELEMSTATE_Transfering && CurrentPin == 5)
	{
		//log("no control");
		return;
	}

	// if we moved the pick in the same quadrant
	//log("PrevF" @ PrevF @ "aUpDown" @ aUpDown @ "PrevS" @ PrevS @ "aLeftRight" @ aLeftRight @ "MoveThreshold" @ PickLockSetting.MoveThreshold);
	if (Quadrant == CurrentQuadrant && Abs(PrevF - aUpDown) + Abs(PrevS - aLeftRight) > PickLockSetting.MoveThreshold)
	{
		// Send event
		Tilt(Quadrant, aUpDown, aLeftRight);
	}
	// if we moved in a different Quadrant
	else if (Quadrant != CurrentQuadrant)
	{
		//Log("Changing to quadrant:" @ getenum(enum'ePickLockQuadrant', Quadrant));
		if (bUseTelemetric && Quadrant != PL_None && eDeviceState == eTELEMSTATE_Transfering)
		{
			//log("ABORT" @ GetStateName());
			bInterpolating = true;
			GotoState('s_Idle');
			return;
		}

		// Set current quadrant
		CurrentQuadrant = Quadrant;

		// Send event
		ChangeQuadrant(Quadrant);
	}
}

function ePickLockQuadrant FindCurrentQuadrant(float aUpDown, float aLeftRight)
{
	// Joshua - The thumbstick quadrants for all inputs. On the keyboard, EnhancedSCCT turns the move keys into the stick
	// while picking, so the input is the same on every machine in co-op.
	if (aUpDown > 0 && aLeftRight < 0)
		return PL_UpLeft;
	else if (aUpDown > 0 && aLeftRight > 0)
		return PL_UpRight;
	else if (aUpDown < 0 && aLeftRight < 0)
		return PL_DownLeft;
	else if (aUpDown < 0 && aLeftRight > 0)
		return PL_DownRight;
	else if (aUpDown == 0 && aLeftRight == 0)	// only change to None when in full center
		return PL_None;
	else										// no quadrant change if border lines
		return CurrentQuadrant;

	// LPS: Taken from Pandora PC
	// For the PC, we want a single direction to avoid the wiggling on the keyboard.
	// UpLeft == up, UpRigth == right, DownLeft == left, DownRight == right
//	if (aUpDown > 0.99)
//		return PL_UpLeft; // up
//	else if (aLeftRight > 0.99)
//		return PL_UpRight; // right
//	else if (aLeftRight < -0.99)
//		return PL_DownLeft; // left
//	else if (aUpDown < -0.99)
//		return PL_DownRight; // down
//	else if (abs(aUpDown) == 1 && abs(aLeftRight) == 1)	// 2 keys are pressed, invalid selection
//		return PL_None;
//	else										// no quadrant change if border lines
//		return CurrentQuadrant;
}

//------------------------------------------------------------------------
// Description
//		Playing in the same quadrant
//------------------------------------------------------------------------
function Tilt(ePickLockQuadrant Q, float UpDown, float LeftRight);

//------------------------------------------------------------------------
// Description
//		Changing quadrant ..
//------------------------------------------------------------------------
function ChangeQuadrant(ePickLockQuadrant Q);

//------------------------------------------------------------------------
// Description
//		Victory over CurrentPin, switch to next
//------------------------------------------------------------------------
function ClickNext()
{
	local name Anim;
	//Log("s_PickLocking::ClickNext Pin Down:" $ CurrentPin + 1);

	if (CurrentPin == 0 || PickLockSetting.Combinaison[CurrentPin - 1] == PL_None)
	{
		PickLocker.Pawn.PlaySound(ReleasePine, SLOT_Interface);
		GotoState('s_Picked');
	}
	else
	{
		switch (CurrentPin)
		{
			case 1: Anim = 'Nt1'; break;
			case 2: Anim = 'Nt2'; break;
			case 3: Anim = 'Nt3'; break;
			case 4: Anim = 'Nt4'; break;
			case 5: Anim = 'Nt5'; break;
		}
		PlayAnim(Anim, , 0.05);

		// Get down to new pin
		CurrentPin--;

		PickLocker.Pawn.PlaySound(ReleasePine, SLOT_Interface);

		// Start transfering data to receiver
		if (bUseTelemetric)
			Synch();
		GotoState('s_Idle', 'NoReset');
	}
}

event SwitchLed(int lightID, eTelemLedAction eAction)
{
	local EchelonLevelInfo linfo;
	linfo = EchelonLevelInfo(Level);

	//log("    Led id:" $ lightid @ "action:" $ GetEnum(enum'eTelemLedAction', eAction));

	switch (eAction)
	{
		case eTELEMACT_On:
			TelemetricBase.Object.Skins[lightID] = linfo.Led_Green_ON;
			break;

		case eTELEMACT_Off:
			if (lightid == C_LIGHT_READY)
				TelemetricBase.Object.Skins[lightID] = linfo.Led_Red_ON;
			else
				TelemetricBase.Object.Skins[lightID] = linfo.Led_Green_OFF;
			break;

		case eTELEMACT_Toggle:
			if (TelemetricBase.Object.Skins.Length <= lightID ||
				TelemetricBase.Object.Skins[lightID] == linfo.Led_Green_OFF)
				TelemetricBase.Object.Skins[lightID] = linfo.Led_Green_ON;
			else
				TelemetricBase.Object.Skins[lightID] = linfo.Led_Green_OFF;
			break;
	}
}

function Synch()
{
	//Log("Synch");
	// Not ready
	SwitchLed(C_LIGHT_READY, eTELEMACT_Off);
	// Turn on transfer light
	SwitchLed(C_LIGHT_TRANSFER, eTELEMACT_On);
	// Reset counter
	iBlinkTimes = 0;

	eDeviceState = eTELEMSTATE_Transfering;
	SetTimer(0.5, true);
}

function ResetLeds()
{
	//Log("ResetLeds");
	// Ready
	SwitchLed(C_LIGHT_READY, eTELEMACT_On);
	// Waiting for synch
	SwitchLed(C_LIGHT_TRANSFER, eTELEMACT_Off);
}

function Timer()
{
	//log("Timer" @ iBlinkTimes @ getenum(enum'eTelemDeviceState', eDeviceState));
	// If currently transfering to receiver
	if (eDeviceState == eTELEMSTATE_Transfering)
	{
		// Toggle on/off transfer light
		SwitchLed(C_LIGHT_TRANSFER, eTELEMACT_Toggle);

		// Increment each Timer
		iBlinkTimes++;
		if (iBlinkTimes <= 10)
			return;

		//
		// Transfer completed to receiver
		//

		// Reset leds
		ResetLeds();
		// Change state to idle
		eDeviceState = eTELEMSTATE_Idle;
		// Reset timer
		SetTimer(0, false);

		PlaySound(Sound'SCX_KeyPad.Play_Sfx_KeypadButton_1', SLOT_Interface);
	}
}

auto state s_Idle
{
	function ChangeQuadrant(ePickLockQuadrant Q)
	{
		if (Q == PickLockSetting.Combinaison[CurrentPin])
			GotoState('s_PickLocking');
	}

Begin:
	// Reset anim only when spawned or from InitInteraction
	Log("ResetAnim to Neutral");
	CurrentPin = 5;
	PickLockTimer = Level.TimeSeconds;
	// Dual lock leds
	ResetLeds();
	// Use this to say - hey synch now!
	if (bInterpolating)
		Synch();
	PlayAnim('Neutral');
NoReset:
}

state s_PickLocking
{
	function BeginState()
	{
//		Log("s_PickLocking::BeginState Valid pin[" $ CurrentPin + 1 $ "] found ...");

		if (PickLocker != None)
		{
//			log("picklockrumble=" $ PickLocker);
			PickLocker.RumbleShake(0.05f, 1.f, 0.0);
		}

		// Reset quadrant values
		TiltInQuadrant			= 0;
		fTimeElapsedInQuadrant	= 0;
	}

	function Tick(float DeltaTime)
	{
		fTimeElapsedInQuadrant += DeltaTime;

		Global.Tick(DeltaTime);

		if ((Level.TimeSeconds - PickLockTimer) > 8.0f)
		{
			PickLockTimer = Level.TimeSeconds;
			if (!Level.bMultiplayerMap)
				PickLocker.Pawn.PlaySound(Sound'SCX_Barks_Sam.Play_random_Sam_Man_LockLong', SLOT_Barks);
		}

		// After [TimePerQuadrant] sec. in this quadrant and [TiltInQuadrant] Tilt, change to next
		//Log("s_PickLocking::Tick" @ DeltaTime @ fTimeElapsedInQuadrant @ TiltInQuadrant);
		if (fTimeElapsedInQuadrant >= PickLockSetting.TimePerQuadrant && TiltInQuadrant > PickLockSetting.TiltPerQuadrant)
			ClickNext();
	}

	function Tilt(ePickLockQuadrant Q, float UpDown, float LeftRight)
	{
		local name Anim;

		// Can't tilt until animation is done - gives much better results
		if (IsAnimating())
			return;
//		Log("s_PickLocking::Tilt same quadrant:" $ getenum(enum'ePickLockQuadrant', CurrentQuadrant) $ " tilt:" $ TiltInQuadrant $ " time:" $ fTimeElapsedInQuadrant $ " u/d:" $ UpDown $ " l/r:" $ LeftRight);

		if (PickLocker != None)
		{
//			log("picklockrumble=" $ PickLocker);
			PickLocker.RumbleShake(0.05f, FRand() / 5.f, 0.0);
		}

		// Save current values
		PrevF = UpDown; PrevS = LeftRight;

		// Add a tilt in same quadrant
		TiltInQuadrant++;

		PickLocker.Pawn.PlaySound(FindPine, SLOT_Interface);

		if (!PickLocker.Pawn.IsPlaying(TryLockPick))
		{
			PickLocker.Pawn.PlaySound(TryLockPick, SLOT_Interface, 0.0, FADE_LINEAR);
		}

		switch (CurrentPin)
		{
			case 0: Anim = 'Pin1'; break;
			case 1: Anim = 'Pin2'; break;
			case 2: Anim = 'Pin3'; break;
			case 3: Anim = 'Pin4'; break;
			case 4: Anim = 'Pin5'; break;
			case 5: Anim = 'Pin6'; break;
		}

		PlayAnim(Anim);
	}

	function ChangeQuadrant(ePickLockQuadrant Q)
	{
		//log("s_PickLocking::ChangeQuadrant" @ getenum(enum'ePickLockQuadrant', Q));
		GotoState('s_Idle', 'NoReset');
	}
}

state s_Picked
{
	function BeginState()
	{
		//Log("s_Picked::BeginState SUCCESS OVER LOCK");
		PickLocker.Pawn.AddSoundRequest(OpenLock, SLOT_Interface, 0.55f);
		PlayAnim('Open');

		// Unlock object as soon as picked
		Interaction.Interact(PickLocker);
	}

	function AnimEnd(optional int Channel)
	{
		Interaction.PostInteract(PickLocker);
	}
}
/*
function Tick(float DeltaTime)
{
	screenlog("*****************************************************************************");
	screenlog(self);
	screenlog("CurrentPin:" $ CurrentPin);
	screenlog("CurrentQuadrant:" $ getenum(enum'ePickLockQuadrant', CurrentQuadrant));
	screenlog("WantedQuadrant:" $ getenum(enum'ePickLockQuadrant', PickLockSetting.Combinaison[CurrentPin]));
	screenlog("base:" @ base);
	screenlog("bHidden:" @ bHidden);
	screenlog("bRenderAtEndOfFrame:" @ bRenderAtEndOfFrame);
	screenlog("state:" @ getenum(enum'eTelemDeviceState', eDeviceState));
	screenlog("blinks:" @ iBlinkTimes);
	screenlog("*****************************************************************************");
}
*/
cpptext
{
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	void Init( AEPlayerController *instigator, const AActor *object, const FstPickLockInfo &info, UBOOL bTelemetric=false );
	void CreatePart( FstLockPickMeshBone *link, UBOOL bSetMesh );
	virtual void CustomizeViewPosRot( FVector &relPos, FRotator &relRot );
}

defaultproperties
{
    PickLockSetting=(Combinaison[0]=PL_UpLeft,Combinaison[1]=PL_UpLeft,Combinaison[2]=PL_UpLeft,Combinaison[3]=PL_UpLeft,Combinaison[4]=PL_UpLeft,Combinaison[5]=PL_UpLeft,TimePerQuadrant=0.000000,TiltPerQuadrant=0,MoveThreshold=0.000000)
    C_LIGHT_LINK=7
    C_LIGHT_READY=1
    StartLockPick=Sound'FisherFoley.Play_FisherStartlockPick'
    ReleasePine=Sound'FisherFoley.Play_FisherReleasePine'
    FindPine=Sound'FisherFoley.Play_FisherFindPine'
    TryLockPick=Sound'FisherFoley.Play_Random_FisherTryLockPick'
    OpenLock=Sound'FisherFoley.Play_FisherOPenLock'
    LinkedParts(0)=(Object=None,Bone="SCX_Barrel",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_Barrel')
    LinkedParts(1)=(Object=None,Bone="SCX_Case",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_Case')
    LinkedParts(2)=(Object=None,Bone="SCX_PickDown",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PickDown')
    LinkedParts(3)=(Object=None,Bone="SCX_PickUp",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PickUp')
    LinkedParts(4)=(Object=None,Bone="SCX_PinDown_1",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinDown_1')
    LinkedParts(5)=(Object=None,Bone="SCX_PinDown_2",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinDown_2')
    LinkedParts(6)=(Object=None,Bone="SCX_PinDown_3",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinDown_3')
    LinkedParts(7)=(Object=None,Bone="SCX_PinDown_4",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinDown_4')
    LinkedParts(8)=(Object=None,Bone="SCX_PinDown_5",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinDown_5')
    LinkedParts(9)=(Object=None,Bone="SCX_PinDown_6",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinDown_6')
    LinkedParts(10)=(Object=None,Bone="SCX_PinUp_1",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinUp_1')
    LinkedParts(11)=(Object=None,Bone="SCX_PinUp_2",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinUp_2')
    LinkedParts(12)=(Object=None,Bone="SCX_PinUp_3",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinUp_3')
    LinkedParts(13)=(Object=None,Bone="SCX_PinUp_4",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinUp_4')
    LinkedParts(14)=(Object=None,Bone="SCX_PinUp_5",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinUp_5')
    LinkedParts(15)=(Object=None,Bone="SCX_PinUp_6",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_LP_PinUp_6')
    TelemetricBase=(Object=None,Bone="SCX_Case",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_DualLockPick')
    TelemetricMale=(Object=None,Bone="SCX_Barrel",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_DualLockpick_F')
    TelemetricFemale=(Object=None,Bone="SCX_Barrel",Mesh=StaticMesh'Ingredients_obj.LockPick.SCX_DualLockpick_M')
    bCheckSum=False
    bIgnoreStasis=True
    bUseCollision=False
    DrawType=DT_Mesh
    Mesh=SkeletalMesh'Ingredients_skel.LockPick'
    InteractionClass=Class'EchelonIngredient.EPickLockInteraction'
}
