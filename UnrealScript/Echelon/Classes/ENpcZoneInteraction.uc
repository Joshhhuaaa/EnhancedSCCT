class ENpcZoneInteraction extends EInteractObject
	native;

enum eNpcInteractionState
{
	eNpcInt_ReadyToGrab,
	eNpcInt_ReadyToTalk,
	eNpcInt_Talking,
	eNpcInt_Disabled,
	eNpcInt_Inert,
};

var	EPawn					Npc;
var	EPlayerController		Epc;
var eNpcInteractionState	eInteractionState;
var EPattern				Speech;

native(2211) final function bool HasSpeech();
native(2212) final function EnteredState(eNpcInteractionState newState);
native(2213) final function Release();
native(2214) final function NpcGrabbed();
native(2215) final function SpeechEnded();

function Touch(Actor Other)
{
	local EAIController EAI;
	local ENPCZoneInteraction ENZIOther;
	local Vector vRotNPC;
	local Vector vRotOtherNPC;
	local float  fDot;

	if ((NPC == None) || (NPC.Controller == None))
	{
		Super.Touch(Other);
		return;
	}

	EAI = EAIController(NPC.Controller);
	ENZIOther = ENPCZoneInteraction(Other);

	if ((ENZIOther != None)
	&& (ENZIOther.NPC != None)
	&& (EAI != None))
	{
		if ((NPC.GetStateName() == 's_Dying')
		 || (NPC.GetStateName() == 's_Unconscious')
		 || (ENZIOther.NPC.GetStateName() == 's_Dying')
		 || (ENZIOther.NPC.GetStateName() == 's_Unconscious'))
		{
			// Don't want to greet dead ppl, we're not making Resident Evil here
			Super.Touch(Other);
			return;
		}

		vRotNPC = Vector(NPC.Rotation);
		vRotOtherNPC = Vector(ENZIOther.NPC.Rotation);
		fDot = vRotNPC dot vRotOtherNPC;

		if (fDot < -0.707) // Check if NPCs are facing each other
		{
			EAI.AIEvent.EventType			= AI_MEET_NPC;
			EAI.AIEvent.EventTarget			= ENZIOther.NPC;
			EAI.AIManager.AIEventCallBack(EAI, EAI.AIEvent);
		}
	}

	Super.Touch(Other);
}

//------------------------------------------------------------------------
// Description
//		When an Npc gets inert (from EPawn)
//------------------------------------------------------------------------
event ResetInert()
{
	//Log("ResetInert");
	GotoState('s_NpcInert');
}

// ----------------------------------------------------------------------
// Grab interaction ready
// ----------------------------------------------------------------------
state s_NpcGrabInteraction
{
	function BeginState()
	{
		EnteredState(eNpcInt_ReadyToGrab);
	}
}

// ----------------------------------------------------------------------
// Talk interaction ready
// ----------------------------------------------------------------------
state s_NpcSpeechInteraction
{
	function BeginState()
	{
		EnteredState(eNpcInt_ReadyToTalk);
	}

	// Called from pattern on Pawn then here to start a conversation
	function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
	{
		// multiplayer tentative.. use EventInstigator instead of pPlayer directly
		Touch(EventInstigator);
		if (EventInstigator != None)
			InitInteract(Controller(EventInstigator.Owner));
	}
}

state s_NpcTalking
{
	function BeginState()
	{
		EnteredState(eNpcInt_Talking);
	}

	function EndState()
	{
		// If speech is running, stop it
		if (HasSpeech() && Speech.bIsRunning)
			Speech.AbortSpeech();

		// Make sure the Npc getting disabled doesn't freeze Sam
		if (EPC.GetStateName() != 's_Grab' && EPC.GetStateName() != 's_GrabTargeting' && EPC.ePawn.Health > 0)
		{
			//Log("Sending EPc in PlayerWalking");
			UnTouch(EPC.Pawn);
			EPC.Interaction = None;
			EPC.ReturnFromInteraction();
		}
	}
}

// ----------------------------------------------------------------------
// state s_Disabled - used to temporarily turn off interaction
//		useful, e.g. when an NPC is killed - don't want to be able to
//		grab him anymore, but don't want to enable pickup/search right away
// ----------------------------------------------------------------------
state s_Disabled
{
	Ignores InitInteract, Interact, PostInteract;

	function BeginState()
	{
		EnteredState(eNpcInt_Disabled);
	}
}

// ----------------------------------------------------------------------
// state s_NpcInert
// ----------------------------------------------------------------------
state s_NpcInert
{
	function BeginState()
	{
		EnteredState(eNpcInt_Inert);
		Npc.bIsInert = true;
	}

	function ResetInert()
	{
		local vector Pos;
		local float BodyLength, InteractionHeight;

		BodyLength = 60;
		InteractionHeight = 20;

		Pos = Npc.Location;
		Pos.Z += 20.0;

		//if (!Npc.bNoPickupInteraction)
		//{
		SetCollision(true);
		SetBase(None);
		SetLocation(Pos);
		SetBase(Owner);
		SetCollisionSize(BodyLength, InteractionHeight);
	//}
	}
}

cpptext
{
	virtual void PostBeginPlay();
	virtual UBOOL IsAvailable();
	virtual void GetDescription( TArray<FstInteractionInfo>& actions, APlayerController *epc = NULL );
	virtual void InitInteract( AController *instigator, BYTE actionIdx );
	virtual void Interact( AController *instigator );
	virtual void PostInteract( AController *instigator );
	virtual void SetInteractLocation( APawn *interactPawn );

	void RefreshState();
	FName GetValidState( const UBOOL &bByPassGrabCheck=false ) const;
	UBOOL HasSpeech( const eSpeechType &type ) const;
	void SetStandingSize();
	void EnteredState( const eNpcInteractionState &newState );
}

defaultproperties
{
    bExclusive=False
}