class EUAVDrone extends EAIPawn
	NoAutoLoad // this class will be loaded only if a EUAVDrone is placed in the map
	native
	placeable;

#exec OBJ LOAD FILE=..\Sounds\SCX_Drone.uax

var float			TopPalmSpeed, BottomPalmDiffuseSpeed;
var name			BodyBone, ArmBone;
var class			UAVWeaponClass;
var EGameplayObject TopPalm, BottomPalmDiffuse, Cannon;
var EGameplayObject IRConeRed, IRConeWhite;
var EGameplayColl	BodyColl, ArmColl, CamColl;
var StaticMesh		TopPalmMesh, BottomPalmDiffuseMesh;
var StaticMesh		IRConeRedMesh, IRConeWhiteMesh;
var StaticMesh		BodyCollMesh, ArmCollMesh, CamCollMesh;
var EDynamicLight	UAVLight;
var Rotator			PrevLookRot;
var bool			m_bWasMovingLastFrame;
var float			m_fCurrentMovementRatio;
var vector			m_vCurrentFocus;
var bool			m_bLockedOnCurrentFocus;
var () bool			bIRSpots;
var () byte			StaticInvIntensity;

native(1756) final function  SetUpWeapon();

function PostBeginPlay()
{
	local MeshAnimation Anim;

	if (UAVWeaponClass == None)
		UAVWeaponClass = class<EWeapon>(DynamicLoadObject("EchelonIngredient.EUAVGun", class'Class'));

	SetIKFade(1.666f, 1.666f);		// set ik fade for AimAt

	// load generic anim packages
	if (Mesh != None)
	{
		Anim = MeshAnimation(DynamicLoadObject("Ingredients_Skel.SCX_VTUAV_Anims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
	}

	StandHeight = CollisionHeight;
	StandRadius = CollisionRadius;

	// set up anims
	InitAnims();

	BaseMoveFlags = MOVE_StandWalk;

	// Set Initial Health
	InitialHealth = Health;

	SwitchAnims();

	if (bDynamicAvoidance)
		Level.NavObstacles[Level.NavObstacles.Length] = self;
	SetPhysics(BasicPhysics);

	Super(Pawn).PostBeginPlay();
}

function InitAnims()
{
	AWaitGD							= 'WaitStNmFr0';
	AWaitGU							= 'WaitStNmFr0';
	AWaitCrouchGD					= 'WaitStNmFr0';
	AWaitCrouchGU					= 'WaitStNmFr0';
	AWalk							= 'WalkStNmFd0';
	AWalkGU							= 'WalkStNmFd0';
	AWalkGD							= 'WalkStNmFd0';
	AWalkCrouchGD					= 'WalkStNmFd0';
	AWalkCrouchGU					= 'WalkStNmFd0';
	AJoggCrouch						= 'WalkStNmFd0';
	ARelax							= 'WalkStNmFd0';
	AJogg							= 'WalkStNmFd0';
	AJoggGD							= 'WalkStNmFd0';
	AJoggGU							= 'WalkStNmFd0';
	AWalkStGDFB						= 'WalkStNmFd0';

	AWalkStGURR						= 'WalkStNmFd0';
	AWalkStNmRR						= 'WalkStNmFd0';
	AWalkStNmRS						= 'WalkStNmFd0';

	AWkXLStNmRR						= '';
	AWkXRStNmRR						= '';
}

event SelectWeapon(optional bool bSelectOneHanded)
{
	SetUpWeapon();
	HandItem = Cannon;
	CurrentWeapon = EWeapon(Cannon);
	WeaponHandedness	= 0;
	WeaponStance		= 0;

	EWeapon(Cannon).Controller = AI;
}

function AttachWeaponToHand(optional bool bAttachAwayBone)
{
}

function PlayDamageSound(EDamageType damageType, Sound DamageSound, float fNoiseEventRange, AIEventType EventType)
{
}

function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
{
	if (EventID == 'TURN_LIGHT_WHITE')
	{
		//White Beam
		UAVLight.LightBrightness = 100.f;
		UAVLight.LightHue = 0.f;
		UAVLight.LightSaturation = 255.f;

		// Activate white beam.
		IRConeWhite.bHidden = bIRSpots;

		// Deactivate red beam.
		IRConeRed.bHidden = true;
	}
	else if (EventID == 'TURN_LIGHT_RED')
	{
		//Red Beam
		UAVLight.LightBrightness = 100.f;
		UAVLight.LightHue = 0.f;
		UAVLight.LightSaturation = 0.f;

		// Deactivate white beam.
		IRConeWhite.bHidden = true;

		// Activate red beam.
		IRConeRed.bHidden = bIRSpots;
	}
	else if (EventID == 'TURN_OFF_SPOT')
	{
		IRConeWhite.bHidden = true;
		IRConeRed.bHidden = true;
		UAVLight.LightBrightness = 0.f;
	}
}

function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, vector HitNormal, Vector momentum, EDamageType DamageType, optional int PillTag)
{
	if (DamageType == DM_Electrostatic)
	{
		spawn(class'XImpactOcp', self, , Hitlocation);
		AI.Pattern.GoToState('s_DroneMalfunction', 'begin');
	}
	else
	{
		if (Damage == 2000 && DamageType == DM_None)
		{
			// Sniper.
			Super.TakeDamage(Damage, instigatedBy, Hitlocation, HitNormal, momentum, DamageType, PillTag);
		}
		else if (Damage > 200 && DamageType == DM_None)
		{
			// Shotgun with at least 3 hits.
			if (VSize(instigatedBy.Location - Location) < 500)
				Super.TakeDamage(Damage, instigatedBy, Hitlocation, HitNormal, momentum, DamageType, PillTag);
			else
				Super.TakeDamage(0, instigatedBy, Hitlocation, HitNormal, momentum, DM_None, PillTag);
		}
		else
		{
			// Other.
			Super.TakeDamage(0, instigatedBy, Hitlocation, HitNormal, momentum, DM_None, 0);
			//Super.TakeDamage(Damage, instigatedBy, Hitlocation, HitNormal, momentum, DM_None, 0);
		}
	}
}

function DestroyDrone()
{
	KillerActor.MakeNoise(2000.0f, AI_HEAR_WHISPER, Location, self,);
	StopSound(AmbientPlaySound);
	PlaySound(Sound'SCX_Drone.Play_Sfx_Drone_Explosion_1', SLOT_SFXNoOcc);
	Controller.Destroy();
	UnPossessed();
	Destroy();
	spawn(class'XExploDrone', self);
}

function Electrocuted(Pawn InstigatedBy)
{
}

state s_Inert
{
	function BeginState()
	{
		DestroyDrone();
	}
}

state s_Unconscious
{
	function BeginState()
	{
		DestroyDrone();
	}
}

state s_Dying
{
	function BeginState()
	{
		DestroyDrone();
	}
}

event SetDefaults()
{
	SetMesh(SkeletalMesh(DynamicLoadObject("Ingredients_skel.SCX_VTUAV", class'SkeletalMesh')));

	if (TopPalmMesh == None)
		TopPalmMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.VTUAV.SCX_VTUAV_Palm2", class'StaticMesh'));

	if (BottomPalmDiffuseMesh == None)
		BottomPalmDiffuseMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.VTUAV.SCX_VTUAV_Palm3", class'StaticMesh'));

	if (IRConeRedMesh == None)
		IRConeRedMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.Sfx.IRConeRed", class'StaticMesh'));

	if (IRConeWhiteMesh == None)
		IRConeWhiteMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.Sfx.IRConeWhite", class'StaticMesh'));

	if (BodyCollMesh == None)
		BodyCollMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.VTUAV.SCX_VTUAV_Dock_COL", class'StaticMesh'));

	if (ArmCollMesh == None)
		ArmCollMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.VTUAV.SCX_VTUAV_Arm_COL", class'StaticMesh'));

	if (CamCollMesh == None)
		CamCollMesh = StaticMesh(DynamicLoadObject("Ingredients_obj.VTUAV.SCX_VTUAV_Cam_COL", class'StaticMesh'));

}

cpptext
{
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	virtual void SetIKFocus(FVector& Focus);
	virtual void GetBoneNames( TArray<FVector>& Points );
	virtual void GetEyeInfo( FVector &EyeLocation, FVector &EyeDirection, FCoords *pEyeCoords = NULL );
	AEGameplayObject* CreatePart( UStaticMesh *mesh, UClass* ObjClass,const FName &bone, const FLOAT &rotSpeed );
	virtual UBOOL Tick(FLOAT DeltaTime, enum ELevelTick TickType);

	virtual BYTE isStaticEmissive();
	virtual BYTE getEEVFlags();
	virtual BYTE getInvStatic()	{return StaticInvIntensity;}
	virtual void EEVed( const eEEVActions &action, APlayerController *epc );
	virtual FLOAT GetMoveSpeed( MoveFlags MoveFlag );
	virtual UBOOL CheckConeOfVision( FVector &Point, INT EnemyIndex = 0 );
	virtual void GetNavigationPosition( FVector& vPos );
	virtual void NoiseMotion(FLOAT DeltaSeconds) {}

private:
	static UBOOL TestForStart( AEAIPawn* EPawn, eTestOrigin eOrigin, MoveFlags eCurrentMoveFlag, const FVector& vOldDestination, const FVector& vCurrentDestination, const FVector& vCurrentDirection, const FVector& vWantedDirection, FVector vDistToGoal, UBOOL bNeedToStopAtGoal, UBOOL bGoingToFurniture );
	static UBOOL TestForStop( AEAIPawn* EPawn, eTestOrigin eOrigin, MoveFlags eCurrentMoveFlag, const FVector& vOldDestination, const FVector& vCurrentDestination, const FVector& vCurrentDirection, const FVector& vWantedDirection, FVector vDistToGoal, UBOOL bNeedToStopAtGoal, UBOOL bGoingToFurniture );
	static void PushStartTransition( AEAIPawn* EPawn, const FVector& vWantedDirection, const FVector& vCurrentDirection, MoveFlags eCurrentMoveFlag, UBOOL &bCurrentTransitionCanBeInterupted, FLOAT fTargetMovementRatio, FLOAT f2DDistanceToDest );
	static void PushStopTransition( AEAIPawn* EPawn, const FVector& vWantedDirection, const FVector& vCurrentDirection, MoveFlags eCurrentMoveFlag, UBOOL &bCurrentTransitionCanBeInterupted, FLOAT fFloat1, FLOAT fFloat2 );
	static UBOOL SetAnimsBackToNormal( AEAIPawn* pTCValue, UINT iValue1, UINT iValue2 );

public:
	virtual TransitionTestMethod	GetTransitionTestMethod( eTransitionCategory eCategory );
	virtual PushTransitionMethod	GetPushTransitionMethod( eTransitionCategory eCategory );
}

defaultproperties
{
    TopPalmSpeed=-150000.000000
    BottomPalmDiffuseSpeed=50000.000000
    BodyBone="dock"
    ArmBone="arm"
    PrevLookRot=(Pitch=0,Yaw=0,Roll=0)
    m_vCurrentFocus=(X=0.000000,Y=0.000000,Z=0.000000)
    BasicPhysics=PHYS_Flying
    StressInfos(0)=(HFieldOfView=15.000000,VFieldOfView=15.000000,MaxVisionDistance=1000.000000,UpgradeFactor=1.000000)
    bFacialAnimation=False
    bEyeAnimation=False
    bNoHearing=True
    bNoVisualModifier=True
    m_fDelayBetweenSeeEnemyMessages=0.050000
    EyeBoneName="Cam"
    HeadBoneName="Cam"
    MaxAimAngle_Default=180.000000
    MaxLookAtAngle_Default=180.000000
    PawnSampleBrightness(0)=(BoneName="Cam",Brightness=0.000000)
    PawnSampleBrightness(1)=(BoneName="dock",Brightness=0.000000)
    PillLookupTable(0)=(DmgMod=100,Bone="dock")
    CrouchHeight=0.000000
    CrouchRadius=0.000000
    mUse2DIK=False
    mbFeetIKActive=False
    StopSoundsWhenKilled=False
    CollisionRadius=95.000000
    CollisionHeight=80.000000
    ColFlagProj=ECF_None
    InteractionClass=None
}
