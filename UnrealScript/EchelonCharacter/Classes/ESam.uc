//===============================================================================
//  [sam]
//===============================================================================
class ESam extends EPawn;

#exec OBJ LOAD FILE=..\Sounds\FisherVoice.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_MaskingSound.uax
#exec OBJ LOAD FILE=..\Sounds\Coop_Agents_Dlg.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_SamOrganic.uax

var float FireTimer;

function PostBeginPlay()
{
	local MeshAnimation Anim;
	local int i;

	Mesh = EchelonLevelInfo(Level).SamMesh;

	if (Mesh != None)
	{
		Anim = MeshAnimation(DynamicLoadObject("ESam.SamBase", class'MeshAnimation'));
		LinkSkelAnim(Anim);

		if (Level.bMultiplayerMap)
		{
			Anim = MeshAnimation(DynamicLoadObject("CoopAnims.CoopBase", class'MeshAnimation'));
			LinkSkelAnim(Anim);
		}

		// load movespecific anims
		for (i = 0; i < Level.PlayerAnims.Length; i++)
		{
			if (Level.PlayerAnims[i] != None)
				LinkSkelAnim(Level.PlayerAnims[i]);
		}
	}

	//initialize bone ik chains to solve
	LeftArmChainIKID = CreateBoneChain();
	AddBoneToChain(LeftArmChainIKID, 'B L UpperArm');
	AddBoneToChain(LeftArmChainIKID, 'B L ForeArm');
	AddBoneToChain(LeftArmChainIKID, 'B L Hand');
	SetIKCompFlag(LeftArmChainIKID, IKCOMP_LEFTARM);
	//
	RightArmChainIKID = CreateBoneChain();
	AddBoneToChain(RightArmChainIKID, 'B R UpperArm');
	AddBoneToChain(RightArmChainIKID, 'B R ForeArm');
	AddBoneToChain(RightArmChainIKID, 'B R Hand');
	SetIKCompFlag(RightArmChainIKID, IKCOMP_RIGHTARM);

	LeftLegChainIKID = CreateBoneChain();
	AddBoneToChain(LeftLegChainIKID, 'B L Thigh');
	AddBoneToChain(LeftLegChainIKID, 'B L Calf');
	AddBoneToChain(LeftLegChainIKID, 'B L Foot');
	SetIKCompFlag(LeftLegChainIKID, IKCOMP_LEFTFEET | IKCOMP_USEANIMDIFF);
	SetIKWalkZValues(LeftLegChainIKID, -90f, 0.0f);
	SetIKFullExtensionDelta(LeftLegChainIKID, 3.0f);


	RightLegChainIKID = CreateBoneChain();
	AddBoneToChain(RightLegChainIKID, 'B R Thigh');
	AddBoneToChain(RightLegChainIKID, 'B R Calf');
	AddBoneToChain(RightLegChainIKID, 'B R Foot');
	SetIKCompFlag(RightLegChainIKID, IKCOMP_RIGHTFEET | IKCOMP_USEANIMDIFF);
	SetIKWalkZValues(RightLegChainIKID, -90f, 0.0f);
	SetIKFullExtensionDelta(RightLegChainIKID, 3.0f);

	BMaxBreath = 600;	//Sam`s breath is fixed to 600
	usedis = 1;

	SetNumFeetIKFloorNormal(8);

	if (Level.m_eMissionDifficulty == EMISSIONDIFFICULTY_EASY)
	{
		Health = 450;
	}
	else if (Level.m_eMissionDifficulty == EMISSIONDIFFICULTY_HARD || Level.m_eMissionDifficulty == EMISSIONDIFFICULTY_ELITE) // Joshua - Solo Elite
	{
		Health = 150;
	}
	else
	{
		Health = 300;
	}

	bRemoveJesusPose = true;

	Super.PostBeginPlay();
}

//------------------------------------------------------------------------
// Description
//		Called from Epawn to play special animations after an idle time
//------------------------------------------------------------------------
event GetRandomWaitAnim(out name ReturnName)
{
	local float r;
	local float CamPan;
	CamPan = Vector(Controller.Rotation) Dot Vector(Rotation);

	r = FRand();
	if (!bIsCrouched)
	{
		if (r <= 0.25f)
			ReturnName = 'prsostalaa0';
		else if (r <= 0.50f)
			ReturnName = 'prsostalbb0';
		else if (r <= 0.75f && CamPan > 0.5)
			ReturnName = 'prsostalcc0';
		else
			ReturnName = 'prsostaldd0';
	}
	else
	{
		if (r <= 0.50f)
			ReturnName = 'prsocralaa0';
		else
			ReturnName = 'prsocralbb0';
	}
}

event Force2DIK(bool in_state)
{
	local EPlayerController Epc;

	Super.Force2DIK(in_state);

	Epc	= EPlayerController(Controller);
	Epc.SetFeetIK(in_state);
}

function Touch(Actor Other)
{
	local EVolume volume;
	local EPlayerController Epc;

	Super.Touch(Other);

	// While EVolumeTrigger is not a volume
	volume			= EVolume(Other);
	Epc				= EPlayerController(Controller);

	if (volume != None && volume.bIsVolume && volume.bSplitJump)
	{
		//will make Sam look up left and right showing the intention of a split jump
		Epc.m_LookatDesiredState = Epc.ELOOK_SplitJumpZone;
	}
}

function bool IsExtraWaiting(optional int f)
{
	local name CurrentAnimSeq;
	CurrentAnimSeq = GetAnimName();

	switch (f)
	{
		case 0:
			return CurrentAnimSeq == EPlayerController(Controller).SpecialWaitAnim ||
				   CurrentAnimSeq == 'prsostalaa0' ||
				   CurrentAnimSeq == 'prsostalbb0' ||
				   CurrentAnimSeq == 'prsostalcc0' ||
				   CurrentAnimSeq == 'prsostaldd0' ||
				   CurrentAnimSeq == 'prsocralaa0' ||
				   CurrentAnimSeq == 'prsocralbb0';
			break;

		case 1:
			return CurrentAnimSeq == EPlayerController(Controller).SpecialWaitAnim ||
				   CurrentAnimSeq == 'prsostalaa0' ||
				   CurrentAnimSeq == 'prsostalbb0' ||
				   CurrentAnimSeq == 'prsostalcc0' ||
				   CurrentAnimSeq == 'prsostaldd0';
			break;

		case 2:
			return CurrentAnimSeq == 'prsocralaa0' ||
				   CurrentAnimSeq == 'prsocralbb0';
			break;
	}

}

//---------------------------------------[David Kalina - 10 Apr 2001]-----
//
// Description
//		Set up Player Animations
//
//------------------------------------------------------------------------
function InitAnims()
{
	// Default (Same For Every MoveFlag)
	AJumpForwardR					= 'jumpstalfdr';
	AJumpForwardL					= 'jumpstalfdl';
	AJumpStart						= 'jumpStAlUm0';
	ALandHi							= 'landStAlHi0';
	ALandLow						= 'landStAlLo0';
	ALandQuiet						= 'landCrAlQt0';
	ALandAttack						= 'LandStAkDn0';
	AFall							= 'fallstaldn0';
	AFallFree						= 'fallstalfr0';
	AFallQuiet						= 'fallstaldn0';
	ADamageHeadShotForward			= 'painstamrt0';
	ADamageHeadShotBack				= 'painstamrt0';
	ADamageChestForward				= 'painstamrt0';
	ADamageChestBack				= 'painstamrt0';
	ADamageChestLeft				= 'painstamrt0';
	ADamageChestRight				= 'painstamrt0';
	ADamageArmLeft					= 'painstamrt0';
	ADamageArmRight					= 'painstamrt0';
	ADamageLegLeft					= 'painstamrt0';
	ADamageLegRight					= 'painstamrt0';
	ATurnRight						= 'turnstalnt0';
	ATurnRight180					= 'TurnStNmNt0_180';
	ATurnRight180End				= 'TurnStNmNt0_180E';
	ATurnRightCr180					= 'TurnCrNmNt0_180';
	ATurnRightCr180End				= 'TurnCrNmNt0_180E';
	ATurnRightCrouch				= 'turncralnt0';
	AStopSt							= 'JoggStSpFd0';
	AStopCr							= 'JoggCrSpFd0';
	ASearchBody						= 'srchcralfd0';
	APlaceWallMine					= 'minestalfd0';
	ADoorOpenLt						= 'doorstallt0';
	ADoorOpenRt						= 'doorstalrt0';
	ADoorTryOpenLt					= 'doorstallkL';
	ADoorTryOpenRt					= 'doorstallkR';

	ANLUpRight						= 'laddstalupr';
	ANLOutBottomRight				= 'LaddStAlIOR';
	ANLTopUpRight					= 'laddstaleur';
	ANLInTop						= 'laddstalbu0';
	ANLTopDownRight					= 'laddstalbur';
	ANLInBottom						= 'laddstalior';
	ANLWaitRight					= 'laddstalntr';
	ANLWaitTop						= 'laddstalnt0';
	ANLSlideDown					= 'laddstaldn0';

	AGrabSqeeze						= 'GrabStAlIn4';

	ABaseStAnim.m_Relax				= 'WalkStRxFd0';
//	ABaseStAnim.m_Wait				= 'WalkStNmFd0_Nts';
	ABaseStAnim.m_Wait				= 'WalkStSlFd0';
	ABaseStAnim.m_Walk				= 'WalkStNmFd0';
	ABaseStAnim.m_Jog				= 'JoggStNmFd0';
	ABaseCrAnim.m_Relax				= 'WalkCrRxFd0';
	ABaseCrAnim.m_Wait				= 'WalkCrNmFd0';//WalkCrSlFd0';
	ABaseCrAnim.m_Walk				= 'WalkCrNmFd0';
	ABaseCrAnim.m_Jog				= 'JoggCrNmFd0';

	AGCTEStAnims.m_Relax			= 'WalkStRxFd0';//'WalkStNmFd0_Nts';
	AGCTEStAnims.m_Wait				= 'WalkStSlFd0';//'WalkStNmFd0_Nts';
	AGCTEStAnims.m_Walk				= 'WalkStNmFd0';	//'WalkStSkFd0';
	AGCTEStAnims.m_Jog				= 'JoggStNmFd0';	//'JoggStNmFd0';
	AGCTECrAnims.m_Relax			= 'WalkCrNmFd0';
	AGCTECrAnims.m_Wait				= 'WalkCrSkFd0';
	AGCTECrAnims.m_Walk				= 'WalkCrSkFd0';
	AGCTECrAnims.m_Jog				= 'JoggCrNmFd0';

	AICTEStAnims.m_Relax			= 'WalkStRxFd0';//'WalkStNmFd0_Nts';
	AICTEStAnims.m_Wait				= 'WalkStSlFd0';//'WalkStNmFd0_Nts';
	AICTEStAnims.m_Walk				= 'WalkStNmFd0';	//'walkstalfd4';
	AICTEStAnims.m_Jog				= 'JoggStNmFd0';	//'JoggStNmFd0';
	AICTECrAnims.m_Relax			= 'WalkCrAlFd4';
	AICTECrAnims.m_Wait				= 'WalkCrAlFd4';
	AICTECrAnims.m_Walk				= 'WalkCrAlFd4';
	AICTECrAnims.m_Jog				= 'JoggCrNmFd0';

	ATCTEStAnims.m_Relax			= 'WalkStRxFd0';//'WalkStNmFd0_Nts';
	ATCTEStAnims.m_Wait				= 'WalkStSlFd0';//'WalkStNmFd0_Nts';
	ATCTEStAnims.m_Walk				= 'WalkStNmFd0';	//'walkstalfd4';
	ATCTEStAnims.m_Jog				= 'JoggStNmFd0';	//'JoggStNmFd0';
//	ATCTECrAnims.m_Relax			= 'WalkCrCtFd4';
//	ATCTECrAnims.m_Wait				= 'WalkCrCtFd4';
//	ATCTECrAnims.m_Walk				= 'WalkCrCtFd4';
	ATCTECrAnims.m_Relax			= 'WalkCrAlFd4';
	ATCTECrAnims.m_Wait				= 'WalkCrAlFd4';
	ATCTECrAnims.m_Walk				= 'WalkCrAlFd4';
	ATCTECrAnims.m_Jog				= 'JoggCrNmFd0';

	AGrabStart					= 'grabstalbg4';

	ASplitWait					= 'spltstalnt0';
	ASplitWaitSM				= 'spltsmalnt0';
}

function SwitchAnims()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);

	// Nothing in hand
	if (WeaponStance == 0)
	{
/*		if ((EPC != None) && IsHurt())
		{
			// Hurt anims
			AWait						= 'WaitStHtFd0';
			AWaitCrouch					= 'WaitCrHtFd0';
			AWaitCrouchIn				= 'WaitCrHtBg0';
			AWalk						= 'WalkStHtFd0';
			AWalkCrouch					= 'WalkCrHtFd0';
			AJogg						= 'JoggStHtFd0';
			AJoggCrouch					= 'JoggCrHtFd0';
			ATurnRight					= 'TurnStHtNt0';
			ATurnRightCrouch			= 'TurnCrHtNt0';
		}
		else
		{*/
			// Normal anims

		AssignAnimStPack(ABaseStAnim);
		AssignAnimCrPack(ABaseCrAnim);
//			AWait						= 'WalkStNmFd0_Nts';
//			AWaitCrouch					= 'WalkCrNmFd0_Nts';
//			AWait						= 'waitStNmFd0';
//			AWaitCrouch					= 'waitCrNmFd0';
//			AWaitCrouchIn				= 'WaitCrNmBg0';
		AWaitCrouchIn				= 'WalkCrNmFd0';
//			AWalk						= 'WalkStNmFd0';
//			AWalkCrouch					= 'WalkCrNmFd0';
//			AJogg						= 'JoggStNmFd0';
//			AJoggCrouch					= 'JoggCrNmFd0';
		ATurnRight					= 'TurnStNmNt0';
		ATurnRightCrouch			= 'TurnCrWkNt0_180';
	//}

		ARappelWait					= 'raplstalnt0';

		AGrabWait					= 'grabstalnt4';
		AGrabReleaseKnock			= 'grabstalko0';
		AGrabRetinalStart			= 'GrabStCpBg4';
		AGrabRetinalWait			= 'GrabStCpNt4';
		AGrabRetinalEnd				= 'GrabStCpEd4';
		if (Epc != None && Epc.bStripped)
			ABlendGrab.m_backward		= 'Lc11GrabStAlBk4_nude';
		else
			ABlendGrab.m_backward		= 'grabstalbk4';

	}

	// One handed weapon
	else if (WeaponStance == 1)
	{
		ARelax						= 'waitStSpNt1';
		AWait						= 'waitStSpNt1';

		ARelaxCrouch				= 'waitCrSpFd1';
		AWaitCrouch					= 'waitCrSpFd1';
		AWaitCrouchIn				= 'WaitCrSpbg1';

		AReload						= 'ReloStSpFd1';
		AReloadCrouch				= 'ReloCrSpFd1';
		ARappelWait					= 'RaplStSpNt1';

		AGrabWait					= 'grabstalnt1';
		AGrabReleaseKnock			= 'grabstalko1';
		AGrabRetinalStart			= 'GrabStCpBg4';
		AGrabRetinalWait			= 'GrabStCpNt4';
		AGrabRetinalEnd				= 'GrabStCpEd4';
	}

	// Maingun
	else
	{
//		AWait						= 'waitStSpFd2';
		ARelax						= 'WalkStRxFd0';
		AWait						= 'waitStSpNt2';

		ARelaxCrouch				= 'waitCrSpFd2';
		AWaitCrouch					= 'waitCrSpFd2';
		AWaitCrouchIn				= 'WaitCrSpbg2';

		AReload						= 'ReloStSpFd2';
		AReloadCrouch				= 'ReloCrSpFd2';
		ARappelWait					= 'RaplStSpNt2';
	}

}

function PlayNarrowLadderOutBottom()
{
	if (m_currentHand == CHLEFT)
	{
		MirrorAnim(false);
		PlayAnimOnly(ANLOutBottomRight, , 0.15, true);
	}
	else
	{
		MirrorAnim(true);
		PlayAnimOnly(ANLOutBottomRight, , 0.15, true);
	}
}

function PlayNarrowLadderUp(float rate)
{
	switch (m_currentHand)
	{
		case CHNONE:
			MirrorAnim(false);
			PlayAnimOnly('LaddStAlBgR', rate);
			m_currentHand = CHLEFT;
			break;
		case CHLEFT:
			MirrorAnim(true);
			PlayAnimOnly(ANLUpRight, rate);
			m_currentHand = CHRIGHT;
			break;
		case CHRIGHT:
			MirrorAnim(false);
			PlayAnimOnly(ANLUpRight, rate);
			m_currentHand = CHLEFT;
			break;
	}
}

function bool PlayNarrowLadderDown(float rate)
{
	switch (m_currentHand)
	{
		case CHNONE:
			MirrorAnim(false);
			PlayAnimOnly(ANLTopUpRight, rate, , true);
			m_currentHand = CHLEFT;
			return true;
		case CHLEFT:
			MirrorAnim(false);
			PlayAnimOnly(ANLUpRight, rate, , true);
			m_currentHand = CHRIGHT;
			return false;
		case CHRIGHT:
			MirrorAnim(true);
			PlayAnimOnly(ANLUpRight, rate, , true);
			m_currentHand = CHLEFT;
			return false;
	}
}

function PlayNarrowLadderSlideDown(float tweenTime)
{
	MirrorAnim(false);
	m_currentHand = CHNONE;
	LoopAnimOnly(ANLSlideDown, , tweenTime);
}

function PlayNarrowLadderWait(float tweenTime)
{
	switch (m_currentHand)
	{
		case CHNONE:
			MirrorAnim(false);
			LoopAnimOnly(ANLWaitTop, , tweenTime);
			break;
		case CHLEFT:
			MirrorAnim(false);
			LoopAnimOnly(ANLWaitRight, , tweenTime);
			break;
		case CHRIGHT:
			MirrorAnim(true);
			LoopAnimOnly(ANLWaitRight, , tweenTime);
			break;
	}
}

function PlayNarrowLadderTopUp(float rate)
{
	switch (m_currentHand)
	{
		case CHLEFT:
			MirrorAnim(false);
			PlayAnimOnly(ANLTopUpRight, rate);
			break;
		case CHRIGHT:
			MirrorAnim(true);
			PlayAnimOnly(ANLTopUpRight, rate);
			break;
	}
	m_currentHand = CHNONE;
}

function Tick(float DeltaTime)
{
	local EInteractObject Interaction;
	local ECoopInteractVolume CoopVolume;
	ForEach TouchingActors(class'EInteractObject', Interaction)
		Interaction.Touch(self);

	if (Level.bMultiplayerMap)
	{
		ForEach TouchingActors(class'ECoopInteractVolume', CoopVolume)
		{
			CoopVolume.Touch(self);
		}
	}

	if (IsBodyEffected())
	{
		if (FireTimer <= 0)
			FireTimer = 1.f;
		else
		{
			FireTimer -= DeltaTime;

			if (FireTimer <= 0)
				AttenuateEffect(1);
		}
	}

	if (ShouldPlaySpecialWait() && !Level.bMultiplayerMap)
		PlaySound(Sound'SCX_Barks_SamOrganic.Play_random_Sam_Org_Tired', SLOT_Barks);

	Super.Tick(DeltaTime);
}

function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, vector HitNormal, Vector momentum, EDamageType DamageType, optional int PillTag)
{
	local Controller Killer;
	local EPlayerController EPC;
	local vector crossRes;
	local bool bAlreadyDead;
	local int sideDamage;
	local int backUpHealth;
	local float pctloss;

	backUpHealth = Health;
	bAlreadyDead	= (Health <= 0);

	//log("SAM TAKE DAMAGE [" $ name $ "]: damage[" $ damage $ "] by[" $ instigatedBy $ "] type[" $ GetEnum(enum'edamagetype', DamageType) $ "] pill[" $ pilltag $ "] health[" $ health $ "] ex[" $ AmbientDamagePerSeconds $ "/" $ AmbientDamageFromFire $ "] [" $ GetStateName() $ "]");

	//log("Invincible: " $ EPlayerController(Owner).bInvincible $ "; Memorably: " $ EPlayerController(Owner).bMemorablyInvincible);

	if (Controller == None ||
		EPlayerController(Owner).bInvincible ||
		EPlayerController(Owner).bMemorablyInvincible ||
		(bKeepNPCAlive && Health == 1)) // in trans and already at minimum: dont play sound or shake
		return;

	// Experimental
	EPC = EPlayerController(Controller);
	if ((Vector(Controller.Rotation) cross momentum).Z > 0.0)
		sideDamage = 1;
	else
		sideDamage = -1;

	// No camera movement for already dead player
	if (!bAlreadyDead)
	{
		if ((DamageType == DM_Crush) || (DamageType == DM_Fire))
			EPC.m_camera.Shake(sideDamage * 800, 20000, 5000);
		else if (DamageType == DM_None)
			EPC.m_camera.Hit(sideDamage * 500, 3000);
		else if (DamageType != DM_Electrostatic)
			EPC.m_camera.Shake(200, 10000, 2500);
	}

	// Check to be sure there is a pill .. else, use body pill
	GetApproxPillFromHit(PillTag, DamageType, HitLocation);

	// friendly fire ON/OFF
	if (!eGame.b_friendlyFire && instigatedBy != None && instigatedBy.bIsPlayerPawn && (instigatedBy != self))
	{
		log("Friendly fire OFF");
		damage = 0;
	}

	if (!bAlreadyDead)
	{
		Level.AddTotals(GST_damageTaken, float(Min(Health, damage)));
	}

	// Gives real damage depending on the hit zone
	ResolveDamage(instigatedBy, damage, PillTag, DamageType);
	// iliyas  added cheats
	//Health = 100;
//log(" Health");

	// If knocked but not on head
	if (DamageType == DM_Knock && PillTag != P_Head)
		DamageType = DM_None;

	// In all case, spawn flames on burned actor
	ManageEffect(momentum, DamageType);

	// Used during transition where Sam would pop if killed
	if (!bAlreadyDead && bKeepNPCAlive)
		Health = Max(1, Health);

	// play damage animations
	if (Health > 0)
	{
		ResolveDamageType(instigatedBy, PillTag, momentum, DamageType);

		if (Level.bMultiplayerMap)
		{
			if ((instigatedBy != None) && instigatedBy.bIsNPCPawn)
			{
				if (Controller.IsInState('s_PlayerWalking'))
				{
					if (!IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Ask_Hel'))
						PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Ask_Hel', SLOT_Ambient);
				}
				else
				{
					if (!IsPlaying(Sound'Coop_Agents_Dlg.Play_Com_Mov_Hit'))
						PlaySound(Sound'Coop_Agents_Dlg.Play_Com_Mov_Hit', SLOT_Ambient);
				}
			}
		}
		else
		{
			switch (DamageType)
			{
				case DM_None:
				case DM_Knock:
				case DM_Electrocution:
				case DM_Crush:
				case DM_Fire:
					if (!Level.bMultiplayerMap)
					{
						if (!IsPlaying(Sound'FisherVoice.Play_Random_FisherHitWeapon'))
							PlaySound(Sound'FisherVoice.Play_Random_FisherHitWeapon', SLOT_Barks);
					}
					else
					{
						if (!IsPlaying(Sound'FisherVoice.Play_random_CO_HitWeapon'))
							PlaySound(Sound'FisherVoice.Play_random_CO_HitWeapon', SLOT_Barks);
					}
					break;

				case DM_Stun:
					break;

				default:
					if (!Level.bMultiplayerMap)
					{
						if (!IsPlaying(Sound'FisherVoice.Play_Random_FisherCough'))
							PlaySound(Sound'FisherVoice.Play_Random_FisherCough', SLOT_Barks);
					}
					else
					{
						if (!IsPlaying(Sound'FisherVoice.Play_random_CO_Cough'))
							PlaySound(Sound'FisherVoice.Play_random_CO_Cough', SLOT_Barks);
					}
					break;
			}
		}
		//apply facial depending on source of damage
		pctloss = Health;
		pctloss = pctloss / backUpHealth;
		//log("pctloss" $ pctloss $ ", health" $ Health $ ", backuphealth" $ backUpHealth);
		ApplyFacialDamageEmotion(pctloss, DamageType);
	}
	else if (!bAlreadyDead)
	{
		if ((Controller != None) && ((Controller.GetStateName() == 's_Grab') || (Controller.GetStateName() == 's_GrabTargeting')))
		{
			if ((EPlayerController(Controller).m_AttackTarget != None) && (Damage  > 1000) && (DamageType == DM_Crush))
				EPlayerController(Controller).m_AttackTarget.TakeDamage(1000, self, vect(0, 0, 0), vect(0, 0, 0), vect(0, 0, 0), DM_Crush, 0);
		}

		AddExtraLinkTest();
		SwitchAnims();
		//The controller launches the sounds because all the sounds from an actor are killed in DiedE
		if (!Level.bMultiplayerMap)
			EPlayerController(Controller).PlaySound(Sound'FisherVoice.Play_Random_FisherDy', SLOT_SFX);
		else
			EPlayerController(Controller).PlaySound(Sound'FisherVoice.Play_CO_Die', SLOT_SFX);

		if (!Level.bMultiplayerMap)
		{
			StartFadeOut(4.0f);
			//Play death music here!
			if (EchelonLevelInfo(Level).MusicObj != None)
				EchelonLevelInfo(Level).MusicObj.GotoState('s_DeadSam');
		}

		if (instigatedBy != None)
		{
			Killer = instigatedBy.Controller;
		}

		DiedE(Killer, PillTag, momentum, true, DamageType);
		ApplyDamageImpulse(DamageType, PillTag, momentum * 2.0, Hitlocation);

		//apply facial depending on source of damage
		pctloss = Health / backUpHealth;
		//log("pctloss" $ pctloss $ ", health" $ Health $ ", backuphealth" $ backUpHealth);
		ApplyFacialDamageEmotion(pctloss, DamageType);
	}
}

function ResolveDamage(Pawn InstigatedBy, out int Damage, out int PillTag, out EDamageType DamageType)
{
	if ((DamageType == DM_Gas || DamageType == DM_GasStickyCam) && FRand() > 0.5)
		Damage = 0;

	Super.ResolveDamage(InstigatedBy, Damage, PillTag, DamageType);
}

function ResolveDamageType(Pawn InstigatedBy, int PillTag, vector Momentum, EDamageType DamageType)
{
	if (DamageType == DM_None)
		return;

	switch (DamageType)
	{
		case DM_Electrocution:
			// This should happen only in memorable moment to prevent Sam from dying
			// from the moment he gets electrocuted to the end of the memorable
			if (!Level.bMultiplayerMap)
				EPlayerController(Controller).bMemorablyInvincible = true;
			Electrocuted(InstigatedBy);
			break;
	}
}

event BaseChange()
{
	local EPawn npc;

	npc = EPawn(Base);

	if (ESam(Base) != none)
	{
		if ((Self.Owner.GetStateName() != 's_otherPlayerBelow') && (EPawn(Base).Health > 0))
		{
			// fill m_tmpDirection of the player that moves
			EPlayerController(Self.Owner).m_tmpDirection = EPlayerController(Base.Owner).EPawn.Location;

			PlayerController(Self.Owner).GotoStateSafe('s_otherPlayerBelow');
			PlayerController(Base.Owner).GotoStateSafe('s_otherPlayerOnTop');
		}
		return;
	}
	else if (npc != None)
	{
		Level.AddTotals(GST_numDropAttack, 1);
		npc.BodyFallType = BF_Speed;
		npc.TakeDamage(npc.Health / 2, self, npc.Location, vect(0, 0, 1), vect(0, 0, -1), DM_Knock, P_Head);
	}
	/*else if (Base != None && Base.bFixedRotationDir && Base.RotationRate != rot(0, 0, 0))
	{
		// based on automatic rotating object
		SetPhysics(PHYS_Falling);
		Move(vect(0, 0, -5));
	}*/
}

function DropAllItems(optional bool bAccessoriesOnly)
{
//	log("dropallitem state" $ GetStateName());
	if (GetStateName() != 's_Dying')
	{
		if (HandItem != None)
		{
			//don't forceaway if Sam dies, let the weapon drop on floor by itself
			EPlayerController(Self.Owner).ForceGunAway(true);
		}
	}
}

state s_Unconscious
{
	function BeginState()
	{
		local EchelonPlayerStart eps;
		local int i;
		Super.BeginState();
		eps = EchelonPlayerStart(Controller.StartSpot);
		if (eps.UnconsciousPatternID != '' && eps.UnconsciousLabel != '')
		{
			for (i = 0; i < (eps.UnconsciousEAIZonesToDisable).Length; ++i)
			{
				(eps.UnconsciousEAIZonesToDisable[i]).EnableZone(false, self);
			}
			EchelonLevelInfo(Level).SendPatternEvent(eps.UnconsciousPatternID, eps.UnconsciousLabel);
		}
		SetTimer(eps.UnconsciousTimer, false);
	}

	function Timer()
	{
		local EchelonPlayerStart eps;
		local vector upMove;
		upMove.Z = 80.0;
		eps = EchelonPlayerStart(Controller.StartSpot);
		if (eps.UnconsciousRevivePoint != None)
		{
			EPlayerController(Controller).ReviveSam();
			SetLocation(eps.UnconsciousRevivePoint.Location + upMove);
			SetRotation(eps.UnconsciousRevivePoint.Rotation);
			Controller.Pawn.SetCollisionSize(Controller.Pawn.StandRadius, Controller.Pawn.StandHeight);
			Controller.Pawn.Move(-upMove);
			Trigger(self, self, 'SAM_Captured');
		}
	}
}

function bool PressingFire()
{
	local EPlayerController Epc;
	Epc	= EPlayerController(Controller);

	if (Epc.bStopInput || Epc.bBlockInput)
		return false;

	if (Epc.ActiveGun != None && Epc.ActiveGun.eROFMode == ROF_Auto)
		return (Epc.aFire >= 0.9 && Epc.bFire != 0);//added "&& Epc.bFire != 0" to fix Bug 23147
	else
		return Super.PressingFire();
}

defaultproperties
{
    EyeBoneName="B Head"
    UpperBodyBoneName="B Spine1"
    ToeRightBoneName="B R Toe0"
    ToeLeftBoneName="B L Toe0"
    HeadBoneName="B Head"
    NeckBoneName="B Neck"
    RClavicleBoneName="B R Clavicle"
    DynInitialInventory(0)=Class'EchelonIngredient.EF2000'
    DynInitialInventory(1)=Class'EchelonIngredient.EFn7'
    DynInitialInventory(2)=Class'EchelonIngredient.EOpticCable'
    Sounds_Move=Sound'SCX_Special.Play_Sam_Move'
    ABlendMovement=(m_forward="WalkStNmFd0",m_backward="WalkStNmFd0",m_forwardLeft="WalkStNmFd0",m_backwardLeft="None",m_forwardRight="WalkStNmFd0",m_backwardRight="None")
    ABlendMovementCrouch=(m_forward="WalkCrNmFd0",m_backward="WalkCrNmFd0",m_forwardLeft="WalkCrNmFd0",m_backwardLeft="None",m_forwardRight="WalkCrNmFd0",m_backwardRight="None")
    ABlendFence=(m_forward="fencstalup0",m_backward="fencstaldn0",m_forwardLeft="fencstallt0",m_backwardLeft="None",m_forwardRight="fencstalrt0",m_backwardRight="None")
    ABlendGrab=(m_forward="grabstalbk1",m_backward="None",m_forwardLeft="None",m_backwardLeft="None",m_forwardRight="grabstalrt1",m_backwardRight="None")
    ABlendSniping=(m_forward="walkStSpFd2",m_backward="walkStSpFd2",m_forwardLeft="walkStSpRt2",m_backwardLeft="None",m_forwardRight="walkStSpRt2",m_backwardRight="None")
    ABlendSnipingCrouch=(m_forward="walkCrSpFd2",m_backward="walkCrSpBk2",m_forwardLeft="walkCrSpLt2",m_backwardLeft="None",m_forwardRight="walkCrSpRt2",m_backwardRight="None")
    PawnSampleBrightness(0)=(BoneName="B Head",Brightness=0.000000)
    PawnSampleBrightness(1)=(BoneName="B Spine",Brightness=0.000000)
    PawnSampleBrightness(2)=(BoneName="B Spine1",Brightness=0.000000)
    PawnSampleBrightness(3)=(BoneName="B Spine2",Brightness=0.000000)
    PawnSampleBrightness(4)=(BoneName="B R UpperArm",Brightness=0.000000)
    PawnSampleBrightness(5)=(BoneName="B R Forearm",Brightness=0.000000)
    PawnSampleBrightness(6)=(BoneName="B R Hand",Brightness=0.000000)
    PawnSampleBrightness(7)=(BoneName="B L UpperArm",Brightness=0.000000)
    PawnSampleBrightness(8)=(BoneName="B L Forearm",Brightness=0.000000)
    PawnSampleBrightness(9)=(BoneName="B L Hand",Brightness=0.000000)
    PawnSampleBrightness(10)=(BoneName="B R Thigh",Brightness=0.000000)
    PawnSampleBrightness(11)=(BoneName="B R Calf",Brightness=0.000000)
    PawnSampleBrightness(12)=(BoneName="B R Foot",Brightness=0.000000)
    PawnSampleBrightness(13)=(BoneName="B L Thigh",Brightness=0.000000)
    PawnSampleBrightness(14)=(BoneName="B L Calf",Brightness=0.000000)
    PawnSampleBrightness(15)=(BoneName="B L Foot",Brightness=0.000000)
    PillLookupTable(1)=(DmgMod=33,Bone="B Head")
    PillLookupTable(9)=(DmgMod=17,Bone="B Spine1")
    bCanJump=True
    GroundSpeed=400.000000
    JumpZ=520.000000
    AirControl=0.100000
    CrouchHeight=60.000000
    CrouchRadius=35.000000
    ProneHeight=20.000000
    ProneRadius=35.000000
    Health=300
    mUseHumanIK=True
    bTravel=True
    bIsPlayerPawn=True
}
