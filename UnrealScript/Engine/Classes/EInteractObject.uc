////////////////////////////////////////////////////////////////////////////////////////////////////////////
//
// Name: InteractObject
//
// Description: Basic object for interactions
//
////////////////////////////////////////////////////////////////////////////////////////////////////////////

class EInteractObject extends Actor
	hideCategories(Interaction)
	abstract
	native;

struct native stInteractionInfo
{
	var String			actionDesc;
	var BYTE			actionByte;
};

var const int			iPriority;
var PlayerController	InteractionPlayerController;	// Only used in Touch, UnTouch and Tick. DONT use it in InitInteract, Interact, or PostInteract!!!
var bool				bLock;
var bool				bExclusive;
var bool				bSlave;
var bool				bDisplayOnly;		// display, but can't interact
var bool				bCoopInteract;		// sick of explicit cast!
var BYTE				ExclusiveMask;		// will mask action ID if bExclusive
var int					InteractionID;

native(2000) final function bool CPPIsAvailable();
native(2001) final function bool CPPKeyEvent(String Key, EInputAction Action, FLOAT Delta, optional int iKey, optional bool bAuto);
native(2002) final function CPPInteract(Controller Instigator);
native(2003) final function CPPPostInteract(Controller Instigator);
native(2004) final function CPPSetInteractLocation(Pawn InteractPawn);
native(2005) final function SetPriority(int newPriority);
native(2006) final function ResetPlayerInteraction(Pawn pawn);

event string GetDescription();

event bool	CanUseOpenDoorType(eOpenDoorType openType);
event		CallEndEvent();
event		FailedCoopTimedInteraction();

// Called from script
function SetInteractLocation(Pawn InteractPawn)
{
	CPPSetInteractLocation(InteractPawn);
}

// Called from script (EPlayerController). Will call C++ side here
function bool KeyEvent(String Key, EInputAction Action, FLOAT Delta, optional int ikey, optional bool bAuto)
{
	return CPPKeyEvent(Key, Action, Delta, iKey, bAuto);
}
function ProcessAxis(Controller C, float aForward, float aStrafe, float XAxis, float YAxis);
event LockOwner(bool bLocked);

// Called from the C++ version to keep compatibility with existing interactions
event InitInteract(Controller Instigator);

// Called from script in almost all cases. Will call C++ side here
function Interact(Controller Instigator)
{
	CPPInteract(instigator);
}

// Called from script in almost all cases. Will call C++ side here
function PostInteract(Controller Instigator)
{
	CPPPostInteract(Instigator);
}

// Called from script in almost all cases. Will call C++ side here
event bool IsAvailable()
{
	return CPPIsAvailable();
}

// Helper for C++ function
event ActorGotoState(actor a, name state, name label)
{
	a.GotoState(state, label);
}
event bool ActorIsInState(actor a, name state)
{
	return a.GetStateName() == state;
}

function EnteringInteraction();
function Touch(actor Other)
{
	local Pawn P;
	local AIController AIC;

	P = Pawn(Other);
	if (P == None)
		return;

	// AI stuff
	if (!P.bIsPlayerPawn)

		return;

	InteractionPlayerController = PlayerController(P.Controller);
	EnteringInteraction();

	//log(self $ " Touch--AddToManager." @ InteractionPlayerController.CanAddInteract(self) @ IsAvailable());

	if (InteractionPlayerController.CanAddInteract(self) && IsAvailable())
		InteractionPlayerController.IManager.AddInteractionObj(Self);
	else
		UnTouch(Other);
}

function UnTouch(actor Other)
{
	if (Other.bIsPawn)
		ResetPlayerInteraction(Pawn(Other));
}

event AdjustPawnPosition(Pawn InteractPawn, out vector MovePos)
{
	local vector HitLocation, HitNormal;

	if (InteractPawn.bIsPlayerPawn)
	{
		MovePos.Z	= InteractPawn.Location.Z;									// keep on same Z
	}

	InteractPawn.m_locationStart		= InteractPawn.Location;
	InteractPawn.m_orientationStart		= InteractPawn.Rotation;
	InteractPawn.m_locationEnd		= MovePos;
}

function StartOcclusionManagement(float time, bool bIn)
{
}

cpptext
{
	AEInteractObject() {}
	void AddAction( TArray<FstInteractionInfo> &actions, const FString &str, const BYTE &byte = -1 ) const;
	void SetPriority( const INT &newPriority );
	void ResetPlayerInteraction( APawn *player );

	virtual UPrimitive* ShouldBeTraceBy(AActor *SourceActor, DWORD TraceFlags,UBOOL &bProjHit);
	virtual INT IsBlockedBy( const AActor* Other, DWORD TraceFlags ) const;

	PROTECTABLE_FUNCTION virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	virtual UBOOL IsAvailable();
	virtual void GetDescription( TArray<FstInteractionInfo>& actions, APlayerController *epc = NULL );
	virtual void InitInteract( AController *instigator, BYTE actionIdx );
	virtual void SetActionIdx( BYTE actionIdx ){};
	virtual void Interact( AController *instigator );
	virtual void PostInteract( AController *instigator );
	virtual void SetInteractLocation( APawn *interactPawn ){};
	virtual UBOOL KeyEvent( const FString &key, EInputAction action, FLOAT delta, INT iKey, UBOOL bAuto ){return false;};
	virtual UBOOL IsLocked(){return false;};
}

defaultproperties
{
    iPriority=999999
    bExclusive=True
    ExclusiveMask=255
    bHidden=True
    bUseCollision=True
    ColFlagPlayer=ECF_Detect
}
