class EAIVolume extends PhysicsVolume
	native;

var(AI)							bool						bTriggerOnlyOnce;
var(AI)							Actor						SwitchObject;
var(AI)							Pawn						PawnTrigger;	//The volume will be trigged by this pawn

var(AI)(TriggerPattern)			Name						PatternID;	//Id of the pattern to trigger
var(AI)(TriggerPattern)			Name						JumpLabel;	//Label to jump to when the pattern is triggered

var(AI)(PlayerEnteringPattern)	Name						PEPatternID;	//Id of the pattern to trigger
var(AI)(PlayerEnteringPattern)	Name						PEJumpLabel;	//Label to jump to when the pattern is triggered

var(AI)(PlayerLeavingPattern)	Name						PLPatternID;	//Id of the pattern to trigger
var(AI)(PlayerLeavingPattern)	Name						PLJumpLabel;	//Label to jump to when the pattern is triggered

var(AI)(TriggerDynamicEvent)	Name						DynamicEventName;

var(AI)(Search)					bool						bIsASpecialSearchVolume;
var(AI)(Search)					array<sSpecialSearchInfo>	SpecialSearchInfo;

var								bool						bAllReadyBeenTrigged;
var								float						LastTouchTime;
var								EAIZone						AssociatedEAIZone;

native(2260) final function LeavingEAIZonePortal(Pawn PlayerPawn);
native(2266) final function NPCLeavingEAIZonePortal(Pawn NPCPawn);

//---------------------------------------[                          ]-----
//
//
//------------------------------------------------------------------------
function PostBeginPlay()
{
	Super.PostBeginPlay();

	if (bIsASpecialSearchVolume)
	{
		Level.SpecialSearchVolume[Level.SpecialSearchVolume.Length] = self;
	}

	if (SwitchObject != None)
	{
		//Remove because we don't want to change the owner since we are using the owner as a gameplayobjectlight in the brain SwitchObject.SetOwner(self);
		Level.SwitchLightVolume[Level.SwitchLightVolume.Length] = self;
	}
}

//---------------------------------------[                          ]-----
//
//
//------------------------------------------------------------------------
function Touch(actor Other)
{
	local int i;

	Super.Touch(Other);

	//log("" $ Other $ " as TOUCH " $ self);
	if (!Other.bIsPlayerPawn && PawnTrigger == None || Other.bIsPlayerPawn && PawnTrigger != None)
	{
		return;
	}

	if ((Level.TimeSeconds - LastTouchTime) < 0.1)
	{
		return;
	}

	LastTouchTime = Level.TimeSeconds;

	if (!(bAllReadyBeenTrigged && bTriggerOnlyOnce) && ((Other.bIsPlayerPawn && PawnTrigger == None) || (PawnTrigger == Other)))
	{
		bAllReadyBeenTrigged = true;

		//If we have a Pattern to launch, do it!
		if (PatternID != '' && JumpLabel != '')
		{
			Level.SendPatternEvent(PatternID, JumpLabel, Pawn(Other).Controller);
		}

		//If we have a Dynamic Event to Trigger, do it!
		if (DynamicEventName != '')
		{
			Level.TriggerDynamicEvent(DynamicEventName);
		}
	}
}

//---------------------------------------[                          ]-----
//
//
//------------------------------------------------------------------------
function PawnEnteredVolume(Pawn P)
{
	Super.PawnEnteredVolume(P);

	if (!(bAllReadyBeenTrigged && bTriggerOnlyOnce) && (P.bIsPlayerPawn) && (PEPatternID != '') && (PEJumpLabel != ''))
	{
		bAllReadyBeenTrigged = true;
		Level.SendPatternEvent(PEPatternID, PEJumpLabel, P.Controller);
	}
}

//---------------------------------------[                          ]-----
//
//
//------------------------------------------------------------------------
function PawnLeavingVolume(Pawn P)
{
	Super.PawnLeavingVolume(P);

	if (!(bAllReadyBeenTrigged && bTriggerOnlyOnce) && (P.bIsPlayerPawn) && (PLPatternID != '') && (PLJumpLabel != ''))
	{
		bAllReadyBeenTrigged = true;
		Level.SendPatternEvent(PLPatternID, PLJumpLabel, P.Controller);
	}

	if (P.bIsPlayerPawn && AssociatedEAIZone != None)
	{
		LeavingEAIZonePortal(P);
	}
	else if (P.bIsNPCPawn && AssociatedEAIZone != None)
	{
		NPCLeavingEAIZonePortal(P);
	}
}

cpptext
{
    virtual void	PostScriptDestroyed();
    virtual void	PostLoad();
    virtual UBOOL	HasPatternInfo(const FString &id);
	virtual void	ReplaceActorWithNewActor(AActor* Actor, AActor* NewActor);
}

defaultproperties
{
    bStatic=False
    bDirectional=True
    ColFlagPlayer=ECF_Detect
    ColFlagNPC=ECF_Detect
}
