class EBaseDoor extends EGameplayObject
	abstract
	native;

enum eDoorStatus
{
	DST_Closed,
	DST_Opened,
	DST_Opening,
	DST_Closing,
};

enum eDoorSide
{
	eSide_None,
	eSide_Front,
	eSide_Back,
	eSide_Both,
};

enum eDoorType
{
	DTY_NotDefine,
	DTY_Swinging,
	DTY_Sliding
};

enum eInterpolateTo
{
	EIT_OpenedPosition,
	EIT_ClosedPosition,
};

enum eGlideType
{
	GLIDE_Smooth,
	GLIDE_Linear,
};

const MAXNUMBUMP = 2;

// Door flags
var(Door)			bool		Usable;				// If true, door can be used, else, blocked (from pattern, deco door, etc...)
var(Door)			eDoorSide	eLocked;			// Lock restriction
var(Door)(Opener)	EDoorOpener	FrontOpener,
								BackOpener;			// Controller (EKeyPad or ERetinalScanner ..
var(Door)			EBaseDoor	LinkedDoor;			// In case double door and wants to remove open interaction
var(Door)			float		MoveTime,
								StayOpenTime;
var(Door)			bool		ClosableByNpc;
var(Door)(Status)	eDoorStatus	eStatus;
var(Door)(Status)	eDoorSide	eStartSide;			// Goes with eStatus!=DST_Closed
var(Door)			eGlideType	GlideType;			// Movement interpolation type
var(Door)           brush       portal;             // portal brush of this door (visibility optim)

// AI Pattern trigger
var(Door)(Trigging)	ETriggingType TriggingType;
var(Door)(Trigging)	Name		PatternID;			//Id of the pattern to trigger
var(Door)(Trigging)	Name		JumpLabel;			//Label to jump to when the pattern is triggered

// Sound specific
var(GOSound)(Movement) SoundData sound        OpeningSound;				// When start opening.
var(GOSound)(Movement) SoundData sound        OpenedSound;				// When finish opening
var(GOSound)(Movement) SoundData sound        OpeningStealthSound;		// When start opening; stealth mode
var(GOSound)(Movement) SoundData sound        ClosedSound;				// When finish closing.
var(GOSound)(Movement) SoundData sound        ClosingSound;				// Useful only for sliding doors
var(GOSound)(Movement) SoundData sound        LockedSound;				// When the door is locked
var(GOSound)(Movement) SoundData sound		  BashSound;				// Sound when we bash a door
var(GOSound)(Movement) SoundData bool         NoisyDoor;				// Does the door makes an AI noise when opening?

var bool DontPlaySound;

var(GOSound)(Occlusion) SoundData bool			SoundAmbianceSplitter;
var(GOSound)(Occlusion) SoundData array<ZoneInfo> ZonesA;
var(GOSound)(Occlusion) SoundData array<ZoneInfo> ZonesB;
var(GOSound)(Occlusion) SoundData float			AmbianceRadiusA;
var(GOSound)(Occlusion) SoundData float			AmbianceRadiusB;
var(GOSound)(Occlusion) SoundData float			FadeInTimeA;
var(GOSound)(Occlusion) SoundData ESoundFadeType FadeInCurveA;
var(GOSound)(Occlusion) SoundData float			FadeOutTimeA;
var(GOSound)(Occlusion) SoundData ESoundFadeType FadeOutCurveA;
var(GOSound)(Occlusion) SoundData float			Minimum_dBValueA;
var(GOSound)(Occlusion) SoundData float			MinimumDoor_dBValueA;
var(GOSound)(Occlusion) SoundData float			FadeInTimeB;
var(GOSound)(Occlusion) SoundData ESoundFadeType FadeInCurveB;
var(GOSound)(Occlusion) SoundData float			FadeOutTimeB;
var(GOSound)(Occlusion) SoundData ESoundFadeType FadeOutCurveB;
var(GOSound)(Occlusion) SoundData float			Minimum_dBValueB;
var(GOSound)(Occlusion) SoundData float			MinimumDoor_dBValueB;
var(GOSound)(Occlusion) SoundData float			Door_dBPad;
var(GOSound)(Occlusion) SoundData ESplitterType SplitterType;
var(GOSound)(Occlusion) SoundData bool			VolumeSplitter;
var(GOSound)(Occlusion) SoundData ESoundOccluderType AmbianceFilterPreset;
var(GOSound)(Occlusion) SoundData Actor			LinkedGlass;
var(GOSound)(Occlusion) SoundData Actor			OcclusionLinkedDoor;

// Internal vars
var bool		bSlave,
				bBrokenLock,		// If player used knife to destroy lock
				UsedByPlayer,
				GlassBroken;

var	vector		ClosedPosition, // Location at start-up
				OpenedPosition,
				TargetPosition,
				RelativeClosedPosition,
				OldPos,
				MiddleFramePosition;
var	rotator		ClosedRotation, // Rotation at start-up
				OpenedRotation,
				TargetRotation,
				OldRot;
var float		PhysAlpha,		// Interpolating position, 0.0-1.0.
				PhysRate;       // Interpolation rate per second.
var actor		SavedTrigger;	// Who we were triggered by.

var float		ForcedOpeningFactor;
var float		LastBumpTime;
var int			NumBump;

var eDoorType	DoorType;

var	EBaseDoor	Leader,
				Follower;		// for having multiple movers return together

var bool		beeingBashed;
var bool		bLockedToNPC;
var float		LastTimePlayerEncroach;
var EPawn		EncroachedPawn;

native(1084) final function DoOpen();
native(1085) final function FinishedOpening();
native(1086) final function DoClose();
native(1087) final function FinishedClosing();

native(1088) final function eDoorSide GetLocationSide(vector location);
native(1089) final function EInteractObject GetInteraction(Pawn InteractPawn);
native(1090) final function bool CanDoTrigger(Actor Other, Pawn EventInstigator);

event HavokBump(actor other, vector hitVelocity, vector hitLocation)
{
	if ((Level.TimeSeconds - LastBumpTime) > 0.5)
	{
		if (NumBump < MAXNUMBUMP)
		{
			NumBump++;
			MakeGroupReturn(other);
		}
	}
}

function MakeGroupStop()
{
	// Stop moving immediately.
	//bInterpolating = false;
	//GotoState(, '');

	if (Follower != None)
		Follower.MakeGroupStop();
}

event MakeGroupReturn(Actor Other)
{
	//log("MakeGroupReturn" @ Other @ eStatus);
	// Abort move and reverse course.
	//bInterpolating = false;
	if (eStatus == DST_Opening)
		GotoState(, 'Close');
	else
		GotoState(, 'Open');

	if (Follower != None)
	{
		//Log("Follower.MakeGroupReturn" @ Follower);
		Follower.MakeGroupReturn(self);
	}
}

event StayOpen();
event Close()
{
	//log("Close()");
	GotoState(, 'Close');
}

// Return true to abort, false to continue.
function bool EncroachingOn(actor Other)
{
	Log(self @ "EncroachingOn" @ Other @ eStatus @ bInterpolating);
	if (!bInterpolating)
		return false;
	Leader.MakeGroupReturn(self);
	return true;
}

auto state s_Interpolating
{
	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		switch (EventID)
		{
			case 'Activate':
				Close();
				return;
			case 'ToggleUse':
				Usable = !Usable;
				return;
			case 'Bash':
				DontPlaySound = true;
				break;

		/*case 'SwitchOn': // From ESwitchObject
		case '':
			break;
		default:
			log("*** ERROR ERROR ERROR ***");
			log("Don't try to send Unreal Event to doors with undefined keywords");
			log("Info from:" @ Other @ " keyword:" @ EventID);
			log("This Unreal event is ignored");
			return;*/
		}

		if (!CanDoTrigger(Other, EventInstigator))
			return;
		SavedTrigger = Other;
		Instigator = EventInstigator;
		if (Instigator != None)
			Instigator.BeginEvent();
		GotoState(, 'Open');
	}

Open:
	//Log("Open");
	DoOpen();
	FinishInterpolation();
	FinishedOpening();
	if (StayOpenTime == 0)
		Stop;
Sleep:
	Sleep(StayOpenTime);

Close:
	//Log("Close");
	DoClose();
	FinishInterpolation();
	FinishedClosing();
}


cpptext
{
	// Actor
	virtual void PostBeginPlay();
	virtual void PostPropEditChange(FName ChangedProp);
	virtual void performPhysics(FLOAT DeltaSeconds);
	void physMovingBrush(FLOAT DeltaTime);
	virtual void physTrailer(FLOAT DeltaTime){};
	virtual void SetBase(AActor *NewBase, FVector NewFloor = FVector(0,0,1), int bNotifyActor=1);

#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif

	// EBaseDoor
	void InterpolateTo( eInterpolateTo it );
	FVector GetClosedPos();

	struct stDoorAction
	{
	public:
		stDoorAction( const BYTE &action, const FString &str )
		: bDoAction(false), eAction(action), sAction(str)
		{}

		UBOOL		bDoAction;
		BYTE		eAction;
		FString		sAction;
	};

	virtual void Unlock();
	virtual void TurnHandle( AEPawn *pawn, UBOOL bOpen ){};
	virtual void OpenerChanged( UBOOL bFrontOpener );
	virtual void Close( AEPawn *pawn );
	virtual void ForceStatus( const eDoorStatus &status, const eDoorSide &side = eSide_None );
	virtual void ResetStatus();
	virtual FRotator GetOpenedRotation( const eDoorSide &side );
	virtual void DoOpen();
	virtual void DoClose();
	virtual void FinishedClosing();
	UBOOL IsLocked( AEPawn *pawn );
	eDoorSide GetLocationSide( const FVector &pt, UBOOL bUseClosedDoor=false );
	virtual AEInteractObject* GetInteraction( APawn *pawn );
	virtual void GetActions( APawn *pawn, stDoorAction &op, stDoorAction &st, stDoorAction &ba, stDoorAction &br, stDoorAction &cl, stDoorAction &pi, stDoorAction &opt ){};
	virtual void Toggle( UBOOL b );
	virtual void OpenerTrigger( AEDoorOpener *other, APawn *instigator );
	virtual UBOOL CanDoTrigger( AActor *other, APawn *instigator );
	virtual UBOOL CanGetInteraction( APawn *pawn );
	virtual EValidToActorReturn ValidToActor(AActor* actor, INT currentStep=0, UBOOL bCheckLuminosity=true, INT* NextStep=NULL );
	virtual FVector GetChangedActorLocation(APawn* aAPawn);
	virtual INT IsBlockedBy( const AActor* Other, DWORD TraceFlags ) const;
	virtual FVector GetVisualLocation();
	UBOOL IsInsideDoor( const FVector &pt );
}

event SetDefaults()
{
	if (StaticMesh == None || StaticMesh.Name == 'g_o')
		SetStaticMesh(StaticMesh(DynamicLoadObject("Ingredients_obj.Door.BaseDoor_COL", class'StaticMesh')));
	if (CollisionPrimitive == None || CollisionPrimitive.Name == 'g_o')
		SetCollisionPrim(StaticMesh(DynamicLoadObject("Ingredients_obj.Door.BaseDoor_COL", class'StaticMesh')));
}

defaultproperties
{
    Usable=True
    MoveTime=1.000000
    ClosableByNpc=True
    AmbianceRadiusA=700.000000
    AmbianceRadiusB=700.000000
    FadeInTimeA=1.500000
    FadeOutTimeA=8.000000
    FadeOutCurveA=FADE_LOG
    Minimum_dBValueA=-10.000000
    MinimumDoor_dBValueA=-5.000000
    FadeInTimeB=1.500000
    FadeOutTimeB=8.000000
    FadeOutCurveB=FADE_LOG
    Minimum_dBValueB=-10.000000
    MinimumDoor_dBValueB=-5.000000
    bDamageable=False
    bIsDoor=True
    bForceOwnZoneVisibility=False
    bDirectional=True
    bNoCamInterpol=True
    bUsePhysic=True
    Physics=PHYS_MovingBrush
    CollisionHeight=104.000000
    ColFlagPlayer=ECF_BlockCP
    ColFlagHavok=ECF_BlockCP
    ColFlagNPC=ECF_BlockCP
    ColFlagCamera=ECF_BlockCP
    ColFlagNPCShot=ECF_Block
    ColFlagNPCVision=ECF_Block
}
