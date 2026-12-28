class EWallMine extends EInventoryItem
	native;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_SamOrganic.uax

var() int	DetectionRadius,
			DetectionHeight;
var() int	MovementThreshold;

var() float	ExplosionDelay;			// Time left before explosion, may be set in editor .. must not be modified while playing
var() float ActivationDelay;		// Time before wallmine activates on wall
var() float TickNoiseRadius;		// How far noise of WallMineTick travels
var	  bool	Emitting;				// True if emitting

var() bool	bCannotBeDetonatedByAI;	// If true, will not explode if triggered by an AI.

var Controller		Defuser;
var EVolumeTrigger	DetectionVolume;
var EPawn			TriggerPawn;

function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Destroy Interaction if placed on wall by designer
	if (InitialState != '')
	{
		InteractionClass = None;
		Interaction.Destroy();
	}
}

function Deactivate(bool Success)
{
	// Only send when defuse is good.
	//if (Success)
}

event Destroyed()
{
	Super.Destroyed();

	if (DetectionVolume != None)
		DetectionVolume.Destroy();
}

function Detonate(Controller Instigator)
{
	GotoState('s_Activated');
}

function SpawnInteraction()
{
	ResetInteraction();
	InteractionClass = default.InteractionClass;
	Interaction = spawn(InteractionClass, self);
}

function bool CheckWallInFront()
{
	local Vector	HitLocation, HitNormal, StartTrace, EndTrace;
	local Actor		Hit;

	if (Controller.bIsPlayer)
	{
		StartTrace = Controller.Pawn.ToWorld(Controller.Pawn.CollisionRadius * Vect(1, 0, 0));
		StartTrace += Controller.Pawn.CollisionHeight * Vect(0, 0, 0.5);
		EndTrace = StartTrace + Controller.Pawn.ToWorldDir(15.f * Vect(1, 0, 0));
	}
	else
	{
		StartTrace = Controller.Pawn.ToWorld(Controller.Pawn.CollisionRadius * Vect(0, 1, 0));	// offset to the right
		EndTrace = Controller.Pawn.ToWorld(Controller.Pawn.CollisionRadius * 2.0f * Vect(1, 0, 0));	// check in front of pawn
	}

	Hit = Controller.Pawn.Trace(HitLocation, HitNormal, EndTrace, StartTrace, , , ETT_AsProj, true);
	if (Hit == None || Hit.bIsPawn || Hit.bIsSoftBody)
	{
		log("No object in front of mine");
		return false;
	}

	return true;
}

function Select(EInventory Inv)
{
	if (GetStateName() != 's_Selected')
		EPlayerController(Controller).ePawn.PlaySound(Sound'Interface.Play_FisherEquipWallMine', SLOT_Interface);
	Super.Select(Inv);
}

state s_Inventory
{
	function EndState()
	{
		Super.EndState();
		bHidden = true;
	}
}

state s_Selected
{
	function Use()
	{
		if (!CheckWallInFront())
			return;

		// Remove mine interaction
		ResetInteraction();

		// send message to Owner (Controller) that item can be place
		Owner.GotoState('s_PlaceObject');
	}
}

state s_PawnPlacement
{
	function BeginState()
	{
		// make sure timer is resetted
		SetTimer(0, false);
	}

	function EndState()
	{
		// make sure timer is resetted
		SetTimer(0, false);
	}

	function Timer()
	{
		GotoState('s_OnWall');
	}

	function Tick(float DeltaTime)
	{
		if (!CheckWallInFront())
		{
			Controller.GotoState(, 'Aborted');
			GotoState('s_Selected');
		}
	}

	function bool CalculatePosition(bool bTest)
	{
		local Vector	X, Y, Z, HitLocation, HitNormal, start, end;
		local Actor		Hit;

		// Check if there's a wall near
		GetAxes(Controller.Pawn.Rotation, X, Y, Z);

		if (Controller.bIsPlayer)
		{
			start	= Location - (X * 10.f); // Start will be just behind hand wallmine to prevent sticking it over another wallmine
			end		= Location + (X * (Controller.Pawn.CollisionRadius * 2.0));
		}
		else
		{
			start	= Location - (X * Controller.Pawn.CollisionRadius); // start behind current location if NPC is placing
			end		= Location + (X * (Controller.Pawn.CollisionRadius * 4.0));
		}

		Hit = Controller.Pawn.Trace(HitLocation, HitNormal, end, start, , , ETT_AsProj, true);
		// Abort if no wall in front or already a wallmine
		if (Hit == None || Hit.class == self.class)
		{
			Log(self $ " WARNING: Wallmine HitActor moved or not valid.");
			return false;
		}

		// If just first check
		if (bTest)
			return true;

		// Who placed the wallmine
		Instigator = Controller.Pawn;

		// If wall is valid and is actual hand placement
		if (HitNormal Dot Vector(Controller.Pawn.Rotation) > 0)
			HitNormal = -HitNormal;
		SetLocation(HitLocation + CollisionRadius / 2.f * HitNormal);
		SetRotation(Rotator(HitNormal) + Rot(0, 16383, 0));
		SetBase(Hit);
		bMoveAsProj = true;

		return true;
	}

QuickCheck:
	// Quick check for spot before doing loop cycle
	if (!CalculatePosition(true))
	{
		Controller.GotoState(, 'Aborted');
		GotoState('s_Selected');
	}
	Stop;

PlaceOnWall:
	Disable('Tick');
	// Find real spot for actual placement
	if (!CalculatePosition(false))
	{
		Controller.GotoState(, 'Aborted');
		GotoState('s_Selected');
	}
	// activate collision to be able to shoot it
	SetCollision(true);
	bCollides = true;
	// Spawn the deactivation interaction
	SpawnInteraction();
	// Remove from inventory
	ProcessUseItem();
	// Remove controller here
	Controller = None;
	// Add to changed actor list from player only
	Level.AddChange(self, AI_CHANGED_WALLMINE);
	// Start activation timer
	SetTimer(ActivationDelay, false);
}

function ChangeLed(bool bRed)
{
	if (bRed)
		ObjectState = EObjectState_off;
	else
		ObjectState = EObjectState_default;
}

state() s_OnWall
{
	function BeginState()
	{
		SetOwner(None);

		HeatIntensity = 0.85;

		// activate collision to be able to shoot it
		SetCollision(true);
		// Spawn the deactivation interaction
		SpawnInteraction();

		// Activate detection zone
		DetectionVolume = spawn(class'EVolumeTrigger', self);
		DetectionVolume.SetCollisionSize(DetectionRadius, DetectionHeight);
		DetectionVolume.RepeatTriggerTime = 0.1f;

		// to change to non emitting
		SetTimer(0.5, true);
	}

	function EndState()
	{
		SetTimer(0.f, false);

		ChangeLed(false);
		HeatIntensity = 0;
		Emitting = false;
	}

	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		local Actor Hit;
		local Vector HitLocation, HitNormal;
		if (Other != DetectionVolume)
			return;

		TriggerPawn = EPawn(EventInstigator);

		// set Instigator only if this wallmine was not placed by a pawn (place in map in the editor)
		if (Instigator == None)
		{
			if (TriggerPawn.bIsPlayerPawn)
				Instigator = TriggerPawn;
			else
			{
				// any wallmine death of NPC must be in the stats
				if (Level.Game.pPlayerList.Length > 0)
					Instigator = Level.Game.pPlayerList[0].Pawn;
			}
		}

		// While interacting with wallmine, Defuser is Instigator and must not be detected while moving towards it
		if (Defuser != None && TriggerPawn == Defuser.Pawn)
		{
			//Log("Movement from defuser");
			return;
		}

		//If this wallmine was install by an NPC, we don't want NPCs to launch the explosion of this wallmine.
		if (TriggerPawn.bIsNPCPawn && bCannotBeDetonatedByAI)
		{
			return;
		}

		if (TriggerPawn.bIsNPCPawn)
			MovementThreshold = TriggerPawn.GetMoveSpeed(MOVE_StandWalk) + 5;
		else
			MovementThreshold = default.MovementThreshold;

		//Log("VolumeTriggered Emitting=" $ Emitting $ " Displacement=" $ VSize(EventInstigator.Velocity) $ " MovementThreshold=" $ MovementThreshold);
		if (Emitting && VSize(EventInstigator.Velocity) > MovementThreshold)
		{
			Hit = Trace(HitLocation, HitNormal, EventInstigator.Location, Location, , , ETT_AsProj);
			if (Hit == None || Hit == EventInstigator)
				GotoState('s_Activated');
		}
	}

	function Deactivate(bool Success)
	{
		// stop light
		HeatIntensity = 0;
		ChangeLed(false);
		Disable('Timer');

		// No more need for this
		DetectionVolume.Destroy();

		//log("trying to deactivate .. will explode?" @ Emitting @ Success);

		Global.Deactivate(Success);
	}

	function Timer()
	{
		Emitting = !Emitting;
		if (Emitting)
			PlaySound(Sound'FisherEquipement.Play_WallMineActivated', SLOT_SFX);
		ChangeLed(Emitting);
	}

	// When base is moving, should detach from base and fall
	function HitWall(Vector HitNormal, Actor Wall)
	{
		Velocity = (5 + (FRand() * 75)) * (Vector(Rotation) + HitNormal);
		TakeHit();
	}
}

state() s_Activated
{
	function BeginState()
	{
		local int i;

		ChangeLed(true);

		// Play detected sound
		PlaySound(Sound'FisherEquipement.Play_Sq_WallMineWarning', SLOT_SFX);

		//Play scared sound if a player is in the detection volume
		if (TriggerPawn.bIsPlayerPawn && !Level.bMultiplayerMap)
			TriggerPawn.PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_scared', SLOT_Barks);

		// Make Noise for AI detection.
		//MakeNoise(TickNoiseRadius, NOISE_WallMineTick);

		// Start Timer
		SetTimer(0.1, true);
		Emitting = true;
	}

	function Timer()
	{
		ChangeLed(ObjectState == EObjectState_default);
	}

	function Detonate(Controller CtrInstigator)
	{
		if (Interaction != None && Defuser != None && Defuser.GetStateName() == 's_DefuseObject')
		{
			Defuser.Interaction = None;
			Defuser.GotoState(, 'Aborted');
		}

		if (CtrInstigator != None)
			Super.TakeDamage(HitPoints, CtrInstigator.Pawn, Vect(0, 0, 0), Vect(0, 0, 0), Vect(0, 0, 0), DM_None);
		else
			Super.TakeDamage(HitPoints, None, Vect(0, 0, 0), Vect(0, 0, 0), Vect(0, 0, 0), DM_None);
	}

begin:
	Sleep(ExplosionDelay);
	if (Instigator != None)
		Detonate(Instigator.Controller);
	else
		Detonate(None);
}

state s_Flying
{
	Ignores ProcessUseItem;

	function BeginState()
	{
		Super.BeginState();
		SetCollisionSize(1, CollisionHeight);
	}

	// As soon as wall mine begins falling, explode upon contact
	function Bump(Actor Other, optional int Pill)
	{
		Super.Bump(Other, Pill);
		//bFixedRotationDir = false;
		Detonate(None);
	}
	function Landed(vector HitNormal)
	{
		Super.Landed(HitNormal);
		//bFixedRotationDir = false;
		Detonate(None);
	}
	function HitWall(Vector HitNormal, Actor Wall)
	{
		Super.HitWall(HitNormal, Wall);
		//bFixedRotationDir = false;
		Detonate(None);
	}
}

cpptext
{
	virtual EValidToActorReturn ValidToActor( AActor* actor, INT currentStep=0, INT* NextStep=NULL );
#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif
}

defaultproperties
{
    DetectionRadius=200
    DetectionHeight=100
    MovementThreshold=125
    ActivationDelay=4.0000000
    TickNoiseRadius=500.0000000
    ItemName="WallMine"
    bShareable=True
    bDamageable=True
    Begin Object Class=ExplosionComponent Name=ExplosionComponent11
        explosionClass=Class'EchelonEffect.XEM_WallMineExplo'
        Damage=600.000000
        MinRadius=500.000000
        ExplosionSound=Sound'SCX_Explosif.Play_Switch_WallMineExplo'
        LFEEffectSound=Sound'SCX_Explosif.Play_SfX_WallMineLFE'
        NbWaveBlastObjects=2
        WaveBlastSoundL=Sound'SCX_Explosif.Play_Sfx_WallMineFrag_L'
        WaveBlastSoundR=Sound'SCX_Explosif.Play_Sfx_WallMineFrag_R'
        WaveBlastimpactSoundL=Sound'SCX_Explosif.Play_Switch_GrenadeDebris_L'
        WaveBlastimpactSoundR=Sound'SCX_Explosif.Play_Switch_GrenadeDebris_R'
        FragmentationAngle=4.000000
        FragmentationSpeed=500.000000
        WaveBlastDistance=2000.000000
        MaskingType=SM_MediumMasking
    End Object
    ExplosionComponent=ExplosionComponent'EchelonIngredient.ExplosionComponent11'
    StaticMesh=StaticMesh'Ingredients_obj.Equipment_SAM.WallMine_SAM'
    SoundRadiusInaudible=1000.0000000
    SoundRadiusTransitLinear=900.0000000
    CollisionRadius=4.5000000
    CollisionHeight=5.5000000
    InteractionClass=Class'EchelonIngredient.EWallMineInteraction'
}