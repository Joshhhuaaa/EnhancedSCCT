class EAIPawn extends EPawn
	notPlaceable
	native;

//#exec OBJ LOAD FILE=..\Sounds\FisherEquipement.uax
//#exec OBJ LOAD FILE=..\Sounds\SCX_Gun.uax

// VARIABLES

//all bool first, saves a tiny bit of memory since packed
var bool		m_bDontStopForThisDestination;
var bool		m_bAutomaticallyAvoidSam;
var bool		m_bBlockTurnOnSpot;
var bool		bInitMesh;
var bool		bEyeInfoComputed;
var bool		IsElite;


var	EAIController AI;
var Sound		GearSoundWalk;
var Sound		GearSoundRun;
var rotator 	LastFlashlightBoneRotation;
var float		fCurrentAngle;
var EAIPawn		m_pLastSwicthPawn;
var float		m_fLastSwitchTimer;
var EAccessory	m_Helmet;
var StaticMesh	m_HelmetMesh;
var name		m_HelmetTagName;
var int			m_iOpenDoorType;

var vector  m_EyeLocation;
var vector  m_EyeDirection;
var coords	m_EyeCoords;

native (1901) final function CheckForBreathing();
native (3055) final function SetupHelmet();
native (3056) final function float FindDistanceToFirstDoorOnPath();
native (3057) final function BumpedByDoor(actor Door);

//---------------------------------------[Frederic Blais - 29 Oct 2001]-----
//
// Description
//		Set randomized animation rate for AI pawns.
//
//------------------------------------------------------------------------

function PostBeginPlay()
{
	LinkNPCAnims();

	SetupSkelMesh();

	DifficultyLevel();

	Super.PostBeginPlay();

	SetupHelmet();
}

function DifficultyLevel()
{
	if (Level.m_eMissionDifficulty == EMISSIONDIFFICULTY_EASY)
	{
		if (Health > 1)
			Health = Health * 0.75;

		GunAccuracy = GunAccuracy * 0.75;
		MinGunAccuracy = MinGunAccuracy * 0.75;
		MaxGunAccuracy = MaxGunAccuracy * 0.75;
	}
	else if (Level.m_eMissionDifficulty == EMISSIONDIFFICULTY_HARD || Level.m_eMissionDifficulty == EMISSIONDIFFICULTY_ELITE) // Joshua - Solo Elite
	{
		Health = Health * 1.5;
		GunAccuracy = GunAccuracy * 1.5;
		MinGunAccuracy = MinGunAccuracy * 1.5;
		MaxGunAccuracy = MaxGunAccuracy * 1.5;
		if (GunAccuracy > 1.0)
		{
			GunAccuracy = 1.0;
		}
		if (MinGunAccuracy > 1.0)
		{
			MinGunAccuracy = 1.0;
		}
		if (MaxGunAccuracy > 1.0)
		{
			MaxGunAccuracy = 1.0;
		}
	}
}

function LinkNPCAnims()
{
	local MeshAnimation Anim;

	//LinkSkelAnim(none);				// link DefaultAnim UMeshAnimation

	if (Mesh != None)
	{
		Anim = MeshAnimation(DynamicLoadObject("NPC.Experienced", class'MeshAnimation'));
		LinkSkelAnim(Anim);

		Anim = MeshAnimation(DynamicLoadObject("NPC.GenericSet", class'MeshAnimation'));
		LinkSkelAnim(Anim);

		Anim = MeshAnimation(DynamicLoadObject("NPC.Civilian", class'MeshAnimation'));
		LinkSkelAnim(Anim);

		Anim = MeshAnimation(DynamicLoadObject("NPC.Inexperienced", class'MeshAnimation'));
		LinkSkelAnim(Anim);

		Anim = MeshAnimation(DynamicLoadObject("NPC.FireAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
	}

	//map specific - to be remove eventually
	/*if (Mesh != None && !EchelonGameInfo(Level.Game).m_bRemoveSpecificAnims)
	{
		Anim = MeshAnimation(DynamicLoadObject("NPC.ButnAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.FixxAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.InvAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.LtopAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.MappAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.PhoneAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.PissAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.ReadAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.SalutAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.OrdiAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.MicrAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.ValvAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.WetAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.CarrAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.DoorAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.FlarAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.FlashlightAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.FlipAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.JumpAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.KickAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.KPadAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.LaddAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.LaidAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.MoppAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.PickAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.ProMAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.RadiAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.ScanAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.SDorAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.SittAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.SrchAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.SrchMiAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.SwitchAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.TeleAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
		Anim = MeshAnimation(DynamicLoadObject("NPC.ZippAnims", class'MeshAnimation'));
		LinkSkelAnim(Anim);
	}*/
}


// will be called in PostBeginPlay and during gameplay to refill MeshInstance
event SetupSkelMesh()
{
	SetIKFade(1.666f, 1.666f);		// set ik fade for AimAt

	LeftLegChainIKID = CreateBoneChain();
	AddBoneToChain(LeftLegChainIKID, 'B L Thigh');
	AddBoneToChain(LeftLegChainIKID, 'B L Calf');
	AddBoneToChain(LeftLegChainIKID, 'B L Foot');
	SetIKCompFlag(LeftLegChainIKID, IKCOMP_LEFTFEET | IKCOMP_USEANIMDIFF);
	SetIKWalkZValues(LeftLegChainIKID, -90f, 0f);
	SetIKFullExtensionDelta(LeftLegChainIKID, 3.0f);

	RightLegChainIKID = CreateBoneChain();
	AddBoneToChain(RightLegChainIKID, 'B R Thigh');
	AddBoneToChain(RightLegChainIKID, 'B R Calf');
	AddBoneToChain(RightLegChainIKID, 'B R Foot');
	SetIKCompFlag(RightLegChainIKID, IKCOMP_RIGHTFEET | IKCOMP_USEANIMDIFF);
	SetIKWalkZValues(RightLegChainIKID, -90f, 0f);
	SetIKFullExtensionDelta(RightLegChainIKID, 3.0f);

	LeftArmChainIKID = CreateBoneChain();
	AddBoneToChain(LeftArmChainIKID, 'B L UpperArm');
	AddBoneToChain(LeftArmChainIKID, 'B L ForeArm');
	AddBoneToChain(LeftArmChainIKID, 'B L Hand');
	SetIKCompFlag(LeftArmChainIKID, IKCOMP_LEFTARM);

	RightArmChainIKID = CreateBoneChain();
	AddBoneToChain(RightArmChainIKID, 'B R UpperArm');
	AddBoneToChain(RightArmChainIKID, 'B R ForeArm');
	AddBoneToChain(RightArmChainIKID, 'B R Hand');
	SetIKCompFlag(RightArmChainIKID, IKCOMP_RIGHTARM);

	SetNumFeetIKFloorNormal(4);
}

event SpecialTick(float DeltaTime)
{
	Super.SpecialTick(DeltaTime);

	CheckForBreathing();
}


function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
{
	Super.Trigger(Other, EventInstigator, EventID);

	if (Interaction != None)
		Interaction.Trigger(Other, EventInstigator);

	if (EventID == 'GoToSleep' && AI != None)
	{
		AI.SetSleeping(true);
	}
	else if (EventID == 'NormalHearing')
	{
		bNoHearing = false;
	}
	else if (EventID == 'NoHearing')
	{
		bNoHearing = true;
	}
	else if (EventID == 'EyesClosed')
	{
		bNoSeeing = true;
	}
	else if (EventID == 'EyesOpened')
	{
		bNoSeeing = false;
	}
	else if (EventID == 'IgnoreSearchRequest' && AI != None)
	{
		bIgnoreSearchRequest = true;
		AI.Pattern.ResetGoals(1);
		AI.Pattern.ResetBehaviors();
		AI.Pattern.GotoState('s_Default');
	}
	else if (EventID == 'AcknowledgeSearchRequest')
	{
		bIgnoreSearchRequest = false;
	}
	else if (EventID == 'SetNotResponsive' && AI != None)
	{
		AI.bNotResponsive = true;
	}
	else if (EventID == 'ResetNotResponsive' && AI != None)
	{
		AI.bNotResponsive = false;
	}
	else if (EventID == 'Knock')
	{
		TakeDamage(health / 2.0, self, Location, Velocity, Vector(Rotation) * 2000.0, DM_Knock, P_Head);
	}
	else if (EventID == 'ZeroStats')
	{
		Level.ZeroStats();
	}

	// Lethal / Non lethal weapons
	else if (EventID == 'LethalWeapon')
	{
		bUseNonLethalWeapon = false;
		bUseLethalWeapon	= true;
		SetWeaponLethalness();
		//if (CurrentWeapon != None)
		//{
		//	CurrentWeapon.AmmoPool.BulletType = BU_Standard;
		//	CurrentWeapon.bOnlySingle = false;
		//	CurrentWeapon.FireSingleShotSound = Sound'SCX_Gun.Play_Switch_Ak101_Sin';
		//	if (CurrentWeapon.MuzzleFlash == None)
		//	{
		//		CurrentWeapon.RefreshMuzzleFlash();
		//	}
		//}
	}
	else if (EventID == 'NonLethalWeapon')
	{
		bUseNonLethalWeapon = true;
		bUseLethalWeapon	= false;
		SetWeaponLethalness();
		//if (CurrentWeapon != None)
		//{
		//	CurrentWeapon.AmmoPool.BulletType = BU_Shocker;
		//	CurrentWeapon.bOnlySingle = true;
		//	CurrentWeapon.FireSingleShotSound = Sound'FisherEquipement.Play_FN2000Launch';
		//	if (CurrentWeapon.MuzzleFlash != None)
		//	{
		//		CurrentWeapon.MuzzleFlash.Destroy();
		//	}
		//}
	}

	else if (EventID == 'EVENT_DropItems')
	{
		DropAllItems();
	}
	else if (EventID == 'EVENT_DropAccessories')
	{
		DropAllItems(true);
	}

	//Periferic view
	else if (EventID == 'EnablePerifericView' && AI != None)
	{
		AI.bPerifericViewEnable = true;
	}
	else if (EventID == 'DisablePerifericView' && AI != None)
	{
		AI.bPerifericViewEnable = false;
	}
	else if (EventID == 'Unstressable')
	{
		bCannotStress = true;
	}
	else if (EventID == 'Stressable')
	{
		bCannotStress = false;
	}
	else if (EventID == 'BashDoors')
	{
		m_iOpenDoorType = 3; // ODT_Kick
	}
	else if (EventID == 'OpenDoorsNormaly')
	{
		m_iOpenDoorType = 0; // ODT_Normal
	}
	else if (EventID == 'NoMorePost')
	{
		bNoMorePostSearchAttack = true;
	}
}

//----------------------------------------[Frederic Blais - 9 Apr 2001]-----
//
// Description
//		Called after Controller possesses us.
//		Set AI reference / link special event anims
//
//------------------------------------------------------------------------

function PossessedBy(Controller C)
{
	Super.PossessedBy(C);
	AI = EAIController(C);
}

function UnPossessed()
{
	Super.UnPossessed();
	AI = None;;
}


//----------------------------------------[Frederic Blais - 1 Aug 2001]-----
//
// Description
//		Set up all anim references that won't change.
//
//------------------------------------------------------------------------

function InitAnims()
{
	// fill most anim reference's w/ dummy names so if something is called w/out being set,
	// we know which animation is missing
	//plog("************************* InitAnims ******************************* PAWN: " $ self);

	switch (WeaponHandedness)
	{
		case 0:
			AWaitGD							= 'WaitStAlNt0';    // OK
			AWaitGU							= 'WaitStAlNt0';    // OK
			AWaitCrouchGD					= 'WaitCrAlNt0';    // OK
			AWaitCrouchGU					= 'WaitCrAlNt0';    // OK
			ARelax							= 'WaitStNmNt0';    // OK

			AWalk							= 'WalkStNmRR1';    // OK
			AWalkGD							= 'WalkStNmRR1';    // OK
			AWalkGU							= 'WalkStAlFd0';    // OK
			AWalkCrouchGD					= 'WalkCrGDFd1';    // OK - This shouldn't be used too often
			AWalkCrouchGU					= 'WalkCrGUFd2';    // OK - This shouldn't be used too often
			AWalkStGURR						= 'WalkStAlFd0';    // OK
			AWalkStNmRR						= 'WalkStNmRR1';    // OK

			ATrnWStNmRA						= 'TrnWStNmRA1';    // OK
			ATrnWStNmRB						= 'TrnWStNmRB1';    // OK
			ATrnWStNmRC						= 'TrnWStNmRC1';    // OK
			ATrnWStNmLA						= 'TrnWStNmLA1';    // OK
			ATrnWStNmLB						= 'TrnWStNmLB1';    // OK
			ATrnWStNmLC						= 'TrnWStNmLC1';    // OK

			ATrnWStGDLA						= 'TrnWStNmLA1';    // OK
			ATrnWStGDLB						= 'TrnWStNmLB1';    // OK
			ATrnWStGDLC						= 'TrnWStNmLC1';    // OK
			ATrnWStGDRA						= 'TrnWStNmRA1';    // OK
			ATrnWStGDRB						= 'TrnWStNmRB1';    // OK
			ATrnWStGDRC						= 'TrnWStNmRC1';    // OK

			ATrnOStGDLA						= 'TrnOStNmLA1';
			ATrnOStGDLB						= 'TrnOStNmLB1';
			ATrnOStGDLC						= 'TrnOStNmLC1';
			ATrnOStGDRA						= 'TrnOStNmRA1';
			ATrnOStGDRB						= 'TrnOStNmRB1';
			ATrnOStGDRC						= 'TrnOStNmRC1';

			ATrnOStNmLA						= 'TrnOStNmLA1';
			ATrnOStNmLB						= 'TrnOStNmLB1';
			ATrnOStNmLC						= 'TrnOStNmLC1';
			ATrnOStNmRA						= 'TrnOStNmRA1';
			ATrnOStNmRB						= 'TrnOStNmRB1';
			ATrnOStNmRC						= 'TrnOStNmRC1';

			AWkXLStNmRR						= 'WkXLStNmRR2';    // OK
			AWkXRStNmRR						= 'WkXRStNmRR2';    // OK
			AWkXLCrGDFd						= 'WkXLCrGDFd2';    // OK
			AWkXRCrGDFd						= 'WkXRCrGDFd2';    // OK
			AWkXLStGDFA						= 'WkXLStGDFA2';    // OK
			AWkXRStGDFA						= 'WkXRStGDFA2';    // OK
			AWkXLStGDFd						= 'WkXLStGDFd2';    // OK
			AWkXRStGDFd						= 'WkXRStGDFd2';    // OK
			AWkXLStGURR						= 'WkXLStGURR2';    // OK
			AWkXRStGURR						= 'WkXRStGURR2';    // OK

			AReacStNmZZ						= 'ReacStNmZZ2';    // MISSING ANIM - ORDER1
			AWhatStNmNt						= 'WhatStNmNt0';    // OK

			ALookForward					= 'LookStNmFd1';    // MISSING ANIM - ORDER1
			ALookLeft						= 'LookStNmLt1';    // MISSING ANIM - ORDER1
			ALookRight						= 'LookStNmRt1';    // MISSING ANIM - ORDER1
			ALookDownwards					= 'LookStNmDn1';    // MISSING ANIM - ORDER1
			ALookUpwards					= 'LookStNmUp1';    // MISSING ANIM - ORDER1
			ALookBackwards					= 'LookStNmBk1';    // MISSING ANIM - ORDER1
			ALookStGDFa						= 'LookStGDFa2';    // MISSING ANIM - ORDER1

			AJoggGD							= 'JoggStAlFt0';    // OK - ORDER2
			AJoggGU							= 'JoggStAlFt0';    // OK - ORDER2
			AJoggCrouchGD					= 'JoggCrGDFd2';    // OK - This shouldn't be used too often
			AJoggCrouchGU					= 'JoggCrGUFd2';    // OK - This shouldn't be used too often
			AJoggStNmSl						= 'JoggStAlSl0';    // OK - ORDER1
			AJgBgStNmSl						= 'JgBgStAlSl0';    // OK - ORDER1
			AJgWtStNmFt						= 'JgWtStAlFt0';    // OK - ORDER1

			AWalkStNmEd						= 'WalkStNmEd1';    // OK
			AWkERStNmEd						= 'WkERStNmEd1';    // OK
			AWkELStNmEd						= 'WkELStNmEd1';    // OK
			AJoggStNmEd						= 'JoggStAlEd0';    // OK - ORDER1
			AJgELStNmEd						= 'JgELStAlEd0';    // OK - ORDER1
			AJgERStNmEd						= 'JgERStAlEd0';    // OK - ORDER1

			AWalkStGDEd						= 'WalkStNmEd1';
			AWalkStGDEd1_Light				= 'WalkStNmEd1_Light';
			AWkELStGDEd						= 'WkELStNmEd1';
			AWkELStGDEd1_Light				= 'WkELStNmEd1_Light';
			AWkERStGDEd						= 'WkELStNmEd1';
			AWkERStGDEd1_Light				= 'WkELStNmEd1_Light';

			AJoggFast						= 'JoggStAlFt0';    // OK - ORDER1
			AWalkStNmRS						= 'WalkStNmRS1';    // OK
			AWalkStGDFA						= 'WalkStAlFd0';    // OK
			AWalkStGDFB						= AWalkStGDFA;		// OK

			ADoorOpenRt						= 'DoorStNmRt1';    // OK
			ADoorOpenLt						= 'DoorStNmLt1';    // OK
			ADoorOpenCautiousR				= 'DoorStAlFd0';    // OK - Mirror
			ADoorOpenCautiousL				= 'DoorStAlFd0';    // OK - Mirror
			ADoorOpenSlideR					= 'SDorStNmRt1';    // OK
			ADoorOpenSlideL					= 'SDorStNmLt1';    // OK
			AKeyPadPress					= 'KpadStNmNt1';    // OK

			AReviveBody						= 'HealStAlDn0';    // OK
			ACheckDeadBody					= 'PokeStAlDn0';    // OK

			AAlarmInteract					= 'AlrmStGDOn0';    // OK
			ALightSwitchInteract			= 'LigtStNmOn0';    // OK

			AConvStNmTA						= 'ConvStNmTA2';    // MISSING ANIM - ORDER1
			AConvStNmTB						= 'ConvStNmTB2';    // MISSING ANIM - ORDER1

			ASitDownF						= 'SittStSDSl0';
			AWaitSitS						= 'SittEENmAA0';
			AStandUpF						= 'SittSUFwNm0';

			ASitFront1R						= 'SittSDFwBg0R';
			ASitFront1L						= 'SittSDFwBg0L';
			ASitFront2						= 'SittSDFwMd0';
			ASitFront3						= 'SittSDFwEd0';

			ASitRight1R						= 'SittSDRsBg0R';
			ASitRight1L						= 'SittSDRsBg0L';
			ASitRight2						= 'SittSDRsMd2';    //Intented to use anim of 2 handed
			ASitRight3						= 'SittSDRsEd2';    //Intented to use anim of 2 handed

			ASitLeft1R						= 'SittSDLsBg2R';   //
			ASitLeft1L						= 'SittSDLsBg2L';   //
			ASitLeft2						= 'OrdiSiSDMd2L';   //Cant sit sideways from left. No anims...
			ASitLeft3						= 'OrdiSiSDEd2L';   //Cant sit sideways from left. No anims...

			ASittStFsBg						= 'SittStFsBg2';    //
			ASittStFsMd						= 'SittStFsMd2';    //
			AStandUpRightSide				= 'SittSURsNm0';
			AStandUpLeftSide				= 'SittSULsNm0';

			ASitWaitDesk					= 'OrdiSiPsNt0';

			AReacRnWt                       = 'WetOStNmRn1';
			AReacSpWt                       = 'WetIStNmSp1';
			ATurnToFront					= 'TrnWStGDFd1';
			ATurnToBack						= 'TrnWStGDBk1';

			ACough0							= 'HurtStGuFd1_Gasg01';
			ACough1							= 'HurtStGuFd1_Gasg02';

			AReactStressedBack				= 'ReacStNmBk0';
			AReactStressedFront				= 'ReacStNmFd0';
			AReactStressedLeft				= 'ReacStNmLt0';
			AReactStressedRight				= 'ReacStNmRt0';
			AReactRight						= 'LookStNmBB1';
			AReactRight_Light				= 'LookStNmBB1_Light';
			AReactLeft						= 'LookStNmBB1_Left';
			AReactLeft_Light				= 'LookStNmBB1_Left_Light';
			AReactFront						= 'LookStNmFd1';

			AJumpStDnBg                     = 'JumpStDnBg1';
			AJumpStDnBgH                    = 'JumpStDnBg1_Hight';
			AJumpStDnNt                     = 'JumpStDnNt1';
			AJumpStDnEd                     = 'JumpStDnEd1';

			AHolsterGun						= 'TranStGdNt2';
			ARadioCall						= 'RadiStGdFd12';

			AWalkStNmSw						= 'WalkStNmSw2';
			AWalkStGDSw						= 'WalkStGDSw2';

			ANLSlideDownEnd					= 'LaddStNmDE0';
			ANLTopGetOutEndGunOut			= 'LaddStNmEu0';
			AReacStNmCU						= 'ReacStNmCU1';
			AWaitStressed					= 'WaitStGDFd1_Pose';
			AWaitStressed_Light				= 'WaitStGDFd1_Pose_light';
			break;

		case 1:
			AWaitGD							= 'WaitStGDFd1';
			AWaitGU							= 'WaitStGUFd1';
			AWaitCrouchGD					= 'WaitCrGDFd1';
			AWaitCrouchGU					= 'WaitCrGUFd1';
			AWalk							= 'WalkStGDFd1';
			AWalkGD							= 'WalkStGDFd1';//
			AWalkGD_Light					= 'WalkStGDFd1_Light';//
			AWalkGU							= 'WalkStGUFd1';
			AWalkGU_Light					= 'WalkStGUFd1_Light';
			AWalkCrouchGD					= 'WalkCrGDFd1';
			AWalkCrouchGD_Light				= 'WalkCrGDFd1_Light';
			AWalkCrouchGU					= 'WalkCrGUFd2';//
			ARelax							= 'WaitStNmFd1';

			AWalkStGURR						= 'WalkStGURR1';
			AWalkStGURR_Light				= 'WalkStGURR1_Light';
			AWalkStNmRR						= 'WalkStNmRR1';
			AWalkStNmRR_Light				= 'WalkStNmRR1_Light';//
			AWalkStGDFA						= 'WalkStGDFA1';
			AWalkStGDFA_Light				= 'WalkStGDFA1_Light';
			AWalkStGDFB						= 'WalkStGDFB1';
			AWalkStGDFB_Light				= 'WalkStGDFB1_Light';

			ATrnWStNmRA						= 'TrnWStNmRA1';
			ATrnWStNmRB						= 'TrnWStNmRB1';
			ATrnWStNmRC						= 'TrnWStNmRC1';
			ATrnWStNmLA						= 'TrnWStNmLA1';
			ATrnWStNmLB						= 'TrnWStNmLB1';
			ATrnWStNmLC						= 'TrnWStNmLC1';

			ATrnWStNmRA_Light				= 'TrnWStNmRA1_Light';
			ATrnWStNmRB_Light				= 'TrnWStNmRB1_Light';
			ATrnWStNmRC_Light				= 'TrnWStNmRC1_Light';
			ATrnWStNmLA_Light				= 'TrnWStNmLA1_Light';
			ATrnWStNmLB_Light				= 'TrnWStNmLB1_Light';
			ATrnWStNmLC_Light				= 'TrnWStNmLC1_Light';

			ATrnWStGDLA						= 'TrnWStGDLA1';
			ATrnWStGDLB						= 'TrnWStGDLB1';
			ATrnWStGDLC						= 'TrnWStGDLC1';
			ATrnWStGDRA						= 'TrnWStGDRA1';
			ATrnWStGDRB						= 'TrnWStGDRB1';
			ATrnWStGDRC						= 'TrnWStGDRC1';

			ATrnWStGDLA_Light				= 'TrnWStGDLA1_Light';
			ATrnWStGDLB_Light				= 'TrnWStGDLB1_Light';
			ATrnWStGDLC_Light				= 'TrnWStGDLC1_Light';
			ATrnWStGDRA_Light				= 'TrnWStGDRA1_Light';
			ATrnWStGDRB_Light				= 'TrnWStGDRB1_Light';
			ATrnWStGDRC_Light				= 'TrnWStGDRC1_Light';

			ATrnOStGDLA						= 'TrnOStGDLA1';
			ATrnOStGDLB						= 'TrnOStGDLB1';
			ATrnOStGDLC						= 'TrnOStGDLC1';
			ATrnOStGDRA						= 'TrnOStGDRA1';
			ATrnOStGDRB						= 'TrnOStGDRB1';
			ATrnOStGDRC						= 'TrnOStGDRC1';
			ATrnOStGDLA_Light				= 'TrnOStGDLA1_Light';
			ATrnOStGDLB_Light				= 'TrnOStGDLB1_Light';
			ATrnOStGDLC_Light				= 'TrnOStGDLC1_Light';
			ATrnOStGDRA_Light				= 'TrnOStGDRA1_Light';
			ATrnOStGDRB_Light				= 'TrnOStGDRB1_Light';
			ATrnOStGDRC_Light				= 'TrnOStGDRC1_Light';

			ATrnOStNmLA						= 'TrnOStNmLA1';
			ATrnOStNmLB						= 'TrnOStNmLB1';
			ATrnOStNmLC						= 'TrnOStNmLC1';
			ATrnOStNmRA						= 'TrnOStNmRA1';
			ATrnOStNmRB						= 'TrnOStNmRB1';
			ATrnOStNmRC						= 'TrnOStNmRC1';
			ATrnOStNmLA_Light				= 'TrnOStNmLA1_Light';
			ATrnOStNmLB_Light				= 'TrnOStNmLB1_Light';
			ATrnOStNmLC_Light				= 'TrnOStNmLC1_Light';
			ATrnOStNmRA_Light				= 'TrnOStNmRA1_Light';
			ATrnOStNmRB_Light				= 'TrnOStNmRB1_Light';
			ATrnOStNmRC_Light				= 'TrnOStNmRC1_Light';

			ATrnWStGDLD						= 'TrnWStGDLD1';
			ATrnWStGDLD_Light				= 'TrnWStGDLD1_Light';
			ATrnWStGDRD						= 'TrnWStGDRD1';
			ATrnWStGDRD_Light				= 'TrnWStGDRD1_Light';
			ATrnWStNmLD						= 'TrnWStNmLD1';
			ATrnWStNmLD_Light				= 'TrnWStNmLD1_Light';
			ATrnWStNmRD						= 'TrnWStNmRD1';
			ATrnWStNmRD_Light				= 'TrnWStNmRD1_Light';

			AWkXLStNmRR						= 'WkXLStNmRR2';//
			AWkXRStNmRR						= 'WkXRStNmRR2';//
			AWkXLCrGDFd						= 'WkXLCrGDFd2';
			AWkXRCrGDFd						= 'WkXRCrGDFd2';
			AWkXLStGDFA						= 'WkXLStGDFA2';
			AWkXRStGDFA						= 'WkXRStGDFA2';
			AWkXLStGDFd						= 'WkXLStGDFd2';
			AWkXRStGDFd						= 'WkXRStGDFd2';
			AWkXLStGURR						= 'WkXLStGURR2';
			AWkXRStGURR						= 'WkXRStGURR2';

			AReacStGDFd						= 'ReacStGDFd1';
			AReacStGDFd_Light				= 'ReacStGDFd1_Light';
			AReacStNmZZ						= 'ReacStNmZZ2';//
			AWhatStNmNt						= 'WhatStNmNt1';

			ALookForward					= 'LookStNmFd1';
			ALookLeft						= 'LookStNmLt1';
			ALookRight						= 'LookStNmRt1';
			ALookDownwards					= 'LookStNmDn1';
			ALookUpwards					= 'LookStNmUp1';
			ALookBackwards					= 'LookStNmBk1';
			ALookStGDFa						= 'LookStGDFa2';//

			AJoggGD							= 'JoggStGDPt1';
			AJoggGD_Light					= 'JoggStGDPt1_Light';
			AJoggGU							= 'JoggStGUFd1';
			AJoggGU_Light					= 'JoggStGUFd1_Light';
			AJoggCrouchGD					= 'JoggCrGDFd2';//
			AJoggCrouchGU					= 'JoggCrGUFd2';//
			AJoggStNmSl						= 'JoggStNmSlowFt1';
			AJoggStNmSl1_Light				= 'JoggStNmSlowFt1_Light';
			AJgBgStNmSl						= 'JgBgStNmSlowSl1';
			AJgBgStNmSl1_Light				= 'JgBgStNmSlowSl1_Light';
			AJgWtStNmFt						= 'JgWtStNmSlowFt1';
			AJgWtStNmFt1_Light				= 'JgWtStNmSlowFt1_Light';

			AWalkStNmEd						= 'WalkStNmEd1';
			AWalkStNmEd1_Light				= 'WalkStNmEd1_Light';
			AWkERStNmEd						= 'WkERStNmEd1';
			AWkERStNmEd1_Light				= 'WkERStNmEd1_Light';
			AWkELStNmEd						= 'WkELStNmEd1';
			AWkELStNmEd1_Light				= 'WkELStNmEd1_Light';
			AJoggStNmEd						= 'JoggStNmEd1';
			AJoggStNmEd1_Light				= 'JoggStNmEd1_Light';
			AJgELStNmEd						= 'JgELStNmEd1';
			AJgELStNmEd1_Light				= 'JgELStNmEd1_Light';
			AJgERStNmEd						= 'JgERStNmEd1';
			AJgERStNmEd1_Light				= 'JgERStNmEd1_Light';
			AWalkStGDEd						= 'WalkStGDEd1';
			AWalkStGDEd1_Light				= 'WalkStGDEd1_Light';
			AWkELStGDEd						= 'WkELStGDEd1';
			AWkELStGDEd1_Light				= 'WkELStGDEd1_Light';
			AWkERStGDEd						= 'WkELStGDEd1';
			AWkERStGDEd1_Light				= 'WkELStGDEd1_Light';

			if (bInexperienced)
			{
				AJoggFast						= 'JoggStNmFt1_Inex';
				AJoggFast_Light					= 'JoggStNmFt_Light_Inex';
			}
			else
			{
				AJoggFast						= 'JoggStNmFt1';
				AJoggFast_Light					= 'JoggStNmFt1_Light';
			}
			AWalkStNmRS						= 'WalkStNmRS1';
			AWalkStNmRS_Light				= 'WalkStNmRS1_Light';

			ADoorOpenRt						= 'DoorStNmRt1';
			ADoorOpenLt						= 'DoorStNmLt1';
			ADoorOpenCautiousR				= 'DoorStGDRt1';
			ADoorOpenCautiousL				= 'DoorStGDLt1';
			ADoorOpenSlideR					= 'SDorStNmRt1';
			ADoorOpenSlideL					= 'SDorStNmLt1';
			ADoorOpenPeekR					= 'DoorStPkRt1';
			ADoorOpenPeekL					= 'DoorStPkLt1';
			ABackPeekR						= 'BackStPkBR1';
			ABackPeekL						= 'BackStPkBL1';
			ADoorOpenKick					= 'DoorStGDKik1';
			AKeyPadPress					= 'KpadStNmNt1';

			ABackWait						= 'BackStAlNt1';

			AReviveBody						= 'HealStGDDn1';
			ACheckDeadBody					= 'PokeStAlDn0';//

			AAlarmInteract					= 'AlrmStGDOn1';
			ALightSwitchInteract			= 'LigtStNmOn1';

			ASprayFire						= 'ShotStGUFd1_Inex';//For one-handed, we only have inexperience anim

			ADiveStGDBF						= 'DiveStGDBF1_root';
			ADivePrGDEF						= 'DivePrGDEF1';
			ADivePrGURo						= 'DivePrGURo1';
			ADivePrGURd						= 'DivePrGURd1';
			ADivePrGDNt						= 'DivePrGDNt1';
			ADivePrGUNt						= 'DivePrGUNt1';
			ADivePrGUFr						= 'DivePrGUFr1';
			ADiveStGDBF_Run					= 'DiveStGDBF1';

			AReloCrGUNt						= 'ReloCrGUNt1';
			AReloStGUNt						= 'ReloStGUNt1';
			AReloCrPkNt						= 'ReloCrPkNt1';
			AReloStPkNt						= 'ReloStPkNt1';
			APeekCrGDFd						= 'PeekCrGDFd1';
			APeekStGDFd						= 'PeekStGDFd1';

			ABackStAlRd						= 'BackStAlRd1';

			AConvStNmTA						= 'ConvStNmTA2';//
			AConvStNmTB						= 'ConvStNmTB2';//

			AFlarStGDBg						= 'FlarStGDBg1';
			AFlarStGDBgRelax				= 'FlarStNmBg1';
			AFlarStGDSh						= 'FlarStGDSh1';
			AFlareThrow						= 'FlarStGDEd1';

			AShotCrGuNt						= 'ShotCrGuNt1';
			AShotStGuNt						= 'ShotStGuNt1';
			AShotCrPkLt						= 'ShotCrPkLt1';
			AShotCrPkRt						= 'ShotCrPkRt1';
			AShotStPkRt						= 'ShotStPkRt1';

			AWaitCrPkFd						= 'WaitCrPkFd1';
			AWaitStPkFd						= 'WaitStPkFd1';

			AThroCrGUDn						= 'ThroCrGUDn1';
			AThroStGUDn						= 'ThroStGUDn1';

			AThroCrPkLt						= 'ThroCrPkLt1';
			AThroCrPkRt						= 'ThroCrPkRt1';
			AThroStPkLt						= 'ThroStPkLt1';
			AThroStPkRt						= 'ThroStPkRt1';
			ABackStAlGl						= 'BackStAlGl1';
			ABackStAlGr						= 'BackStAlGr1';

			ASignStGUFd						= 'SignStGUFd1';
			ASignStGULt						= 'SignStGULt1';
			ASignStGURt						= 'SignStGURt1';
			ASignStGUXX						= 'SignStGUXX1_Drop';

			APeekCrTrUp						= 'PeekCrTrUp1';
			APeekCrBgLt						= 'PeekCrBgLt1';
			APeekCrEdLt						= 'PeekCrEdLt1';

			APeekCrTrLt						= 'PeekCrTrLt1';
			APeekStBgLt						= 'PeekStBgLt1';
			APeekStEdLt						= 'PeekStEdLt1';
			APeekStTrLt						= 'PeekStTrLt1';
			AShotStPkLt						= 'ShotStPkLt1';
			ABackStAlNt						= 'BackStAlNt1';
			ABackStAlNL						= 'BackStAlNL1';
			ABackStAlNL_Light				= 'BackStAlNL1_Light';
			ABackStAlBL						= 'BackStAlBL1';
			APeekCrBgRt						= 'PeekCrBgRt1';
			APeekCrEdRt						= 'PeekCrEdRt1';
			APeekCrTrRt						= 'PeekCrTrRt1';
			APeekStBgRt						= 'PeekStBgRt1';
			APeekStEdRt						= 'PeekStEdRt1';
			APeekStTrRt						= 'PeekStTrRt1';
			ABackStAlNR						= 'BackStAlNR1';
			ABackStAlNR_Light				= 'BackStAlNR1_Light';
			ABackStAlBR						= 'BackStAlBR1';

			APeekCrTrLt_Light				= 'PeekCrTrLt1_Light';
			APeekCrTrRt_Light				= 'PeekCrTrRt1_Light';
			APeekCrTrUp_Light				= 'PeekCrTrUp1_Light';
			APeekStTrLt_Light				= 'PeekStTrLt1_Light';
			APeekStTrRt_Light				= 'PeekStTrRt1_Light';
			ABackStAlBL_Light				= 'BackStAlBL1_Light';
			ABackStAlBR_Light				= 'BackStAlBR1_Light';

			ASitDownF						= 'SittStSDSl0';//
			AWaitSitS						= 'SittEENmAA0';
			AStandUpF						= 'SittSUFwNm0';

			ASitFront1R						= 'SittSDFwBg0R';
			ASitFront1L						= 'SittSDFwBg0L';
			ASitFront2						= 'SittSDFwMd0'; //OK
			ASitFront3						= 'SittSDFwEd0'; //OK

			ASitRight1R						= 'SittSDRsBg0R';
			ASitRight1L						= 'SittSDRsBg0L';
			ASitRight2						= 'SittSDRsMd2';//Intented to use anim of 2 handed
			ASitRight3						= 'SittSDRsEd2';//Intented to use anim of 2 handed

			ASitLeft1R						= 'SittSDLsBg2R';//
			ASitLeft1L						= 'SittSDLsBg2L';//
			ASitLeft2						= 'OrdiSiSDMd2L';//Cant sit sideways from left. No anims...
			ASitLeft3						= 'OrdiSiSDEd2L';//Cant sit sideways from left. No anims...

			ASittStFsBg						= 'SittStFsBg2';//
			ASittStFsMd						= 'SittStFsMd2';//
			AStandUpRightSide				= 'SittSURsNm0';//Intented to use anim of 0 handed
			AStandUpLeftSide				= 'SittSULsNm0';//Intented to use anim of 0 handed

			ASitWaitDesk					= 'OrdiSiPsNt0';//Intented to use anim of 0 handed

			AReacRnWt                       = 'WetOStNmRn1';
			AReacSpWt                       = 'WetIStNmSp1';

			ATurnToFront					= 'TrnWStGDFd1';
			ATurnToBack						= 'TrnWStGDBk1';
			ATurnToFront_Light				= 'TrnWStGDFd1_Light';
			ATurnToBack_Light				= 'TrnWStGDBk1_Light';

			ADrawFlashlightRelax			= 'DrawStNmNt1_Light';
			ADrawFlashlightDown				= 'DrawStNmNt1_Light_2';
			ADrawFlashlightGD				= 'DrawStGDNt1_Light';
			ADrawFlashlightGDDown			= 'DrawStGDNt1_Light_2';

			ACough0							= 'HurtStGuFd1_Gasg01';
			ACough1							= 'HurtStGuFd1_Gasg02';

			AReactFast						= 'ReacStGUfast1';
			AReactStressedBack				= 'ReacStGUBk1';
			AReactStressedFront				= 'ReacStGUFd1';
			AReactStressedLeft				= 'ReacStGULt1';
			AReactStressedRight				= 'ReacStGURt1';
			AReactRight						= 'LookStNmBB1';
			AReactRight_Light				= 'LookStNmBB1_Light';
			AReactLeft						= 'LookStNmBB1_Left';
			AReactLeft_Light				= 'LookStNmBB1_Left_Light';
			AReactFront						= 'LookStNmFd1';

			AReactGrenade					= 'ReacStGDNd1';
			AReactExplo						= 'ReacStGDEx1';
			AReactExploB					= 'ReacStGDEx1_02';

			AJumpStDnBg                     = 'JumpStDnBg1';
			AJumpStDnBgH                    = 'JumpStDnBg1_Hight';
			AJumpStDnNt                     = 'JumpStDnNt1';
			AJumpStDnEd                     = 'JumpStDnEd1';

			AHolsterGun						= 'TranStGdNt2';
			ARadioCall						= 'RadiStGdFd12';

			AFlashlightAdd_GU				= 'FlitStGUNt1';
			AFlashlightAdd_Nm				= 'FlitStNmNt1';
			AFlashlightAdd_Pk				= 'FlitStPkNt1';
			AFlashlightAdd_GUCr				= 'FlitCrGUNt1';
			AFlashlightAdd_PkCr				= 'FlitCrPkNt1';
			AFlashlightAdd_PkCrShootL		= 'PeekCrEdLt1_Light';
			AFlashlightAdd_PkCrShootR		= 'PeekCrEdRt1_Light';
			AFlashlightAdd_PkStShootL 		= 'PeekStEdLt1_Light';
			AFlashlightAdd_PkStShootR		= 'PeekStEdRt1_Light';
			AReacStNmCU						= 'ReacStNmCU1';

			AWalkStNmSw						= 'WalkStNmSw2';
			AWalkStGDSw						= 'WalkStGDSw2';

			ANLSlideDownEnd					= 'LaddStNmDE1';
			ANLTopGetOutEndGunOut			= 'LaddStNmEu1';

			AWaitStressed					= 'WaitStGDFd1_Pose';
			AWaitStressed_Light				= 'WaitStGDFd1_Pose_light';
			break;

		case 2:
			AWaitGD							= 'WaitStGDFd2';
			AWaitGU							= 'WaitStGUFd2';
			AWaitCrouchGD					= 'WaitCrGDFd2';
			AWaitCrouchGU					= 'WaitCrGUFd2';
			AWalk							= 'WalkStGDFd2';
			AWalkGD							= 'WalkStGDFd2';//
			AWalkGD_Light					= 'WalkStGDFd1_Light';//
			AWalkGU							= 'WalkStGUFd2';
			AWalkGU_Light					= 'WalkStGUFd1_Light';//
			AWalkCrouchGD					= 'WalkCrGDFd2';
			AWalkCrouchGD_Light				= 'WalkCrGDFd1_Light';//
			AWalkCrouchGU					= 'WalkCrGUFd2';
			ARelax							= 'waitStNmFd2';

			AWalkStGURR						= 'WalkStGURR2';
			AWalkStGURR_Light				= 'WalkStGURR1_Light';//
			AWalkStNmRR						= 'WalkStNmRR2';
			AWalkStNmRR_Light				= 'WalkStNmRR1_Light';//

			ATrnWStNmRA						= 'TrnWStNmRA2';
			ATrnWStNmRB						= 'TrnWStNmRB2';
			ATrnWStNmRC						= 'TrnWStNmRC2';
			ATrnWStNmLA						= 'TrnWStNmLA2';
			ATrnWStNmLB						= 'TrnWStNmLB2';
			ATrnWStNmLC						= 'TrnWStNmLC2';

			ATrnWStNmRA_Light				= 'TrnWStNmRA1_Light';//
			ATrnWStNmRB_Light				= 'TrnWStNmRB1_Light';//
			ATrnWStNmRC_Light				= 'TrnWStNmRC1_Light';//
			ATrnWStNmLA_Light				= 'TrnWStNmLA1_Light';//
			ATrnWStNmLB_Light				= 'TrnWStNmLB1_Light';//
			ATrnWStNmLC_Light				= 'TrnWStNmLC1_Light';//

			ATrnWStGDLA						= 'TrnWStGDLA2';
			ATrnWStGDLB						= 'TrnWStGDLB2';
			ATrnWStGDLC						= 'TrnWStGDLC2';
			ATrnWStGDRA						= 'TrnWStGDRA2';
			ATrnWStGDRB						= 'TrnWStGDRB2';
			ATrnWStGDRC						= 'TrnWStGDRC2';

			ATrnWStGDLA_Light				= 'TrnWStGDLA1_Light';//
			ATrnWStGDLB_Light				= 'TrnWStGDLB1_Light';//
			ATrnWStGDLC_Light				= 'TrnWStGDLC1_Light';//
			ATrnWStGDRA_Light				= 'TrnWStGDRA1_Light';//
			ATrnWStGDRB_Light				= 'TrnWStGDRB1_Light';//
			ATrnWStGDRC_Light				= 'TrnWStGDRC1_Light';//

			ATrnOStGDLA						= 'TrnOStGDLA2';
			ATrnOStGDLB						= 'TrnOStGDLB2';
			ATrnOStGDLC						= 'TrnOStGDLC2';
			ATrnOStGDRA						= 'TrnOStGDRA2';
			ATrnOStGDRB						= 'TrnOStGDRB2';
			ATrnOStGDRC						= 'TrnOStGDRC2';
			ATrnOStGDLA_Light				= 'TrnOStGDLA1_Light';
			ATrnOStGDLB_Light				= 'TrnOStGDLB1_Light';
			ATrnOStGDLC_Light				= 'TrnOStGDLC1_Light';
			ATrnOStGDRA_Light				= 'TrnOStGDRA1_Light';
			ATrnOStGDRB_Light				= 'TrnOStGDRB1_Light';
			ATrnOStGDRC_Light				= 'TrnOStGDRC1_Light';

			ATrnOStNmLA						= 'TrnOStNmLA2';
			ATrnOStNmLB						= 'TrnOStNmLB2';
			ATrnOStNmLC						= 'TrnOStNmLC2';
			ATrnOStNmRA						= 'TrnOStNmRA2';
			ATrnOStNmRB						= 'TrnOStNmRB2';
			ATrnOStNmRC						= 'TrnOStNmRC2';
			ATrnOStNmLA_Light				= 'TrnOStNmLA1_Light';
			ATrnOStNmLB_Light				= 'TrnOStNmLB1_Light';
			ATrnOStNmLC_Light				= 'TrnOStNmLC1_Light';
			ATrnOStNmRA_Light				= 'TrnOStNmRA1_Light';
			ATrnOStNmRB_Light				= 'TrnOStNmRB1_Light';
			ATrnOStNmRC_Light				= 'TrnOStNmRC1_Light';

			ATrnWStGDLD						= 'TrnWStGDLD2';
			ATrnWStGDRD						= 'TrnWStGDRD2';
			ATrnWStNmLD						= 'TrnWStNmLD2';
			ATrnWStNmRD						= 'TrnWStNmRD2';

			AWkXLStNmRR						= 'WkXLStNmRR2';
			AWkXRStNmRR						= 'WkXRStNmRR2';
			AWkXLCrGDFd						= 'WkXLCrGDFd2';
			AWkXRCrGDFd						= 'WkXRCrGDFd2';
			AWkXLStGDFA						= 'WkXLStGDFA2';
			AWkXRStGDFA						= 'WkXRStGDFA2';
			AWkXLStGDFd						= 'WkXLStGDFd2';
			AWkXRStGDFd						= 'WkXRStGDFd2';
			AWkXLStGURR						= 'WkXLStGURR2';
			AWkXRStGURR						= 'WkXRStGURR2';

			AReacStGDFd						= 'ReacStGDFd2';
			AReacStNmZZ						= 'ReacStNmZZ2';
			AWhatStNmNt						= 'WhatStNmNt2';

			ALookForward					= 'LookStNmFd2';
			ALookLeft						= 'LookStNmLt2';
			ALookRight						= 'LookStNmRt2';
			ALookDownwards					= 'LookStNmDn2';
			ALookUpwards					= 'LookStNmUp2';
			ALookBackwards					= 'LookStNmBk2';
			ALookStGDFa						= 'LookStGDFa2';

			AJoggGD							= 'JoggStGDPt2';
			AJoggGU							= 'JoggStGUFd2';
			AJoggCrouchGD					= 'JoggCrGDFd2';
			AJoggCrouchGU					= 'JoggCrGUFd2';
			AJoggStNmSl						= 'JoggStNmslowFt2';
			AJoggStNmSl1_Light				= 'JoggStNmSlowSl1_Light';//
			AJgBgStNmSl						= 'JgBgStNmSlowSl2';
			AJgBgStNmSl1_Light				= 'JgBgStNmSlowSl1_Light';//
			AJgWtStNmFt						= 'JgWtStNmSlowFt2';
			AJgWtStNmFt1_Light				= 'JgWtStNmSlowFt1_Light';//

			AWalkStNmEd						= 'WalkStNmEd2';
			AWalkStNmEd1_Light				= 'WalkStNmEd1_Light';//
			AWkERStNmEd						= 'WkERStNmEd2';
			AWkERStNmEd1_Light				= 'WkERStNmEd1_Light';//
			AWkELStNmEd						= 'WkELStNmEd2';
			AWkELStNmEd1_Light				= 'WkELStNmEd1_Light';//
			AJoggStNmEd						= 'JoggStNmEd2';
			AJoggStNmEd1_Light				= 'JoggStNmEd1_Light';//
			AJgELStNmEd						= 'JgELStNmEd2';
			AJgELStNmEd1_Light				= 'JgELStNmEd1_Light';//
			AJgERStNmEd						= 'JgERStNmEd2';
			AJgERStNmEd1_Light				= 'JgERStNmEd1_Light';//
			AWalkStGDEd						= 'WalkStGDEd2';
			AWalkStGDEd1_Light				= 'WalkStGDEd1_Light';
			AWkELStGDEd						= 'WkELStGDEd2';
			AWkELStGDEd1_Light				= 'WkELStGDEd1_Light';
			AWkERStGDEd						= 'WkERStGDEd2';
			AWkERStGDEd1_Light				= 'WkERStGDEd1_Light';

			if (bInexperienced)
			{
				AJoggFast					= 'JoggStNmFt2_Inex';
				AJoggFast_Light				= 'JoggStNmFt_Light_Inex';//
			}
			else
			{
				AJoggFast					= 'JoggStNmFt2';
				AJoggFast_Light				= 'JoggStNmFt1_Light';//
			}
			AWalkStNmRS						= 'WalkStNmRS2';
			AWalkStNmRS_Light				= 'WalkStNmRS1_Light';//
			AWalkStGDFA						= 'WalkStGDFA2';
			AWalkStGDFA_Light				= 'WalkStGDFA1_Light';//
			AWalkStGDFB						= AWalkStGDFA;//OK
			AWalkStGDFB_Light				= AWalkStGDFA_Light;//OK

			ADoorOpenRt						= 'DoorStNmRt2';
			ADoorOpenLt						= 'DoorStNmLt2';
			ADoorOpenCautiousR				= 'DoorStGDRt2';
			ADoorOpenCautiousL				= 'DoorStGDLt2';
			ADoorOpenSlideR					= 'SDorStNmRt2';
			ADoorOpenSlideL					= 'SDorStNmLt2';
			ADoorOpenPeekR					= 'DoorStPkRt2';
			ADoorOpenPeekL					= 'DoorStPkLt2';
			ABackPeekR						= 'BackStPkBR2';
			ABackPeekL						= 'BackStPkBL2';
			ADoorOpenKick					= 'DoorStGDKik2';
			AKeyPadPress					= 'KpadStNmNt2';

			ABackWait						= 'BackStAlNt2';

			AReviveBody						= 'HealStGDDn2';
			ACheckDeadBody					= 'PokeStAlDn0';//

			AAlarmInteract					= 'AlrmStGDOn2';
			ALightSwitchInteract			= 'LigtStNmOn2';

			if (bInexperienced)
				ASprayFire					= 'ShotStGUFd2_Inex';
			else
				ASprayFire					= 'ShotStGUFd2';

			ADiveStGDBF						= 'DiveStGDBF2_root';
			ADivePrGDEF						= 'DivePrGDEF2';
			ADivePrGURo						= 'DivePrGURo2';
			ADivePrGURd						= 'DivePrGURd2';
			ADivePrGDNt						= 'DivePrGDNt2';
			ADivePrGUNt						= 'DivePrGUNt2';
			ADivePrGUFr						= 'DivePrGUFr2';
			ADiveStGDBF_Run					= 'DiveStGDBF2';

			AReloCrGUNt						= 'ReloCrGUNt2';
			AReloStGUNt						= 'ReloStGUNt2';
			AReloCrPkNt						= 'ReloCrPkNt2';
			AReloStPkNt						= 'ReloStPkNt2';
			APeekCrGDFd						= 'PeekCrGDFd2';
			APeekStGDFd						= 'PeekStGDFd2';

			ABackStAlRd						= 'BackStAlRd2';

			AConvStNmTA						= 'ConvStNmTA2';
			AConvStNmTB						= 'ConvStNmTB2';

			AFlarStGDBg						= 'FlarStGDBg2';
			AFlarStGDBgRelax				= 'FlarStNmBg2';
			AFlarStGDSh						= 'FlarStGDSh1';//OK
			AFlareThrow						= 'FlarStGDEd2';

			AShotCrGuNt						= 'ShotCrGuNt2';
			AShotStGuNt						= 'ShotStGuNt2';
			AShotCrPkLt						= 'ShotCrPkLt2';
			AShotCrPkRt						= 'ShotCrPkRt2';
			AShotStPkRt						= 'ShotStPkRt2';

			AWaitCrPkFd						= 'WaitCrPkFd2';
			AWaitStPkFd						= 'WaitStPkFd2';

			AThroCrGUDn						= 'ThroCrGUDn2';
			AThroStGUDn						= 'ThroStGUDn2';

			AThroCrPkLt						= 'ThroCrPkLt2';
			AThroCrPkRt						= 'ThroCrPkRt2';
			AThroStPkLt						= 'ThroStPkLt2';
			AThroStPkRt						= 'ThroStPkRt2';
			ABackStAlGl						= 'BackStAlGl2';
			ABackStAlGr						= 'BackStAlGr2';

			ASignStGUFd						= 'SignStGUFd2';
			ASignStGULt						= 'SignStGULt2';
			ASignStGURt						= 'SignStGURt2';
			ASignStGUXX						= 'SignStGUXX2_Drop';

			APeekCrTrUp						= 'PeekCrTrUp2';
			APeekCrBgLt						= 'PeekCrBgLt2';
			APeekCrEdLt						= 'PeekCrEdLt2';

			APeekCrTrLt						= 'PeekCrTrLt2';
			APeekStBgLt						= 'PeekStBgLt2';
			APeekStEdLt						= 'PeekStEdLt2';
			APeekStTrLt						= 'PeekStTrLt2';
			AShotStPkLt						= 'ShotStPkLt2';
			ABackStAlNt						= 'BackStAlNt2';
			ABackStAlNL						= 'BackStAlNL2';
			ABackStAlBL						= 'BackStAlBL2';
			APeekCrBgRt						= 'PeekCrBgRt2';
			APeekCrEdRt						= 'PeekCrEdRt2';
			APeekCrTrRt						= 'PeekCrTrRt2';
			APeekStBgRt						= 'PeekStBgRt2';
			APeekStEdRt						= 'PeekStEdRt2';
			APeekStTrRt						= 'PeekStTrRt2';
			ABackStAlNR						= 'BackStAlNR2';
			ABackStAlBR						= 'BackStAlBR2';

			ASitDownF						= 'SittStSDSl2';
			AWaitSitS						= 'SittEENmAA0';//
			AStandUpF						= 'SittSUFwNm2';

			ASitFront1R						= 'SittSDFwBg2R';
			ASitFront1L						= 'SittSDFwBg2L';
			ASitFront2						= 'SittSDFwMd2';
			ASitFront3						= 'SittSDFwEd2';

			ASitRight1R						= 'SittSDRsBg2R';
			ASitRight1L						= 'SittSDRsBg2L';
			ASitRight2						= 'SittSDRsMd2';
			ASitRight3						= 'SittSDRsEd2';

			ASitLeft1R						= 'SittSDLsBg2R';
			ASitLeft1L						= 'SittSDLsBg2L';
			ASitLeft2						= 'OrdiSiSDMd2L';//Cant sit sideways from left. No anims...
			ASitLeft3						= 'OrdiSiSDEd2L';//Cant sit sideways from left. No anims...

			ASittStFsBg						= 'SittStFsBg2';//
			ASittStFsMd						= 'SittStFsMd2';//

			AStandUpRightSide				= 'SittSURsNm0';//
			AStandUpLeftSide				= 'SittSULsNm2';

			ASitWaitDesk					= 'OrdiSiPsNt0';//Intented to use anim of 0 handed

			ATurnToFront					= 'TrnWStGDFd2';
			ATurnToBack						= 'TrnWStGDBk2';

			AReacRnWt                       = 'WetOStNmRn2';
			AReacSpWt                       = 'WetIStNmSp2';

			ADrawFlashlightRelax			= 'DrawStNmNt1_Light';
			ADrawFlashlightDown				= 'DrawStNmNt1_Light_2';
			ADrawFlashlightGD				= 'DrawStGDNt1_Light';
			ADrawFlashlightGDDown			= 'DrawStGDNt1_Light_2';

			ACough0							= 'HurtStGuFd2_Gasg01';
			ACough1							= 'HurtStGuFd2_Gasg02';

			AReactFast						= 'ReacStGDfast2';
			AReactStressedBack				= 'ReacStGUBk2';
			AReactStressedFront				= 'ReacStGUFd2';
			AReactStressedLeft				= 'ReacStGULt2';
			AReactStressedRight				= 'ReacStGURt2';
			AReactRight						= 'LookStNmBB2';
			AReactLeft						= 'LookStNmBB2_Left';
			AReactFront						= 'LookStNmFd2';

			AReactGrenade					= 'ReacStGDNd2';
			AReactExplo						= 'ReacStGDEx2';
			AReactExploB					= 'ReacStGDEx1_02';

			AJumpStDnBg                     = 'JumpStDnBg2';
			AJumpStDnBgH                    = 'JumpStDnBg2_Hight';
			AJumpStDnNt                     = 'JumpStDnNt2';
			AJumpStDnEd                     = 'JumpStDnEd2';

			AHolsterGun						= 'TranStGdNt2';
			ARadioCall						= 'RadiStGdFd12';

			AWalkStNmSw						= 'WalkStNmSw2';
			AWalkStGDSw						= 'WalkStGDSw2';

			ANLSlideDownEnd					= 'LaddStNmDE2';
			ANLTopGetOutEndGunOut			= 'LaddStNmEu2';
			AReacStNmCU						= 'ReacStNmCU2';

			AWaitStressed					= 'WaitStGDFd2_Pose';
			AWaitStressed_Light				= 'WaitStGDFd1_Pose_light';
			break;

		default:
			break;
	}

	AJumpStart					= 'AJumpStart';
	AFallFree					= 'AFallFree';
	AFallQuiet					= 'AFallQuiet';
	ALandHi						= 'ALandHi';
	ALandLow					= 'ALandLow';
	ALandQuiet					= 'ALandQuiet';

	// Default (Same For Every MoveFlag / WeaponStance)

	AGrabStart					= 'GrabStAlBg0';
	AGrabWait					= 'GrabStAlNt0';
	AGrabSqeeze					= 'GrabStAlIn0';
	AGrabRetinalStart			= 'GrabStScBg0';
	AGrabRetinalWait			= 'GrabStScNt0';
	AGrabRetinalEnd				= 'GrabStScEd0';
	AGrabReleaseKnock			= 'GrabStAlKo0';

	// ladder climbing
	//ANLUpRight					= Using mirror anim of ANLUpLeft;
	ANLUpLeft					= 'LaddStNmUpL';
	ANLTopUpLeft				= 'LaddStNmEuL';
	ANLTopGetOutStart			= 'LaddStNmEuC';
	ANLTopGetOutEndNm			= 'LaddStNmEu0';
	ANLInTop					= 'LaddStNmBu0';
	ANLTopDownRight				= 'LaddStNmBuR';
	ANLInBottom					= 'LaddStNmBd0';
	ANLWaitLeft					= 'LaddStNmNtL';
	ANLWaitRight				= 'LaddStNmNtR';
	ANLWaitTop					= 'LaddStNmNt0';
	ANLSlideDown				= 'LaddStNmDn0';
	ANLSlideDownBegin			= 'LaddStNmDB0';
	ANLOutBottomLeft			= 'LaddStNmEdL';
	ANLOutBottomRight			= 'LaddStNmEdR';

	// RetinalScanner
	ARetinalScanBegin			= 'ScanStNmBg0';
	ARetinalScan				= 'ScanStNmNt0';
	ARetinalScanEnd				= 'ScanStNmEd0';

	// falling
	AFall						= 'FallStNmDn0';

	// Unconscious Revival Animations
	ARecover					= AWaitGU;

	ABedLayDownR				= 'LaidBdNmDnR';
	ABedLayDownL				= 'LaidBdNmDnL';
	ABedGetUpL					= 'LaidBdNmUpL';
	ABedGetUpR					= 'LaidBdNmUpR';
	ABedGetUpQuickL				= 'LaidBdAlUpL';
	ABedGetUpQuickR				= 'LaidBdAlUpR';
	ABedWait					= 'WaitBdNmNt0';
	ABedScratch					= 'PrsoBdNmAA0';

	ADoorOpenSlideFastR				= 'SDorRnALRt2';
	ADoorOpenSlideFastL				= 'SDorRnALLt2';

	AStandUpFGU						= 'SittStGUEd2';
	AWaitSitT						= 'SittStNmBB2'; // T ? S=slow ?

	ASignFollow						= 'SignStNm_follow';
	ASignCome						= 'SignStNm_come';

	AFlareArmUp						= 'FlarStGDNt2';

	AJoggNoGun						= 'JoggStAlFt0';

	AElectrocutionStand				= 'ElecStAlNt0';
	AElectrocutionLaid				= 'ElecBdAlNt0';
	AElectrocutionSit				= 'ElecSitAlNt0';
	AElectrocution					= AElectrocutionStand;//AElectrocution depends on sleeping of not
}

//-----------------------------------[Frederic Blais - 28 Aug 2003]-----
// SetSpecialSet (This function should be call every frame)
//------------------------------------------------------------------------
event SetSpecialSet(AnimSet NewSet, bool bIsSetA)
{
	bAdditiveSet = true;

	if (bIsSetA)
		SpecialSetA = NewSet;
	else
		SpecialSetB = NewSet;
}

//-----------------------------------[Frederic Blais - 28 Aug 2003]-----
// NotifySwitchBrain
//------------------------------------------------------------------------
event NotifySwitchBrain(EAIPawn P)
{
	local name PeekIn, PeekOut, PeekTran, PeekShoot, PeekThrow;

	PeekIn    = APeekIn;
	PeekOut   = APeekOut;
	PeekTran  = APeekTran;
	PeekShoot = APeekShoot;
	PeekThrow = APeekThrow;

	APeekIn    = P.APeekIn;
	APeekOut   = P.APeekOut;
	APeekTran  = P.APeekTran;
	APeekShoot = P.APeekShoot;
	APeekThrow = P.APeekThrow;

	P.APeekIn    = PeekIn;
	P.APeekOut   = PeekOut;
	P.APeekTran	 = PeekTran;
	P.APeekShoot = PeekShoot;
	P.APeekThrow = PeekThrow;

}

//-----------------------------------[Frederic Blais - 28 Aug 2003]-----
// UpdatePeekingAnimationSet
//------------------------------------------------------------------------
event UpdatePeekingAnimationSet(int bIsRight, bool bCrouch, bool bBTW)
{
	local bool bRight;

	//Special case: Peeking UP
	if (bIsRight == 2)
	{
		APeekOut = AWaitGU;
		if (AI.bFlashlight)
		{
			APeekIn = APeekCrGDFd;
			APeekTran = APeekCrTrUp_Light;
		}
		else
		{
			APeekIn = AWaitCrouchGD;
			APeekTran = APeekCrTrUp;
		}
		APeekShoot = AShotStGuNt;

		return;
	}

	if (bIsRight == 1)
		bRight = true;
	else
		bRight = false;


	//Standard Left crouch peeking
	if (!bRight && bCrouch && !bBTW)
	{
		APeekIn = APeekCrBgLt;
		APeekOut = APeekCrEdLt;
		if (AI.bFlashlight)
			APeekTran = APeekCrTrLt_Light;
		else
			APeekTran = APeekCrTrLt;
		APeekShoot = AShotCrPkLt;
		APeekThrow = AThroCrPkLt;
	}

	//Standard Left stand peeking
	if (!bRight && !bCrouch && !bBTW)
	{
		APeekIn = APeekStBgLt;
		APeekOut = APeekStEdLt;
		if (AI.bFlashlight)
			APeekTran = APeekStTrLt_Light;
		else
			APeekTran = APeekStTrLt;
		APeekShoot = AShotStPkLt;
		APeekThrow = AThroStPkLt;
	}

	//BTW Left stand peeking
	if (!bRight && !bCrouch && bBTW)
	{
		APeekIn = ABackStAlNt;
		APeekOut = ABackStAlNL;
		if (AI.bFlashlight)
			APeekTran = ABackStAlBL_Light;
		else
			APeekTran = ABackStAlBL;
		APeekShoot = '';
		APeekThrow = ABackStAlGl;
	}

	//Standard Right crouch peeking
	if (bRight && bCrouch && !bBTW)
	{
		APeekIn = APeekCrBgRt;
		APeekOut = APeekCrEdRt;
		if (AI.bFlashlight)
			APeekTran = APeekCrTrRt_Light;
		else
			APeekTran = APeekCrTrRt;
		APeekShoot = AShotCrPkRt;
		APeekThrow = AThroCrPkRt;
	}

	//Standard Right stand peeking
	if (bRight && !bCrouch && !bBTW)
	{
		APeekIn = APeekStBgRt;
		APeekOut = APeekStEdRt;
		if (AI.bFlashlight)
			APeekTran = APeekStTrRt_Light;
		else
			APeekTran = APeekStTrRt;
		APeekShoot = AShotStPkRt;
		APeekThrow = AThroStPkRt;
	}

	//BTW Right stand peeking
	if (bRight && !bCrouch && bBTW)
	{
		APeekIn = ABackStAlNt;
		APeekOut = ABackStAlNR;
		if (AI.bFlashlight)
			APeekTran = ABackStAlBR_Light;
		else
			APeekTran = ABackStAlBR;
		APeekShoot = '';
		APeekThrow = ABackStAlGr;
	}
}



//---------------------------------------[Frederic Blais - 12 Mars 2004]-----
//
//
//------------------------------------------------------------------------
event SetDammageAnims(optional bool bShortAnim)
{
	if (bWantsToCrouch)
	{
		// Crouching
		switch (WeaponStance)
		{
			case 0:
				ADeadHead                   = 'FallStNmBf0';
				ADeadArmLeft                = 'FallStNmAL0';
				ADeadArmRight               = 'FallStNmAR0';
				ADeadLegLeft                = 'FallStNmLL0';
				ADeadLegRight               = 'FallStNmRL0';

				AHurtHandLeft				= 'HurtStNmbG2';
				AHurtHandRight				= 'HurtStNmbd2';
				AHurtFootLeft				= 'HurtStNmjg2';
				AHurtFootRight				= 'HurtStNmjd2';
				AHurtHead				    = '';
				break;

			case 1:
				AHurtHandLeft				= 'HurtStNmbG2';
				AHurtHandRight				= 'HurtStNmbd2';
				AHurtFootLeft				= 'HurtStNmjg2';
				AHurtFootRight				= 'HurtStNmjd2';
				AHurtHead				    = '';
				break;

			case 2:
				AHurtHandLeft				= 'HurtStNmbG2';
				AHurtHandRight				= 'HurtStNmbd2';
				AHurtFootLeft				= 'HurtStNmjg2';
				AHurtFootRight				= 'HurtStNmjd2';
				AHurtHead				    = '';
				break;
		}
	}
	else
	{
		// Standing
		switch (WeaponStance)
		{
			case 0:
				ADeadHead                   = 'FallStNmBf0';
				ADeadArmLeft                = 'FallStNmAL0';
				ADeadArmRight               = 'FallStNmAR0';
				ADeadLegLeft                = 'FallStNmLL0';
				ADeadLegRight               = 'FallStNmRL0';

				AHurtHandLeft				= 'HurtStNmbG2';
				AHurtHandRight				= 'HurtStNmbd2';
				AHurtFootLeft				= 'HurtStNmjg2';
				AHurtFootRight				= 'HurtStNmjd2';
				AHurtHead				    = '';
				break;

			case 1:
				AHurtHandLeft				= 'HurtStNmbG2';
				AHurtHandRight				= 'HurtStNmbd2';
				AHurtFootLeft				= 'HurtStNmjg2';
				AHurtFootRight				= 'HurtStNmjd2';
				AHurtHead				    = '';
				break;

			case 2:
				AHurtHandLeft				= 'HurtStNmbG2';
				AHurtHandRight				= 'HurtStNmbd2';
				AHurtFootLeft				= 'HurtStNmjg2';
				AHurtFootRight				= 'HurtStNmjd2';
				AHurtHead				    = '';
				break;
		}
	}
}

function PlayReload(optional bool upperOnly, optional bool bigTween, optional name AnimName)
{
}
function GetReactionAnim(out name Anim, out name AnimB, out float BlendAlpha, optional eReactionAnimGroup ReactionGroup)
{
}
event CheckForTransition(MoveFlags NewMoveFlags)
{
}
event GetRandomWaitAnim(out name ReturnName)
{
}
function bool IsExtraWaiting(optional int f)
{
	return false;
}


//---------------------------------------[Frederic Blais - 25 Sep 2001]-----
//
// Description
//		Intended to check EAIController state and ensure that our
//		MoveFlags match the current state.
//
// Input
//		NewMoveFlags :
//
//------------------------------------------------------------------------

event MoveFlags UpdateMoveFlagState(MoveFlags NewMoveFlags, optional bool _bForceAware)
{
	return NewMoveFlags;
}

//----------------------------------------[Frederic Blais - 6 Mar 2002]-----
//
//
//------------------------------------------------------------------------

function NotifyShotJustMissed(Pawn Instigator)
{
	AI.NotifyShotJustMissed(Instigator);
}



//---------------------------------------[Frederic Blais - 25 Apr 2002]-----
//
// Description
//		Check for entering flashlight zone.
//
//------------------------------------------------------------------------
function SetVolumeZone(bool bEntering, EVolume Volume)
{
	/*if (Volume.bFlashlightVolume)
	{
		if (bEntering)
			AI.bInFlashlightVolume = true;
		else
			AI.bInFlashLightVolume = false;
	}*/

	Super.SetVolumeZone(bEntering, Volume);
}


//---------------------------------------[Frederic Blais - 17 Apr 2002]-----
//
// Description
//		Re-definition of base EPawn PlayNarrowLadderOutBottom.
//
//------------------------------------------------------------------------

function PlayNarrowLadderOutBottom()
{
	if (m_currentHand == CHLEFT)
		PlayAnimOnly(ANLOutBottomLeft);
	else
		PlayAnimOnly(ANLOutBottomRight);
}

function PlayNarrowLadderTopUp(float rate)
{
	switch (m_currentHand)
	{
		case CHLEFT:
			PlayAnimOnly(ANLTopUpLeft, rate);
			break;
		case CHRIGHT:
			mirrorAnim(true);
			PlayAnimOnly(ANLTopUpLeft, rate);
			break;
	}
	m_currentHand = CHNONE;
}

function PlayNarrowLadderUp(float rate)
{
	switch (m_currentHand)
	{
		case CHLEFT:
			PlayAnimOnly(ANLUpLeft, rate);
			m_currentHand = CHRIGHT;
			break;
		case CHRIGHT:
			MirrorAnim(true);
			PlayAnimOnly(ANLUpLeft, rate);
			m_currentHand = CHLEFT;
			break;
	}
}

function bool PlayNarrowLadderDown(float rate)
{
	switch (m_currentHand)
	{
		case CHLEFT:
			MirrorAnim(true);
			PlayAnimOnly(ANLUpLeft, rate, , true);
			m_currentHand = CHRIGHT;
			return false;
		case CHRIGHT:
			PlayAnimOnly(ANLUpLeft, rate, , true);
			m_currentHand = CHLEFT;
			return false;
	}
}

//----------------------------------------[Frederic Blais - 1 May 2002]-----
//
// Description
//		Get appropriate weapon selection animation.
//
//------------------------------------------------------------------------

function name GetWeaponSelectAnim()
{
	if (bIsCrouched)
	{
		// weapon selection depends on the handedness of the weapon this AI owns
		switch (WeaponHandedness)
		{
			case 0:
				return '';

			case 1:
				return 'DrawCrAlLb1';

			case 2:
				return 'DrawCrAlBg2';
		}
	}
	else
	{
		// weapon selection depends on the handedness of the weapon this AI owns
		switch (WeaponHandedness)
		{
			case 0:
				return '';

			case 1:
				return 'DrawStAlLb1';

			case 2:
				return 'DrawStAlBg2';
		}
	}
}


//----------------------------------------[Frederic Blais - 2 May 2002]-----
//
// Description
//		Item selection depends on current crouch / uncrouch status.
//
//------------------------------------------------------------------------

function name GetItemSelectAnim()
{
	if (!PendingItem.bIsProjectile)
		return '';
	if (bIsCrouched)
		return 'ThroCrAlBgH';
	else
		return 'ThroStAlBgH';
}


//----------------------------------------[Frederic Blais - 5 May 2002]-----
//
// Description
//		Play damage animation.
//
//------------------------------------------------------------------------
function PlayHitE(int PillTag, Vector HitLocation, Vector Momentum)
{
	local Name		AnimName;
	local bool		bMirror;

	if ((bDontPlayDamageAnim)
		|| AI.Pattern.bProne
		|| (Velocity != vect(0, 0, 0))
		|| (Acceleration != vect(0, 0, 0))
		|| (!bCollides)
		|| (((Level.TimeSeconds < (m_fDamageAnimTimer + 3.0)) && (Health > 0)))
		|| ((Health <= 0) && ((PillTag == P_Head) || (VSize(momentum) > 80.0f)))
		|| (AI.IsInState('s_Jump'))
		|| AI.bLadderMode)
	{
		bPlayPreDeathAnim = false;
		return;
	}

	SetDammageAnims();
	m_fDamageAnimTimer = Level.TimeSeconds;

	Switch (PillTag)
	{
		case P_Head:
		case P_LBody:
		case P_LChest:
		case P_RBody:
		case P_RChest:
			AnimName = AHurtHead;
			break;

		case P_LUpperArm:
		case P_LForeArm:
		case P_LHand:
			AnimName = AHurtHandLeft;
			break;

		case P_RUpperArm:
		case P_RForeArm:
		case P_RHand:
			AnimName = AHurtHandRight;
			break;

		case P_LThigh:
		case P_LCalf:
		case P_LFoot:
			AnimName = AHurtFootLeft;
			break;

		case P_RThigh:
		case P_RCalf:
		case P_RFoot:
			AnimName = AHurtFootRight;
			break;
	}

	//log("*** PillTag: " $ PillTag $ " Anim name: " $ AnimName);

	if (AnimName == '')
	{
		bPlayPreDeathAnim = false;
		return;
	}

	if ((AI != None) && (AI.Pattern != None) && (!AI.bNotResponsive) && !bInTransition)
	{
		AI.Pattern.Goal_Anim('IDTransition', , 30, AnimName, , , AI.Enemy.Location, , , , , true, , , , , , true, true);
	}
}




function PlayNPCGear()
{
	if (SoundWalkingRatio < 0.65)
		PlaySound(GearSoundWalk, SLOT_SFX);
	else
		PlaySound(GearSoundRun, SLOT_SFX);
}

function bool PressingFire()
{
	if (controller == None)
		return false;
	else
		return  EAIController(controller).bfiring;
}

cpptext
{
	/*
	 *  AEAIPawn methods.
	 */

	virtual void					PostScriptDestroyed();
	virtual void					PostLoad();
	virtual void					SetBasicPatternClass(UClass* BasePatternClass);
	virtual UClass*					GetBasicPatternClass();
	virtual void					SwitchInventory(INT Index1, INT Index2);
	virtual void					AddInventory(UClass* EInventoryItemClass);
	virtual void					DelInventory(INT Index);
    virtual TArray<class UClass*>	GetInventory();
	virtual INT 					GetBarkBank();
    virtual void					RemoveSubNavMeshReferences(ANavMeshActor* NavMeshActor, FName SubNavMeshID);
            void					GetBoneNames( TArray<FVector>& Points );
    virtual void					GetEyeInfo( FVector &EyeLocation, FVector &EyeDirection, FCoords *pEyeCoords = NULL );
    virtual void					DrawDebugInfo(FRenderInterface* RI);
    virtual INT					    IsBlockedBy( const AActor* Other, DWORD TraceFlags ) const;
    virtual void					ChooseDeath(INT PillTag, const FVector &momentum, EDamageType DamageType);
    virtual void            		TouchRain( UWeather *poWeather = NULL );
    virtual void            		UnTouchRain( UWeather *poWeather = NULL );
    virtual void            		GetHollywoodPosDir(FVector &vLoc, FVector &vDir);
	virtual void					DisableAIToggled(UBOOL bDisable);
	virtual UBOOL					IsUsingFlashlight();
	virtual void					SetIKFocus(FVector& Focus);
			void					AimFlashlight(FVector& Focus);
			void					ResetFlashlightBone();
	virtual void					Spawned();
	virtual void					NotifyBump(AActor *Other, int Pill);
	virtual UBOOL					IsReallyDisable();
	virtual FLOAT					GetMoveSpeed( MoveFlags MoveFlag );
	virtual void					PutHelmet();
	virtual void					SetStress(UBOOL bCheckIfDisable=true);
	virtual void					SendPostAttackPatternEvent();
	virtual UBOOL                   CollectTextures(TArray<UTexture*> &tex, const FZoneBits *_zonebits = NULL);
	virtual UBOOL					CheckVisibilityCone( FVector& Point );
	virtual UBOOL                   CollectStaticMeshes(TArray<UStaticMesh*> &smeshes, const FZoneBits *_zonebits = NULL);
	virtual void 					StartMouthMotion(USound* Sound);
	virtual void 					StopMouthMotion();

	private:
		// Transitions test methods.
		static UBOOL TestForStartWalk( AEAIPawn* EPawn, eTestOrigin eOrigin, MoveFlags eCurrentMoveFlag, const FVector& vOldDestination, const FVector& vCurrentDestination, const FVector& vCurrentDirection, const FVector& vWantedDirection, FVector vDistToGoal, UBOOL bNeedToStopAtGoal, UBOOL bGoingToFurniture );
		static UBOOL TestForStartRun( AEAIPawn* EPawn, eTestOrigin eOrigin, MoveFlags eCurrentMoveFlag, const FVector& vOldDestination, const FVector& vCurrentDestination, const FVector& vCurrentDirection, const FVector& vWantedDirection, FVector vDistToGoal, UBOOL bNeedToStopAtGoal, UBOOL bGoingToFurniture );
		static UBOOL TestFor180DegreeTurn( AEAIPawn* EPawn, eTestOrigin eOrigin, MoveFlags eCurrentMoveFlag, const FVector& vOldDestination, const FVector& vCurrentDestination, const FVector& vCurrentDirection, const FVector& vWantedDirection, FVector vDistToGoal, UBOOL bNeedToStopAtGoal, UBOOL bGoingToFurniture );
		static UBOOL TestForTurnOnSpot( AEAIPawn* EPawn, eTestOrigin eOrigin, MoveFlags eCurrentMoveFlag, const FVector& vOldDestination, const FVector& vCurrentDestination, const FVector& vCurrentDirection, const FVector& vWantedDirection, FVector vDistToGoal, UBOOL bNeedToStopAtGoal, UBOOL bGoingToFurniture );
		static UBOOL TestForWalkStop( AEAIPawn* EPawn, eTestOrigin eOrigin, MoveFlags eCurrentMoveFlag, const FVector& vOldDestination, const FVector& vCurrentDestination, const FVector& vCurrentDirection, const FVector& vWantedDirection, FVector vDistToGoal, UBOOL bNeedToStopAtGoal, UBOOL bGoingToFurniture );
		static UBOOL TestForRunStop( AEAIPawn* EPawn, eTestOrigin eOrigin, MoveFlags eCurrentMoveFlag, const FVector& vOldDestination, const FVector& vCurrentDestination, const FVector& vCurrentDirection, const FVector& vWantedDirection, FVector vDistToGoal, UBOOL bNeedToStopAtGoal, UBOOL bGoingToFurniture );
		static UBOOL TestForSwitchPos( AEAIPawn* EPawn, eTestOrigin eOrigin, MoveFlags eCurrentMoveFlag, const FVector& vOldDestination, const FVector& vCurrentDestination, const FVector& vCurrentDirection, const FVector& vWantedDirection, FVector vDistToGoal, UBOOL bNeedToStopAtGoal, UBOOL bGoingToFurniture );
		static void PushSwitchPosTransition( AEAIPawn* EPawn, AEAIPawn* pOther, MoveFlags eCurrentMoveFlag );
		static void PushStartWalkTransition( AEAIPawn* EPawn, const FVector& vWantedDirection, const FVector& vCurrentDirection, MoveFlags eCurrentMoveFlag, UBOOL &bCurrentTransitionCanBeInterupted, FLOAT fTargetMovementRatio, FLOAT f2DDistanceToDest );
		static void PushStartRunTransition( AEAIPawn* EPawn, const FVector& vWantedDirection, const FVector& vCurrentDirection, MoveFlags eCurrentMoveFlag, UBOOL &bCurrentTransitionCanBeInterupted, FLOAT fFloat1, FLOAT fFloat2 );
		static void Push180DegreeTurnTransition( AEAIPawn* EPawn, const FVector& vWantedDirection, const FVector& vCurrentDirection, MoveFlags eCurrentMoveFlag, UBOOL &bCurrentTransitionCanBeInterupted, FLOAT fFloat1, FLOAT fFloat2 );
		static void PushTurnOnSpotTransition( AEAIPawn* EPawn, const FVector& vWantedDirection, const FVector& vCurrentDirection, MoveFlags eCurrentMoveFlag, UBOOL &bCurrentTransitionCanBeInterupted, FLOAT fFloat1, FLOAT fFloat2 );
		static UBOOL TestDestination( AEAIPawn* EPawn, eCommandAnimType eAnimType, FLOAT fAngle, float f2DDistanceToDest, FVector& out_TestLocation );
		static void PushStartWalkCommands( AEAIPawn* EPawn, UBOOL bTurningRight, const FVector& vNormalizedDir, const FVector& vCurrentDirection, MoveFlags eCurrentMoveFlag, FLOAT fTargetMovementRatio, const FVector& vDestination );
		static void PushTurnOnSpotCommands( AEAIPawn* EPawn, const FVector& vWantedDirection, const FVector& vCurrentDirection, MoveFlags eCurrentMoveFlag );
		static UBOOL CanPerformSwitchTransition( AEAIPawn* EPawn );
		UBOOL	TestWalkStopFeet( FName& SmallStepAnim, FLOAT fInitialSpeed, FLOAT fFinalSpeed, FLOAT fDistance, FLOAT& fStopTime, UBOOL bRight );
		FLOAT	ComputeAnimPercent( FName& SmallStepAnim, FLOAT fInitialSpeed, FLOAT fFinalSpeed, FLOAT fStopDistance, FLOAT& fStopTime );
		UBOOL	TestWalkFinalFrame( FLOAT fPercentAtGoal, UBOOL bRight, FLOAT fSlowdownDistance );
		UBOOL	TestRunStopFeet( FName& SmallStepAnim, FLOAT fInitialSpeed, FLOAT fFinalSpeed, FLOAT fDistance, FLOAT& fStopTime, UBOOL bRight );
		UBOOL	TestRunFinalFrame( FLOAT fPercentAtGoal, UBOOL bRight, FLOAT fSlowdownDistance );

	public:
		// Get method for transition methods pointers.
		virtual TransitionTestMethod	GetTransitionTestMethod( eTransitionCategory eCategory );
		virtual PushTransitionMethod	GetPushTransitionMethod( eTransitionCategory eCategory );
		virtual void					RemoveSkelMeshInst();
		virtual UBOOL					CheckConeOfVision( FVector &Point, INT EnemyIndex = 0 );
		virtual UBOOL					CanSwitchBrain( AEAIPawn* pOther );
		UBOOL							CanPerform180DegreeTurn();
		void							GetTurnAnims( eCommandAnimType eAnimType, FLOAT fAngle, AEPawn* EPawn, FName& out_Anim1, FName& out_Anim2 );
		void							GetSwitchAnim( MoveFlags eCurrentMoveFlag, AEAIPawn* pOther, float& out_fRate, FName& out_Anim );
		virtual void MakeSkelMeshInst();
}

defaultproperties
{
    m_BedInOffset=(X=75.000000)
    m_BedOutOffsetR=(X=30.000000,Y=85.000000)
    m_BedOutOffsetL=(X=30.000000,Y=-85.000000)
    m_ChairInOffsetFront=(X=62.000000,Y=9.000000)
    m_ChairInOffsetRight=(Y=60.900002)
    m_ChairInOffsetLeft=(Y=-60.900002)
    m_ChairAnimOffsetFront=(X=35.000000,Y=10.000000)
    m_ChairAnimOffsetRight=(X=15.000000,Y=65.000000)
    m_ChairAnimOffsetLeft=(X=20.000000,Y=-55.000000)
    EyeBoneName="BF L Eye"
    UpperBodyBoneName="B Spine2"
    ToeRightBoneName="B R Toe0"
    ToeLeftBoneName="B L Toe0"
    HeadBoneName="B Head"
    NeckBoneName="B Neck"
    DyingGaspRadius=900.000000
    KnockedGaspRadius=250.000000
    ElectrocutedGaspRadius=400.000000
    IntuitionTime=0.750000
    YawTurnSpeed=65000
    ABlendGrab=(m_forward="grabstalbk0",m_backward="grabstalbk0",m_forwardRight="grabstalrt0")
    AWaitTweenTime=0.200000
    GroundSpeed=400.000000
    AirControl=0.350000
    CrouchHeight=60.000000
    CrouchRadius=35.000000
    bDisableAI=True
    m_NarrowLadderArmsRadius=10.000000
    bIsNPCPawn=True
    ColFlagNPCVision=ECF_None
    InteractionClass=Class'Echelon.ENpcZoneInteraction'
}
