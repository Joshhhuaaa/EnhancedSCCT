class EVolume extends PhysicsVolume
	native;

#exec OBJ LOAD FILE=..\Sounds\FisherEquipement.uax

var() enum EProximity
{
	PlayerProximity,
	NPCProximity,
	PawnProximity

} ProximityType;

var actor							PlayerPawn;

// AI
var(AI)(TriggerPattern) Name		PatternID;
var(AI)(TriggerPattern) Name		JumpLabel;
var(AI)	bool						bTriggerOnlyOnce;
var(AI)	bool						bIsUseAsATrigger;

var(AI)(TriggerDynamicEvent) Name	DynamicEventName;

var(AI) EPawn						PawnTrigger;
var(AI) bool						bDetectCarriedPawn;
var(AI)	EGameplayObject				SwitchObject;

var		bool						bAlreadyVisited;

// Explosive stuff
var(AI)(Explosive) bool				bExplosiveVolume;
var(AI)(Explosive) name				ExplosivePatternID,
									ExplosiveLabel;
var(AI)(Explosive) class<Emitter>	ExplosiveEmitter;
var(AI)(Explosive) float			fExplosionMomentum;
var(AI)(Explosive) int				iExplosionDamage;
var		vector						ExplosivePosition;

// Camera
var(Camera)	EVolumeSize				VolumeSize;

// Ambient flags
var(Ambience) bool					bColdZone;
var(Ambience) bool					bLiquid;
var(Ambience) bool					bDyingZone;

var(FootPrint) int					iDirtynessFactor;

var() Name							PlayCinematicName;

native(1330) final function EVolCheckExplosive(vector explosivePos);

function CheckExplosive(vector explosivePos)
{
	EVolCheckExplosive(explosivePos);
}

function bool IsRelevant(actor Other)
{
	switch (ProximityType)
	{
		case PlayerProximity:
			return Other.bIsPawn && Pawn(Other).IsPlayerPawn();
		case NPCProximity:
			return Other.bIsPawn && (EAIController(Pawn(Other).controller) != None) && (Other.GetStateName() != 's_Carried' || bDetectCarriedPawn);
		case PawnProximity:
			if (Other.GetStateName() != 's_Carried' || bDetectCarriedPawn)
			{
				if (PawnTrigger != None)
				{
					if (PawnTrigger == Other)
						return true;
					else
						return false;
				}
				else
					return Other.bIsPawn;
			}
			else
				return false;
	}
}

function Touch(actor Other)
{
	local int i;
	local Pawn       Player;
	local EGameplayObject EGO;
	local EPlayerController EPC;
	local bool bMultiplayer;

	Super.Touch(Other);

	if (bIsUseAsATrigger)
	{
		if (!((bAlreadyVisited) && (bTriggerOnlyOnce)))
		{
			if (IsRelevant(Other))
			{
				if (PatternID != '' && JumpLabel != '')
					EchelonLevelInfo(Level).SendPatternEvent(PatternID, JumpLabel, EPawn(Other).Controller);
				//set visited flag
				bAlreadyVisited = true;
			}

			//If we have a Dynamic Event to Trigger, do it!
			if (DynamicEventName != '')
			{
				bAlreadyVisited = true;
				Level.TriggerDynamicEvent(DynamicEventName);
			}
		}
	}
	else
	{
		// make sure not touching through wall
		Player = Pawn(Other);
		if (Player != None && Player.Controller != None)
		{
			//be sure it's only the player
			if (Player.controller.bIsPlayer)
			{
				if (PlayCinematicName != '')
				{
					Level.bPlayCinematic = true;
					for (i = 0; i < Level.Cinematics.Length; i++)
					{
						if (Level.Cinematics[i].ID == PlayCinematicName)
						{
							Level.PlayCinematicNumber = i;
							break;
						}
					}
				}

				//set the current zone in the player controller
				EPlayerController(Player.controller).CurrentVolume = self;
			}
		}
	}

	// As soon as cylinder touches, let go of camera and pop message
	// Perhaps player is dead, always use a valid EPlayerController pointer
	if (bDyingZone && Other.bIsPlayerPawn)
	{
		EPC = EPlayerController(Pawn(Other).Controller);
		if (EPC != None && !EPC.bInvincible)
		{
			bMultiplayer = Level.bMultiplayerMap;

			if (bMultiplayer && ((EPC.GetStateName() == 's_CoopHackRopePrimary') || (EPC.GetStateName() == 's_CoopHangedTargeting')))
				return; // Dying zone often used to force hangover (LD requirements)

			if (EPC.Pawn.Health > 0 && !bLiquid)
			{
				if (!bMultiplayer)
				{
					if (!EPC.Pawn.IsPlaying(Sound'FisherVoice.Play_SamFallDeath'))
						EPC.Pawn.PlaySound(Sound'FisherVoice.Play_SamFallDeath', SLOT_SFX);
				}
				else
				{
					if (!EPC.Pawn.IsPlaying(Sound'FisherVoice.Play_CO_FallDeath'))
						EPC.Pawn.PlaySound(Sound'FisherVoice.Play_CO_FallDeath', SLOT_SFX);
				}
			}

			EPC.Pawn.TakeDamage(2000, None, EPC.Pawn.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Crush, 0);
			EPC.m_camera.GotoState('s_Fixed');
			EPC.EndMissionCoop(false, 0);
		}
	}

	/*EGO = EGameplayObject(Other);
	if (EGO != None && bLiquid)
	{
		if (EGO.bIsProjectile)
	}*/
}

function UnTouch(actor Other)
{
	local Pawn       Player;

	Super.UnTouch(Other);

	if (!bIsUseAsATrigger)
	{
		Player = Pawn(Other);
		if (Player != None && Player.Controller != None)
		{
			if (Player.controller.bIsPlayer)
			{
				//set the current zone in the player controller
				if (EPlayerController(Player.controller).CurrentVolume == self)
					EPlayerController(Player.controller).CurrentVolume = none;
			}
		}
	}
}

function PawnEnteredVolume(Pawn P)
{
	local EPawn ePawn;
	ePawn = EPawn(P);

	Super.PawnEnteredVolume(P);

	if (ePawn == None)
		Log(self $ " ERROR: Pawn entering volume is not a Pawn!" @ P);

	ePawn.SetVolumeZone(true, self);
}

function PawnLeavingVolume(Pawn P)
{
	local EPawn ePawn;
	ePawn = EPawn(P);

	Super.PawnLeavingVolume(P);

	if (ePawn == None)
		Log(self $ " ERROR: Pawn leaving volume is not a Pawn!" @ P);

	ePawn.SetVolumeZone(false, self);
}

cpptext
{
	virtual void PostBeginPlay();
	virtual UBOOL HasPatternInfo(const FString &id);
	void CheckExplosive( const FVector &explosiveLocation );
}

defaultproperties
{
    bDetectCarriedPawn=True
    bStatic=False
    ColFlagPlayer=ECF_Detect
    ColFlagNPC=ECF_Detect
    ColFlagProj=ECF_Detect
}
