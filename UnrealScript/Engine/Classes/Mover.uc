//=============================================================================
// The moving brush class.
// This is a built-in Unreal class and it shouldn't be modified.
// Note that movers by default have bNoDelete==true.  This makes movers and their default properties
// remain on the client side.  If a mover subclass has bNoDelete=false, then its default properties must
// be replicated
//=============================================================================
class Mover extends Actor
	native;

// How the mover should react when it encroaches an actor.
var() enum EMoverEncroachType
{
	ME_StopWhenEncroach,	// Stop when we hit an actor.
	ME_ReturnWhenEncroach,	// Return to previous position when we hit an actor.
	ME_CrushWhenEncroach,   // Crush the poor helpless actor.
	ME_IgnoreWhenEncroach,  // Ignore encroached actors.
} MoverEncroachType;

// How the mover moves from one position to another.
var() enum EMoverGlideType
{
	MV_MoveByTime,			// Move linearly.
	MV_GlideByTime,			// Move with smooth acceleration.
} MoverGlideType;

// What classes can bump trigger this mover
var() enum EBumpType
{
	BT_PlayerBump,		// Can only be bumped by player.
	BT_PawnBump,		// Can be bumped by any pawn
	BT_AnyBump,			// Can be bumped by any solid actor
} BumpType;

//-----------------------------------------------------------------------------
// Keyframe numbers.
var() byte       KeyNum;           // Current or destination keyframe.
var byte         PrevKeyNum;       // Previous keyframe.
var() const byte NumKeys;          // Number of keyframes in total (0-3).
var() const byte WorldRaytraceKey; // Raytrace the world with the brush here.
var() const byte BrushRaytraceKey; // Raytrace the brush here.

//-----------------------------------------------------------------------------
// Movement parameters.
var() float      MoveTime;         // Time to spend moving between keyframes.
var() float      StayOpenTime;     // How long to remain open before closing.
var() float      OtherTime;        // TriggerPound stay-open time.
var() int        EncroachDamage;   // How much to damage encroached actors.

//-----------------------------------------------------------------------------
// Mover state.
var() bool       bTriggerOnceOnly; // Go dormant after first trigger.
var() bool       bSlave;           // This brush is a slave.
var() bool		 bUseTriggered;		// Triggered by player grab
var() bool		 bDamageTriggered;	// Triggered by taking damage
var() name       PlayerBumpEvent;  // Optional event to cause when the player bumps the mover.
var() name       BumpEvent;			// Optional event to cause when any valid bumper bumps the mover.
var   actor      SavedTrigger;      // Who we were triggered by.
var() float		 DamageThreshold;	// minimum damage to trigger
var	  int		 numTriggerEvents;	// number of times triggered ( count down to untrigger )
var	  Mover		 Leader;			// for having multiple movers return together
var	  Mover		 Follower;
var() float		 DelayTime;			// delay before starting to open

// ***********************************************************************************************
// * BEGIN UBI MODIF mlaforce  - All audio stuff modified in this file are UBI MODIFS!!!
// ***********************************************************************************************
//-----------------------------------------------------------------------------
// Audio.
var(MoverSounds) SoundData sound        OpeningSound;			  // When start opening.
var(MoverSounds) SoundData sound        OpenedSound;			  // When finish opening
var(MoverSounds) SoundData sound        OpeningStealthSound;			 // When start opening; stealth mode
var(MoverSounds) SoundData sound        ClosedSound;			  // When finish closing.
var(MoverSounds) SoundData sound        ClosingSound;			  // Useful only for sliding doors
var(MoverSounds) SoundData sound        LockedSound;			  // When the door is locked
var()			 SoundData bool       bQuietMover; //when set to true, the mover won't make AI Noise
// ***********************************************************************************************
// * END UBI MODIF mlaforce
// ***********************************************************************************************

//-----------------------------------------------------------------------------
// Internal.
var vector       KeyPos[8];
var rotator      KeyRot[8];
var vector       BasePos, OldPos, SavedPos;
var rotator      BaseRot, OldRot, SavedRot;
var           float       PhysAlpha;       // Interpolating position, 0.0-1.0.
var           float       PhysRate;        // Interpolation rate per second.

// wfq : the name list should be removed after all the maps are updated.
var(Display) Light	PerPixelLightsList[4];
var(Display) bool	bDisablePerPixelLights;
var(Display) editinlineuse Texture Environment;
var(Display) byte EnvironmentBrightness;
var(Display) byte HDRBrightness;

// AI related
var       NavigationPoint  myMarker;
var		  bool			bOpening, bDelaying;
var		  bool			bClosed;	// mover is in closed position, and no longer moving
var		  bool			bNoLooping;	// Hack for elevator
// ***********************************************************************************************
// * BEGIN UBI MODIF adesjardins
// ***********************************************************************************************
var(AI)(TriggerDynamicEvent)	ETriggingType	TriggingType;
var(AI)(TriggerDynamicEvent)	Name			DynamicEventName;
var(AI)							bool			bAddToChangedActorList;	//If true, when the mover is going to move, this mover is going to be add in the ChangedActorList
var(AI)							actor			GoToActorToInvestigate; //The location the NPC will go if he sees the mover moving.
// ***********************************************************************************************
// * END UBI MODIF adesjardins
// ***********************************************************************************************

function Timer()
{
	if (Velocity != vect(0, 0, 0))
		return;
}

//-----------------------------------------------------------------------------
// Movement functions.

event vector GetBasePos()
{
	if (Base == None)
		return BasePos;
	else
		return Base.ToWorld(SavedPos);
}


// Interpolate to keyframe KeyNum in Seconds time.
final function InterpolateTo(byte NewKeyNum, float Seconds)
{
	NewKeyNum = Clamp(NewKeyNum, 0, ArrayCount(KeyPos) - 1);
	if (NewKeyNum == PrevKeyNum && KeyNum != PrevKeyNum)
	{
		// Reverse the movement smoothly.
		PhysAlpha = 1.0 - PhysAlpha;
		OldPos	  = GetBasePos() + KeyPos[KeyNum];
		OldRot    = BaseRot + KeyRot[KeyNum];
	}
	else
	{
		// Start a new movement.
		OldPos    = Location;
		OldRot    = Rotation;
		PhysAlpha = 0.0;
	}

	// Setup physics.
	SetPhysics(PHYS_MovingBrush);
	bInterpolating   = true;
	PrevKeyNum       = KeyNum;
	KeyNum			 = NewKeyNum;
	PhysRate         = 1.0 / FMax(Seconds, 0.005);
}

// Set the specified keyframe.
final function SetKeyframe(byte NewKeyNum, vector NewLocation, rotator NewRotation)
{
	KeyNum         = Clamp(NewKeyNum, 0, ArrayCount(KeyPos) - 1);
	KeyPos[KeyNum] = NewLocation;
	KeyRot[KeyNum] = NewRotation;
}

// Interpolation ended.
event KeyFrameReached()
{
	local byte OldKeyNum;

	OldKeyNum  = PrevKeyNum;
	PrevKeyNum = KeyNum;
	PhysAlpha  = 0;

	if (bNoLooping)
		return;

	// If more than two keyframes, chain them.
	if (KeyNum > 0 && KeyNum < OldKeyNum)
	{
		// Chain to previous.
		InterpolateTo(KeyNum - 1, MoveTime);
	}
	else if (KeyNum < NumKeys - 1 && KeyNum > OldKeyNum)
	{
		// Chain to next.
		InterpolateTo(KeyNum + 1, MoveTime);
	}
}

//-----------------------------------------------------------------------------
// Mover functions.

// Handle when the mover finishes closing.
function FinishedClosing()
{
	// Update sound effects.
	local int iSoundNb;
	local int i;

	PlaySound(ClosedSound, SLOT_SFX);

	// Notify our triggering actor that we have completed.
	if (SavedTrigger != None)
		SavedTrigger.EndEvent();
	SavedTrigger = None;
	Instigator = None;
	If (MyMarker != None)
		MyMarker.MoverClosed();
	bClosed = true;
	// ***********************************************************************************************
	// * BEGIN UBI MODIF adesjardins
	// ***********************************************************************************************
	if (TriggingType == TriggerAfterClosing && DynamicEventName != '')
	{
		Level.TriggerDynamicEvent(DynamicEventName);
	}
	// ***********************************************************************************************
	// * END UBI MODIF adesjardins
	// ***********************************************************************************************
}

// Handle when the mover finishes opening.
function FinishedOpening()
{
	local int i;

	bOpening = false;

	PlaySound(OpenedSound, SLOT_SFX);

	// Trigger any chained movers.
	TriggerEvent(Event, Self, Instigator);

	If (MyMarker != None)
		MyMarker.MoverOpened();
	// ***********************************************************************************************
	// * BEGIN UBI MODIF adesjardins
	// ***********************************************************************************************
	if (TriggingType == TriggerAfterOpening && DynamicEventName != '')
	{
		Level.TriggerDynamicEvent(DynamicEventName);
	}
	// ***********************************************************************************************
	// * END UBI MODIF adesjardins
	// ***********************************************************************************************
}

// Open the mover.
function DoOpen()
{
	bOpening = true;
	bDelaying = false;

	if (OpeningSound != None)
		FlushRequests();

	InterpolateTo(1, MoveTime);

	//Notify AI that something is moving
	if (bAddToChangedActorList)
	{
		Level.AddChange(self, AI_CHANGED_OBJECT);
	}
}

// Close the mover.
function DoClose()
{
	bOpening = false;
	bDelaying = false;
	InterpolateTo(Max(0, KeyNum - 1), MoveTime);
// ***********************************************************************************************
// * BEGIN UBI MODIF mlaforce
// ***********************************************************************************************
	PlaySound(ClosingSound, SLOT_SFX);
// ***********************************************************************************************
// * END UBI MODIF mlaforce
// ***********************************************************************************************
	UntriggerEvent(Event, self, Instigator);
}

//-----------------------------------------------------------------------------
// Engine notifications.

// When mover enters gameplay.
function BeginPlay()
{
	local rotator R;

	// Init key info.
	Super.BeginPlay();
	KeyNum         = Clamp(KeyNum, 0, ArrayCount(KeyPos) - 1);
	PhysAlpha      = 0.0;

	// Set initial location.
	Move(BasePos + KeyPos[KeyNum] - Location);

	// Initial rotation.
	SetRotation(BaseRot + KeyRot[KeyNum]);
}

// Immediately after mover enters gameplay.
function PostBeginPlay()
{
	Leader = self;

	//Dynamic obstacle avoidance
	if (bDynamicAvoidance && (ColFlagNPC == ECF_Block || ColFlagNPC == ECF_BlockCP))
		Level.NavObstacles[Level.NavObstacles.Length] = self;

	Super.PostBeginPlay();
// ***********************************************************************************************
// * END UBI MODIF
// ***********************************************************************************************
}

function MakeGroupStop()
{
	// Stop moving immediately.
	bInterpolating = false;
	GotoState(, '');

	if (Follower != None)
		Follower.MakeGroupStop();
}

function MakeGroupReturn(Actor Other)
{
	// Abort move and reverse course.
	bInterpolating = false;
	if (KeyNum < PrevKeyNum)
		GotoState(, 'Open');
	else
		GotoState(, 'Close');

	if (Follower != None)
		Follower.MakeGroupReturn(self);
}

// Return true to abort, false to continue.
function bool EncroachingOn(actor Other)
{
	if ((Pawn(Other) != None) && (Pawn(Other).Controller == None))
	{
		Other.TakeDamage(10000, None, Other.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Crush);
		return false;
	}

	// Damage the encroached actor.
	if (EncroachDamage != 0)
		Other.TakeDamage(EncroachDamage, Instigator, Other.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Crush);

	// Stop, return, or whatever.
	if (Other.bIsGameplayObject && Other.bIsProjectile)
	{
		// Will get the Bump and ignore the encroachment
		Other.Bump(self);
		return false;
	}
	else if (MoverEncroachType == ME_StopWhenEncroach)
	{
		Leader.MakeGroupStop();
		return true;
	}
	else if (MoverEncroachType == ME_ReturnWhenEncroach)
	{
		Leader.MakeGroupReturn(self);
		return true;
	}
	else if (MoverEncroachType == ME_CrushWhenEncroach)
	{
		// Kill it.
		Other.TakeDamage(2000, None, Other.Location, vect(0, 0, 0), Velocity, DM_None);
		return false;
	}
	else if (MoverEncroachType == ME_IgnoreWhenEncroach)
	{
		// Ignore it.
		return false;
	}
}

// When bumped by player.
function Bump(actor Other, optional int Pill)
{
	local pawn  P;

	P = Pawn(Other);
	if (bUseTriggered && (P != None) && !P.IsHumanControlled() && P.IsPlayerPawn())
	{
		Trigger(P, P);
		//P.Controller.WaitForMover(self);
	}
	if ((BumpType != BT_AnyBump) && (P == None))
		return;
	if ((BumpType == BT_PlayerBump) && !P.IsPlayerPawn())
		return;
	TriggerEvent(BumpEvent, self, P);

	if ((P != None) && P.IsPlayerPawn())
		TriggerEvent(PlayerBumpEvent, self, P);
}

// When damaged
function TakeDamage(int Damage, Pawn instigatedBy, Vector hitlocation, vector HitNormal,
						Vector momentum, EDamageType DamageType, optional int PillTag) // UBI MODIF - Additional parameter
{
	local int i;
	if (bDamageTriggered && (Damage >= DamageThreshold))
	{
		//Log(" The mover as taken serious damage ");
		self.Trigger(self, instigatedBy);
	}
}

//========================================================================
// Master State for OpenTimed mover states (for movers that open and close)

state OpenTimedMover
{
	function DisableTrigger();
	function EnableTrigger();

Open:
	bClosed = false;
	DisableTrigger();
	if (DelayTime > 0)
	{
		bDelaying = true;
		Sleep(DelayTime);
	}

	DoOpen();
	AddSoundRequest(OpeningSound, SLOT_SFX, 0.2f);

	FinishInterpolation();
	FinishedOpening();
	Sleep(StayOpenTime);
	if (bTriggerOnceOnly)
		GotoState('');
Close:
	DoClose();
	FinishInterpolation();
	FinishedClosing();
	EnableTrigger();
}

// Open when stood on, wait, then close.
state() StandOpenTimed extends OpenTimedMover
{
	function Attach(actor Other)
	{
		local pawn  P;

		P = Pawn(Other);
		if ((BumpType != BT_AnyBump) && (P == None))
			return;
		if ((BumpType == BT_PlayerBump) && !P.IsPlayerPawn())
			return;
		if ((BumpType == BT_PawnBump) && (Other.Mass < 10))
			return;
		SavedTrigger = None;
		GotoState('StandOpenTimed', 'Open');
	}

	function DisableTrigger()
	{
		Disable('Attach');
	}

	function EnableTrigger()
	{
		Enable('Attach');
	}
}

// Open when bumped, wait, then close.
state() BumpOpenTimed extends OpenTimedMover
{
	function Bump(actor Other, optional int Pill)
	{
		if ((BumpType != BT_AnyBump) && (Pawn(Other) == None))
			return;
		if ((BumpType == BT_PlayerBump) && !Pawn(Other).IsPlayerPawn())
			return;
		if ((BumpType == BT_PawnBump) && (Other.Mass < 10))
			return;
		Global.Bump(Other, Pill);
		SavedTrigger = None;
		Instigator = Pawn(Other);
		//Instigator.Controller.WaitForMover(self);
		GotoState('BumpOpenTimed', 'Open');
	}

	function DisableTrigger()
	{
		Disable('Bump');
	}

	function EnableTrigger()
	{
		Enable('Bump');
	}
}

// When triggered, open, wait, then close.
state() TriggerOpenTimed extends OpenTimedMover
{
	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		SavedTrigger = Other;
		Instigator = EventInstigator;
		if (SavedTrigger != None)
			SavedTrigger.BeginEvent();
		GotoState('TriggerOpenTimed', 'Open');
	}

	function DisableTrigger()
	{
		Disable('Trigger');
	}

	function EnableTrigger()
	{
		Enable('Trigger');
	}
}

//=================================================================
// Other Mover States

// Toggle when triggered.
state() TriggerToggle
{
	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		SavedTrigger = Other;
		Instigator = EventInstigator;
		if (SavedTrigger != None)
			SavedTrigger.BeginEvent();
		if (KeyNum == 0 || KeyNum < PrevKeyNum)
			GotoState('TriggerToggle', 'Open');
		else
			GotoState('TriggerToggle', 'Close');
	}
Open:
	bClosed = false;
	if (DelayTime > 0)
	{
		bDelaying = true;
		Sleep(DelayTime);
	}
	DoOpen();
	AddSoundRequest(OpeningSound, SLOT_SFX, 0.2f);

	FinishInterpolation();
	FinishedOpening();
	if (SavedTrigger != None)
		SavedTrigger.EndEvent();
	Stop;
Close:
	DoClose();
	FinishInterpolation();
	FinishedClosing();
}

// Open when triggered, close when get untriggered.
state() TriggerControl
{
	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		numTriggerEvents++;
		SavedTrigger = Other;
		Instigator = EventInstigator;
		if (SavedTrigger != None)
			SavedTrigger.BeginEvent();
		GotoState('TriggerControl', 'Open');
	}
	function UnTrigger(actor Other, pawn EventInstigator)
	{
		numTriggerEvents--;
		if (numTriggerEvents <= 0)
		{
			numTriggerEvents = 0;
			SavedTrigger = Other;
			Instigator = EventInstigator;
			SavedTrigger.BeginEvent();
			GotoState('TriggerControl', 'Close');
		}
	}

	function BeginState()
	{
		numTriggerEvents = 0;
	}

Open:
	bClosed = false;
	if (DelayTime > 0)
	{
		bDelaying = true;
		Sleep(DelayTime);
	}
	DoOpen();

	AddSoundRequest(OpeningSound, SLOT_SFX, 0.2f);
	//if (!bQuietMover)
	//	MakeNoise(DoorNoiseRadius, AI_HEAR_DOOR, Location, Instigator);

	FinishInterpolation();
	FinishedOpening();
	SavedTrigger.EndEvent();
	if (bTriggerOnceOnly)
		GotoState('');
	Stop;
Close:
	DoClose();
	FinishInterpolation();
	FinishedClosing();
}

// Start pounding when triggered.
state() TriggerPound
{
	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		numTriggerEvents++;
		SavedTrigger = Other;
		Instigator = EventInstigator;
		GotoState('TriggerPound', 'Open');
	}
	function UnTrigger(actor Other, pawn EventInstigator)
	{
		numTriggerEvents--;
		if (numTriggerEvents <= 0)
		{
			numTriggerEvents = 0;
			SavedTrigger = None;
			Instigator = None;
			GotoState('TriggerPound', 'Close');
		}
	}
	function BeginState()
	{
		numTriggerEvents = 0;
	}

Open:
	bClosed = false;
	if (DelayTime > 0)
	{
		bDelaying = true;
		Sleep(DelayTime);
	}
	DoOpen();

	AddSoundRequest(OpeningSound, SLOT_SFX, 0.2f);
	//if (!bQuietMover)
	//	MakeNoise(DoorNoiseRadius, AI_HEAR_DOOR, Location, Instigator);

	FinishInterpolation();
	Sleep(OtherTime);
Close:
	DoClose();
	FinishInterpolation();
	Sleep(StayOpenTime);
	if (bTriggerOnceOnly)
		GotoState('');
	if (SavedTrigger != None)
		goto 'Open';
}

//-----------------------------------------------------------------------------
// Bump states.


// Open when bumped, close when reset.
state() BumpButton
{
	function Bump(actor Other, optional int Pill)
	{
		if ((BumpType != BT_AnyBump) && (Pawn(Other) == None))
			return;
		if ((BumpType == BT_PlayerBump) && !Pawn(Other).IsPlayerPawn())
			return;
		if ((BumpType == BT_PawnBump) && (Other.Mass < 10))
			return;
		Global.Bump(Other, Pill);
		SavedTrigger = Other;
		Instigator = Pawn(Other);
		//Instigator.Controller.WaitForMover(self);
		GotoState('BumpButton', 'Open');
	}
	function BeginEvent()
	{
		bSlave = true;
	}
	function EndEvent()
	{
		bSlave     = false;
		Instigator = None;
		GotoState('BumpButton', 'Close');
	}
Open:
	bClosed = false;
	Disable('Bump');
	if (DelayTime > 0)
	{
		bDelaying = true;
		Sleep(DelayTime);
	}
	DoOpen();

	AddSoundRequest(OpeningSound, SLOT_SFX, 0.2f);
	//if (!bQuietMover)
	//	MakeNoise(DoorNoiseRadius, AI_HEAR_DOOR, Location, Instigator);

	FinishInterpolation();
	FinishedOpening();
	if (bTriggerOnceOnly)
		GotoState('');
	if (bSlave)
		Stop;
Close:
	DoClose();
	FinishInterpolation();
	FinishedClosing();
	Enable('Bump');
}

defaultproperties
{
    MoverEncroachType=ME_ReturnWhenEncroach
    MoverGlideType=MV_GlideByTime
    NumKeys=2
    MoveTime=1.000000
    StayOpenTime=4.000000
    EnvironmentBrightness=255
    HDRBrightness=64
    bClosed=True
    bIsMover=True
    bNoDelete=True
    bEdShouldSnap=True
    bDynamicAvoidance=True
    bUseCollision=True
    Physics=PHYS_MovingBrush
    InitialState="BumpOpenTimed"
    CollisionRadius=160.000000
    CollisionHeight=160.000000
    ColFlagPlayer=ECF_Block
    ColFlagHavok=ECF_Block
    ColFlagNPC=ECF_Block
    ColFlagProj=ECF_Block
    ColFlagCamera=ECF_Block
    ColFlagNPCShot=ECF_Block
    ColFlagNPCVision=ECF_Block
    ColFlagEEV=ECF_Block
}
