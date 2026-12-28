//=============================================================================
// EPawn
//
// Base Pawn class for Echelon Gametype.
// Defines all high-level animation sequencing and management.
// Also:
//      Will take damage and die.
//      Will draw currently selected item / misc. attachments.
//=============================================================================

class EPawn extends Pawn
	hideCategories(EchelonModifier, Havok, Pawn, Surface, Wind)
	abstract
	native;

#exec OBJ LOAD FILE=..\Animations\NPC.ukx
//#exec OBJ LOAD FILE=..\Animations\05_displace_skel.ukx
#exec OBJ LOAD FILE=..\Sounds\FisherFoley.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Special.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicExperience.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicInexperience.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_FisherFoleyFinal.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_NpcFoley.uax
#exec OBJ LOAD FILE=..\Sounds\Coop_FoleyMoves.uax
#exec OBJ LOAD FILE=..\Sounds\FisherEquipement.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Gun.uax

const TWOOVERPI = 0.63661977236758134307553505349006;

const NUMBREATHVAL = 10;

const INERTTWEEN = 0.3;


//Awareness infos
Struct native StressInfo
{
	var float		HFieldOfView;
	var float		VFieldOfView;
	var float		MaxVisionDistance;
	var	float		UpgradeFactor;
};


//
// Pawn general pointers
//
var		EchelonGameInfo			eGame;
var		EInventory				FullInventory;
var		EGameplayObject			HandItem;				// item in hand (does not have to be a weapon)
var		EFlashLight				FlashLight;
var		EInventoryItem			PendingItem;			// transition is about to select this item.
var		EWeapon					CurrentWeapon;			// weapon presently equipped (will always match hand-item - doing this so we don't have to cast continually)
var		int						WeaponStance;			// 0 = nothing in hands, 1 = one handed weapon, 2 = 2-handed weapon, etc. -- for EQUIPPED weapons
var		int						WeaponHandedness;		// same as WeaponStance but stays the same throughout for the weapon we possess
var		vector					TargetLocation;			// position at which we are aiming (presently used only by player)
var		int						HavokPhantom;
var		int						HavokRigidBody;
var		float					EPawn_PerfTimer;
var		float					StartSpasm;
var		float					m_LastSplashTime;
var		Controller				KnockedBy;
var		EPhysics				BasicPhysics;
var		StressInfo				StressInfos[2];
var		int						StressLevel;
var		bool					bHasHolster;

var		bool					bNPCOnPlayer;
var		bool					bPreUnconscious;
var		bool					bIsInert;
var		bool					bStrafeBack;
var		bool					bIsStealth;
var		bool					bIsSTW;
var()	bool					bIsCleanerDude;
var		bool					bIsOtomo;
var		bool					bIsShetland;
var()	bool					bIsMorgenholt;
var()	bool					bIsFriendly;
var()	bool					bKnockKills;
var()	bool					bNoGrabInteraction; //Sam won't be able to grab this pawn
var()	bool					bNoCTE_OnMe; //Sam won't do the CTE on this pawn if set to true
var		bool					bWasCrouched;
var		bool					bInexperienced;
var		bool					bWantsElec;
var		bool					bIgnoreDamage;
var		bool					BInspire;		//Breathe in?
var		bool					bForcedRelaxPose;
var		bool					m_topHanging;
var		bool					m_topClimbing;
var		bool					m_UseInertRot;
var		bool					bLeftSideDoor;
var		bool					bBlockedDoor;
var		bool					bFacialAnimation;
var		bool					bEyeAnimation;
var		bool					bCloseEyes;
var		bool					bBackward;
var     bool					bGunUp;
var		bool					bIsUsingStairs;			// use for changing animation set when the Pawn is using stairs
var		bool					bResetToIdlePose;		// use to match current anim with wait/walk anim pose
var		bool					m_bSetAnimPosition;		// Specify that we want to set the animation position in the UpdateMovementAnimation method.
var		bool					m_bCustomTweenTime;		// Specify if we use the tween time in m_fTweenTime when switching animation.
var		bool					m_bOverlayAnimActive;
var		bool					m_bStopOverlayAnimationAtTargetRatio;
var		bool					bDoNotSubscribeToChangedActorManager;
var		bool					bDontPlayDamageAnim;
var		bool    				bPlayPreDeathAnim;
var		bool					bAdditiveSet;
var(AI) bool					bIgnoreInitialPlayAnim;
var(AI)(General) bool			bKeepNPCAlive;
var(AI)(Enemies) bool			bDoRealDamageToNPCs;
var		bool					bDontPlayBarks;     //If set to true, the NPC will never bark.
var bool						bNoHearing;
var bool						bNoSeeing;
var bool						bIgnoreSearchRequest;			//NPC will not respond to search stimulis
var bool						bNoVisualModifier;
var bool						bCannotStress;
var	bool						bKilledByPlayer;
var bool						bKnockedByPlayer;
var	bool						bLock;							//When in radio communication
var bool						bIsStunned;
var bool						bCanUseGasAnim;
var	bool  						CurrentFoot;
var()(CTE) editconst bool		bCTEModeSwitch;			//used for Sam when he enters or quits a mode
var	bool						bInTransition;				// set when in the s_Transition state
var bool						wasRolled;
var bool						bUseThermalVision;
var bool						bNoMorePostSearchAttack;	//Will not trigger post search/attack anymore
var bool						bAmbientDamage;
var bool						m_BarkMouthOpen; //needs this for barks to make noisemotion on the jaw and head
var	bool						bNPCGrabbedHandled;

var		float					fInertTime;
var		float                   n1;				//perlin
var		float                   n2;
var		float                   n3;
var		float                   n4;
var		float                   n5;
var		float					BAlphabreath;			//Alpha for breathe, avoids glitches
var		float					BDelta;			//Delta for breathe
var		float					BScared;		//accumulator for scared value
var		float					BHanged;			//Delta for breathe
var		float					BMaxBreath;		//To give randomness in NPC breathing from one to another
var		float					BVel_timer;		//used to accumulate the breath values at every seconds
var		byte					BVel_ind;		//used to accumulate the breath values
var		float					BVel[NUMBREATHVAL];		//Breathing speed (circular array of 10 values, to accumulates the velocity to attenuate slowly the respiration by taking the average of the values)
var		EEmotion				Emotions;
var		float					ToRelaxTimeSt;	//seconds before the relax anim comes in
var		float					ToRelaxTimeCr;	//seconds before the relax anim comes in
var		float					RelaxTimer;		//timer accumulator for the relax anim
var		float					LastForceRelaxTimeStamp; //keeps track of last time Sam was forced
var		float					RotationSpeed;	//
var		float					InertSleep;			// percent to Sleep before ragdoll
var		int						numPulledOff;
var		EDummyActor				m_pDummy;
var		float					m_HeadNoiseTimer; //how long do we look there
var		Rotator					m_HeadNoiseDir;	//where do we noise it
var		float					m_RightArmNoise;	//current alpha of the arm noise.
var		float					m_RightArmNoiseTarget; //set the alpha of the arm noise.
var		float					m_MainGunupNoiseTarget;
var		float					m_MainGunupNoise;
var		float					m_GunupNoiseTarget;
var		float					m_GunupNoise;
var		float					m_GrabColonelNoiseTarget;
var		float					m_GrabColonelNoise;
var		float					m_MirrorNoise;
var		float					m_MirrorNoiseTarget;
var		float					m_fDelayBetweenSeeEnemyMessages;

//Level of difficulty
var		float					fStunnedTime;
var		float					fFragPercentageReaction;
var		float					fVisibilityDecreaseFactor;
var		float					fBulletDamage;

var(AI)(Search)	float			SearchAccuracy;

//
// Geometric object specific
//
var()(GEO)vector					m_HoistOffset;
var()(GEO)vector					m_HoistCrOffset;
var()(GEO)vector					m_HoistFeetOffset;
var()(GEO)vector					m_HoistFeetCrOffset;
var()(GEO)vector					m_HoistWaistOffset;
var()(GEO)vector					m_HoistWaistCrOffset;
var()(GEO)vector					m_NLOutTopAnimOffset;
var()(GEO)vector					m_POutTopAnimOffset;
var		eClimbingHand			m_currentHand;
var		vector					m_geoTopPoint;
var		vector					m_geoBottomPoint;
var		vector					m_geoNormal;
var		vector					InertDest;
var		rotator					InertRot;

var float TurnDegrees;	//used to decide if we do a 180 degree turn or a 90 degree or anything besides it

//Bed variable
var		vector					m_BedInOffset;
var		vector					m_BedOutOffsetR;
var		vector					m_BedOutOffsetL;

//Chair variable
var		vector					m_ChairInOffsetFront,
								m_ChairInOffsetRight,
								m_ChairInOffsetLeft,
								m_ChairAnimOffsetFront,
								m_ChairAnimOffsetRight,
								m_ChairAnimOffsetLeft;


//
// Animation specific
//
var		float					m_fAnimPosition;		// Specify where to set animation in the UpdateMovementAnimation method.
var		float					m_fTweenTime;			// Tween time used when switching animation.
var		float					NextBlinkTime;
var		float					NextEyeTime;
var		int						NextEyeX;
var		int						NextEyeY;
var		int						EyeBoneIndex;			//index of eyebonename for faster processing
var		name					EyeBoneName;
var		name					UpperBodyBoneName;		// use this to blend over the upper body
var		name					ToeRightBoneName;
var		name					ToeLeftBoneName;
var		name					HeadBoneName;
var		name					NeckBoneName;
var		name					RClavicleBoneName;
var		float					TargetRatio;
var		float					TargetMult;

// Overlay Anim.
var		float					m_fActualOverlayAnimRatio;
var		float					m_fTargetOverlayAnimRatio;
var		float					m_fOverlayAnimRatioSpeed;
var		float					m_fOverlayAnimGroundSpeed;
var		name					m_OverlayAnimName;

// multiplayer
var		name					SpecialAnim;			// TODO - create a struct, special animation block

var		Sound					m_BarkSound;		//needs this for barks to make noisemotion on the jaw and head
var		float					m_BarkMouthTimer;	//time that mouth is opening or closing
var		float					m_BarkFixedTimeForCoop; //cannot use IsPlaying in coop for divergence fix, so make a 3 seconds talk when NPC need to talk
//
// Accesory stuff
//
enum eAccInfo
{
	EACC_NoBlock_Detach,
	EACC_NoBlock_NoDetach,
	EACC_Block_Detach,
	EACC_Block_NoDetach,
};

struct native stAccessoryInfo
{
	var() class<EAccessory>	AccClass;
	var() EGameplayObject	AccPickedGo;
	var() eAccInfo			AccInfo;
	var() StaticMesh		AccMesh;
	var() name				AccTag;
	var() int				AccDummy;
	var   EGameplayObject	AccGo;
};
var()(Accessory) array<stAccessoryInfo>	Accessories;


//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//AI STUFF     ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

enum EAIControllerState
{
	EAIS_Default,
	EAIS_Dead,
	EAIS_Unconscious
};

enum EBodyFallLevel
{
	BF_None,
	BF_Quiet,
	BF_Medium,
	BF_Loud,
	BF_Speed
};

struct native AnimSet
{
	// Wait
	var Name	m_WaitStand;
	var Name	m_WaitCrouch;

	// Move
	var Name	m_MoveStand;
	var Name	m_MoveCrouch;

	// Move Speed
	var float	m_fMoveStandSpeed;
	var float	m_fMoveCrouchSpeed;

	// Aiming
	var Name	m_AimLeft;
	var Name	m_AimRight;

	// Turn standing
	var Name	m_StandTurnLeftA;
	var Name	m_StandTurnLeftB;
	var Name	m_StandTurnLeftC;
	var Name	m_StandTurnLeftD;
	var float	m_fStLWalkAnimStartPos;
	var vector	m_vStLRootPos;
	var Name	m_StandTurnRightA;
	var Name	m_StandTurnRightB;
	var Name	m_StandTurnRightC;
	var Name	m_StandTurnRightD;
	var float	m_fStRWalkAnimStartPos;
	var vector	m_vStRRootPos;
	var Name	m_TurnOnSpotLeftA;
	var Name	m_TurnOnSpotLeftB;
	var Name	m_TurnOnSpotLeftC;
	var Name	m_TurnOnSpotRightA;
	var Name	m_TurnOnSpotRightB;
	var Name	m_TurnOnSpotRightC;

	// Turn crouch
	var Name	m_CrouchTurnLeftA;
	var Name	m_CrouchTurnLeftB;
	var Name	m_CrouchTurnLeftC;
	var float	m_fCrLWalkAnimStartPos;
	var vector	m_vCrLRootPos;
	var Name	m_CrouchTurnRightA;
	var Name	m_CrouchTurnRightB;
	var Name	m_CrouchTurnRightC;
	var float	m_fCrRWalkAnimStartPos;
	var vector	m_vCrRRootPos;
};

struct native SDefend
{
	var() bool			bUseDefend;
	var() Actor			StaticPoint;
	var() Actor			CenterPoint;	//Center point of the defend zone
	var() float			DefendRadius;	//furthest distance from CenterPoint I can go
	var() float			GiveUpRadius;	//the limit radius before I give up defend behavior
	var() array<Actor>	CheckPoints;
};

//Barks
var BarkClasses BarkBank;

//Navigation
var NavMeshActor	PendingNavMesh;
var	name			PendingSubNavMesh;

//General
var	class<EPattern>					BasicPatternClass;
var Array<class<EInventoryItem> >	DynInitialInventory;
var		float						TimeOfDeath;

//Stats
var(AI)(Stats)	bool	bNotAlteringPlayerIdentifiedStats;
var(AI)(Stats)	bool	bNotInStats;
var(AI)(Stats)	bool	bNotInStatsIfBodySeen;
var(AI)(Stats)	bool	bZeroStats;

//Team
var	EPawn	PPartner;		//2 by 2 patrol
var	EPawn	SPartner;		//2 by 2 search

//Gun
var		float			GunAccuracy;
var		float			MinGunAccuracy;
var		float			MaxGunAccuracy;
var		bool			bUseNonLethalWeapon;
var		bool			bUseLethalWeapon;

//Noise
var(AI)(Noise)	float	DyingGaspRadius;				// distance dying gasp noise will reach - maybe depend on weapon?
var(AI)(Noise)	float	KnockedGaspRadius;				// " for when NPC is knocked out
var(AI)(Noise)	float	ElectrocutedGaspRadius;			// " for when NPC is electrocuted

//Vision
var(AI)(Vision)	float	m_VisibilityConeAngle;          // Angle of NPC's visibility, in degrees
var(AI)(Vision) float	m_VisibilityMaxDistance;        // Maximum distance at which an NPC can detect something
var(AI)(Vision)	float	m_VisibilityAngleVertical;		// Angle of NPC's visibility +/- the XY plane
var(AI)(Vision)	bool	bUseVisualModifier;

//Behavior
var	EMachinery			Machinery;  //use machinery behavior
var	editinline SDefend	DefendInfo; //defend position

//Animation
var float	m_fDamageAnimTimer;
var AnimSet m_AnimSetA, m_AnimSetB;
var	AnimSet	SpecialSetA;
var	AnimSet	SpecialSetB;

var(AI)(General) EAIControllerState		InitialAIState;


var	vector		RefVect;
var MoveFlags	BaseMoveFlags;					// currently selected set of animations for movement
var	float		IntuitionTime;					// how long AI will continue to "know" where player is after losing him ..


var Actor				KillerActor;
var	ESpeechDispatcher	SpeechDispatcher;		// Speech dispatcher link

// for visibility average
var float VisAverageArray[10];
var int	  CurrentVisIndex;
var	int	  CurrentYawDiff; //for rotation

var Sound GearSoundFall;
var Sound GearBodyFall;



// all these structs correspond directly with the ESurfaceType enum in Texture.uc
// I use explicit names instead of index referencing for clarity when modifying properties in the editor
var()(Sound)	Sound			Sounds_Move;			//Main sound resource for walk, jump, run, etc...
var()(Sound)	Sound			Sounds_Barks;
var             Sound           Sounds_AttackMove;
var             Sound           Sounds_AttackGetDown;
var             Sound           Sounds_AttackStop;

var				EBodyFallLevel  BodyFallType;
var				ESurfaceType	LastMaterial;
var				ESoundAction	LastAction;

var (Sound)(WT) SoundData Sound WalkieTalkie_Normal_Play;
var (Sound)(WT) SoundData Sound WalkieTalkie_Normal_Stop;
var (Sound)(WT) SoundData Sound WalkieTalkie_Dead_Play;
var (Sound)(WT) SoundData Sound WalkieTalkie_Dead_Stop;

// blending
var(Movement)	int				YawTurnSpeed;			// used for player and for upper body rotations for NPC
var(Movement)	int				TurnSpeed_Default;		// specify different general turning speeds per AI state
var(Movement)	float			MaxAimAngle_Default;	// maximum angles for aiming by state
var(Movement)	float			MaxLookAtAngle_Default;

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
enum ECTEModes
{
	ECTEM_Normal,
	ECTEM_GCTE,
	ECTEM_ICTE,
	ECTEM_TCTE
};

var()(CTE) editconst ECTEModes	eCTEMode;				//used for Sam when he is in CTE

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


// animation names - set according to pawn state
struct native SAnimBlend
{
	var Name	m_forward;
	var Name	m_backward;
	var Name	m_forwardLeft;
	var Name	m_backwardLeft;
	var Name	m_forwardRight;
	var Name	m_backwardRight;
};	// m_backwardLeft and m_backwardRight can be none

var		SAnimBlend				ABlendMovement;
var		SAnimBlend				ABlendMovementCrouch;
var		SAnimBlend				ABlendFence;
var		SAnimBlend				ABlendGrab;
var		SAnimBlend				ABlendSniping;
var		SAnimBlend				ABlendSnipingCrouch;


//used for cte and normal walk/wait and jog anim
struct native SAnimPack
{
	var Name	m_Relax;
	var Name	m_Wait;
	var Name	m_Walk;
	var Name	m_Jog;
};

var		SAnimPack				ABaseStAnim;
var		SAnimPack				ABaseCrAnim;

var		SAnimPack				AGCTEStAnims;
var		SAnimPack				AGCTECrAnims;
var		SAnimPack				AICTEStAnims;
var		SAnimPack				AICTECrAnims;
var		SAnimPack				ATCTEStAnims;
var		SAnimPack				ATCTECrAnims;
//facial/emotions anims
var		name					AFacialNeutral,
								AFacialAnger,
								AFacialSurprise,
								AFacialSmile,
								AFacialHate,
								AFacialFear,
								AFacialLaugh,
								AFacialScream,
								AFacialTired,
								AFacialStunned,
								AFacialPain,
								AFacialDead,
								AFacialSuffer,
								AFacialIntrigued;

//lipsync/Phonemes
//var		name					ALipSyncIY,
//								ALipSyncIH,
//								ALipSyncAA,
//								ALipSyncW,
//								ALipSyncNLTD,
//								ALipSyncMPB,
//								ALipSyncFV,
//								ALipSyncTHDH,
//								ALipSyncSHZH,
//								ALipSyncKG;

var		name					AStandUpF,
								AStandUpFGU,
								ASitDownF,
								AWaitSitT,
								AWaitSitS,

								ASitFront1R,
								ASitFront1L,
								ASitFront2,
								ASitFront3,

								ASitRight1R,
								ASitRight1L,
								ASitRight2,
								ASitRight3,

								ASitLeft1R,
								ASitLeft1L,
								ASitLeft2,
								ASitLeft3,

								ASittStFsBg,
								ASittStFsMd,
								AStandUpRightSide,
								AStandUpLeftSide,
								ASitWaitDesk,
								ABedLayDownR,
								ABedLayDownL,
								ABedGetUpL,
								ABedGetUpR,
								ABedGetUpQuickL,
								ABedGetUpQuickR,
								ABedWait,
								ABedScratch;

var		float					AWaitTweenTime;

var		name					AWait,
								AWaitGD,
								AWaitGU,
								ARelax,
								AWaitIn,
								AWaitOut,
								AWaitCrouch,
								AWaitCrouchGD,
								AWaitCrouchGU,
								ARelaxCrouch,
								AWaitCrouchIn,
								AWalk,
								AWalkGD,
								AWalkGD_Light,
								AWalkGU,
								AWalkGU_Light,
								AWalkCrouch,
								AWalkCrouchGD,
								AWalkCrouchGD_Light,
								AWalkCrouchGU,
								AJogg,
								AJoggGD,
								AJoggGD_Light,
								AJoggGU,
								AJoggGU_Light,
								AJoggCrouch,
								AJoggCrouchGD,
								AJoggCrouchGU,
								AJoggNoGun,
								AJoggFast,
								AJoggFast_Light,
								AJoggStNmSl,
								AJoggStNmSl1_Light,
								AJgBgStNmSl,
								AJgBgStNmSl1_Light,
								AJgWtStNmFt,
								AJgWtStNmFt1_Light,
								AWalkStNmEd,
								AWalkStNmEd1_Light,
								AWkERStNmEd,
								AWkERStNmEd1_Light,
								AWkELStNmEd,
								AWkELStNmEd1_Light,
								AJoggStNmEd,
								AJoggStNmEd1_Light,
								AJgELStNmEd,
								AJgELStNmEd1_Light,
								AJgERStNmEd,
								AJgERStNmEd1_Light,
								AWalkStGDEd,
								AWalkStGDEd1_Light,
								AWkELStGDEd,
								AWkELStGDEd1_Light,
								AWkERStGDEd,
								AWkERStGDEd1_Light,


								AWalkStGURR,
								AWalkStGURR_Light,
								AWalkStNmRR,
								AWalkStNmRR_Light,

								ATrnWStNmRA,
								ATrnWStNmRB,
								ATrnWStNmRC,
								ATrnWStNmLA,
								ATrnWStNmLB,
								ATrnWStNmLC,
								ATrnWStNmLD,
								ATrnWStNmLD_Light,
								ATrnWStNmRD,
								ATrnWStNmRD_Light,

								ATrnWStNmRA_Light,
								ATrnWStNmRB_Light,
								ATrnWStNmRC_Light,
								ATrnWStNmLA_Light,
								ATrnWStNmLB_Light,
								ATrnWStNmLC_Light,

								ATrnWStGDLA,
								ATrnWStGDLB,
								ATrnWStGDLC,
								ATrnWStGDRA,
								ATrnWStGDRB,
								ATrnWStGDRC,
								ATrnWStGDLD,
								ATrnWStGDLD_Light,
								ATrnWStGDRD,
								ATrnWStGDRD_Light,

								ATrnWStGDLA_Light,
								ATrnWStGDLB_Light,
								ATrnWStGDLC_Light,
								ATrnWStGDRA_Light,
								ATrnWStGDRB_Light,
								ATrnWStGDRC_Light,

								ATrnOStGDLA,
								ATrnOStGDLB,
								ATrnOStGDLC,
								ATrnOStGDRA,
								ATrnOStGDRB,
								ATrnOStGDRC,
								ATrnOStGDLA_Light,
								ATrnOStGDLB_Light,
								ATrnOStGDLC_Light,
								ATrnOStGDRA_Light,
								ATrnOStGDRB_Light,
								ATrnOStGDRC_Light,

								ATrnOStNmLA,
								ATrnOStNmLB,
								ATrnOStNmLC,
								ATrnOStNmRA,
								ATrnOStNmRB,
								ATrnOStNmRC,
								ATrnOStNmLA_Light,
								ATrnOStNmLB_Light,
								ATrnOStNmLC_Light,
								ATrnOStNmRA_Light,
								ATrnOStNmRB_Light,
								ATrnOStNmRC_Light,

								AWkXLCrGDFd,
								AWkXRCrGDFd,
								AWkXLStGDFA,
								AWkXRStGDFA,
								AWkXLStGDFd,
								AWkXRStGDFd,
								AWkXLStGURR,
								AWkXRStGURR,
								AWkXLStNmRR,
								AWkXRStNmRR,

								AWalkStNmRS,
								AWalkStNmRS_Light,
								AWalkStGDFA,
								AWalkStGDFA_Light,
								AWalkStGDFB,
								AWalkStGDFB_Light,

								AWaitStressed,
								AWaitStressed_Light,

								AStopSt,
								AStopCr,
								ATurnRight,
								ATurnRightCrouch,
								ATurnRight180,
								ATurnRight180End,
								ATurnRightCr180,
								ATurnRightCr180End,
								AJumpForwardR,
								AJumpForwardL,
								AJumpStart,
								AFall,
								AFallQuiet,
								AFallFree,
								ALandHi,
								ALandLow,
								ALandQuiet,
								ALandAttack,
								APeekIn,
								APeekOut,
								APeekTran,
								APeekShoot,
								APeekThrow,
								ADamageHeadShotForward,
								ADamageHeadShotBack,
								ADamageChestForward,
								ADamageChestBack,
								ADamageChestLeft,
								ADamageChestRight,
								ADamageArmLeft,
								ADamageArmRight,
								ADamageLegLeft,
								ADamageLegRight,
								AHurtHandLeft,
								AHurtHandRight,
								AHurtFootLeft,
								AHurtFootRight,
								AHurtHead,
								ADeadHead,
								ADeadLegLeft,
								ADeadLegRight,
								ADeadArmLeft,
								ADeadArmRight,
								AStunBegin,
								AStunned,					// don't specify AStunned in subclasses - this is a looping anim for s_Stunned that can be variable
								AStunEnd,
								ACough0,
								ACough1,

								ASearchBody,
								ASprayFire,
								APlaceWallMineBegin,
								APlaceWallMine,
								APlaceWallMineEnd,
								AReload,
								AReloadCrouch,

								ADoorOpenRt,
								ADoorOpenLt,
								ADoorTryOpenRt,
								ADoorTryOpenLt,
								ADoorOpenCautiousR,
								ADoorOpenCautiousL,
								ADoorOpenSlideR,
								ADoorOpenSlideL,
								ADoorOpenSlideFastR,
								ADoorOpenSlideFastL,
								ADoorOpenPeekR,
								ADoorOpenPeekL,
								ADoorOpenKick,
								ABackWait,
								ABackPeekR,
								ABackPeekL,

								ARetinalScanBegin,
								ARetinalScan,
								ARetinalScanEnd,

								AKeyPadPress,

								ANLUpRight,
								ANLUpLeft,
								ANLOutBottomRight,
								ANLOutBottomLeft,
								ANLTopUpLeft,
								ANLTopUpRight,
								ANLInTop,
								ANLTopDownRight,
								ANLInBottom,
								ANLWaitLeft,
								ANLWaitRight,
								ANLWaitTop,
								ANLSlideDown,
								ANLSlideDownBegin,
								ANLSlideDownEnd,
								ANLTopGetOutStart,
								ANLTopGetOutEndNm,
								ANLTopGetOutEndGunOut,
								ARappelWait,
								ASplitWait,
								ASplitWaitSm,
								AGrabStart,
								AGrabWait,
								AGrabSqeeze,
								AGrabRetinalStart,
								AGrabRetinalWait,
								AGrabRetinalEnd,
								AGrabReleaseKnock,
								ARecover,
								AReviveBody,
								ACheckDeadBody,
								AThrowGrenade,
								AAlarmInteract,
								ALightSwitchInteract,
								ALookForward,
								ALookLeft,
								ALookRight,
								ALookDownwards,
								ALookUpwards,
								ALookBackwards,
								ALookStGDFa,
								AReacStGDFd,
								AReacStGDFd_Light,
								AReacStNmZZ,
								AWhatStNmNt,
								ADiveStGDBF,
								ADivePrGDEF,
								ADivePrGURo,
								ADivePrGURd,
								ADivePrGDNt,
								ADivePrGUNt,
								ADivePrGUFr,
								ADiveStGDBF_Run,

								AReloCrGUNt,
								AReloStGUNt,
								AReloCrPkNt,
								AReloStPkNt,

								AConvStNmTA,
								AConvStNmTB,

								AFlarStGDBg,
								AFlarStGDBgRelax,
								AFlarStGDSh,
								AFlareArmUp,
								AFlareThrow,

								AShotCrGuNt,
								AShotStGuNt,
								AShotCrPkLt,
								AShotCrPkRt,
								AShotStPkRt,
								AShotStPkLt,

								AWaitCrPkFd,
								AWaitStPkFd,

								APeekCrGDFd,
								APeekStGDFd,
								APeekCrTrUp,
								APeekCrBgLt,
								APeekCrEdLt,
								APeekCrTrLt,
								APeekStBgLt,
								APeekStEdLt,
								APeekStTrLt,
								APeekCrBgRt,
								APeekCrEdRt,
								APeekCrTrRt,
								APeekStBgRt,
								APeekStEdRt,
								APeekStTrRt,

								AThroCrPkLt,
								AThroCrPkRt,
								AThroStPkLt,
								AThroStPkRt,
								AThroCrGUDn,
								AThroStGUDn,

								APeekCrTrLt_Light,
								APeekCrTrRt_Light,
								APeekCrTrUp_Light,
								APeekStTrLt_Light,
								APeekStTrRt_Light,
								ABackStAlBL_Light,
								ABackStAlBR_Light,

								ABackStAlRd,
								ABackStAlNt,
								ABackStAlNL,
								ABackStAlNL_Light,
								ABackStAlBL,
								ABackStAlNR,
								ABackStAlNR_Light,
								ABackStAlBR,
								ABackStAlGl,
								ABackStAlGr,

								ASignStGUFd,
								ASignStGULt,
								ASignStGURt,
								ASignStGUXX,

								ATurnToFront,
								ATurnToFront_Light,
								ATurnToBack,
								ATurnToBack_Light,

								AReacRnWt,
								AReacSpWt,

								ADrawFlashlightRelax,
								ADrawFlashlightDown,
								ADrawFlashlightGD,
								ADrawFlashlightGDDown,

								AReactStressedBack,
								AReactStressedFront,
								AReactStressedLeft,
								AReactStressedRight,
								AReactRight,
								AReactRight_Light,
								AReactLeft,
								AReactLeft_Light,
								AReactFront,
								AReactFast,

								AReactGrenade,
								AReactExplo,
								AReactExploB,

								AInertTrans,

								AHolsterGun,
								ARadioCall,

								AWalkStNmSw,
								AWalkStGDSw,

								AFlashlightAdd_GU,
								AFlashlightAdd_Nm,
								AFlashlightAdd_Pk,
								AFlashlightAdd_GUCr,
								AFlashlightAdd_PkCr,
								AFlashlightAdd_PkCrShootL,
								AFlashlightAdd_PkCrShootR,
								AFlashlightAdd_PkStShootL,
								AFlashlightAdd_PkStShootR,

								ASignFollow,
								ASignCome,

								AElectrocution,
								AElectrocutionStand,
								AElectrocutionLaid,
								AElectrocutionSit,

								AReacStNmCU,
								AJumpStDnBg,
								AJumpStDnBgH,
								AJumpStDnNt,
								AJumpStDnEd;

var name						WeaponBone,
								TwoHandAwayBone,
								FlareBlendBone;

// for state s_Transition:

enum ETransitionNotifyType
{
	TRANN_None,
	TRANN_WeaponSelect,
	TRANN_WeaponAway,
	TRANN_ItemSelect
};

struct native STransitionInfo
{
	var name					TransitionState;				// state name to transition to
	var name					ATransition;					// transition animation name
	var	name					ATransitionTarget;				// transition animation target
	var float					TransitionTime;					// how long to transition for, if not the length of the animation
	var float					TransitionTween;				// tween time during non-root motion transition
	var bool					bRootMotionTransition;			// does transition anim use root motion?
	var bool					bTransitionWithRotation;		// should we allowing turning when PlayWaitingBlend is called during s_Tran?
	var bool					bBackwards;						// play animation backwards
	var ETransitionNotifyType	NotifyType;						// if transition handles a Notify, specify type here.
};

var Array<STransitionInfo> TransitionQueue;		// series of transitions to be played in First In First Out order by UpdateAnimationSet


//
// Light calculation sampling on pawn
//
struct native SampleBrightness4Bones
{
	var name BoneName;
	var float Brightness;
};

var notextexport Array<SampleBrightness4Bones>	PawnSampleBrightness;
var	notextexport Color								RelevantAmbientColor;
var notextexport Array<Actor>						RelevantLights;


// PILL STUFF
struct native stPillInfo
{
	var() int		DmgMod;
	var() name		Bone;
};

const P_None		= 0;
const P_Head		= 1;
const P_LBody		= 2;
const P_LUpperArm	= 3;
const P_LForeArm	= 4;
const P_LHand		= 5;
const P_LThigh		= 6;
const P_LCalf		= 7;
const P_LFoot		= 8;
const P_RBody		= 9;
const P_RUpperArm	= 10;
const P_RForeArm	= 11;
const P_RHand		= 12;
const P_RThigh		= 13;
const P_RCalf		= 14;
const P_RFoot		= 15;
const P_LChest		= 16;
const P_RChest		= 17;
const P_MaxPills	= 18;

var	  int		InitialHealth;
var()(Damage) editconst stPillInfo PillLookupTable[P_MaxPills];

//
// Goodies
//
var float	IdleTime;	// As soon as a Pawn begin waiting, set this time
var Emitter	BreathEmitter;		// When in cold zone, this get sets
var float	RollSpeed;

// LIPSYNC
var INT     m_hLipSynchData;

//
// AmbientPain, Fire and burn (TO REDO)
//
const MAXEFFECTSONCHARACTER = 5;
const FIREDAMAGEPEREFFECT	= 4;

enum eBodySfx
{
	EBSFX_None,
	EBSFX_FireLeft,
	EBSFX_FireRight,
	EBSFX_FireOther,
};

struct native stBodySfx
{
	var Emitter		BodyEmitter;
	var eBodySfx	BodySfx;
};

var stBodySfx	BodyEffects[MAXEFFECTSONCHARACTER];
var float		EffectTimer;

var float	AmbientDamagePerSeconds;
var float	AmbientDamageFromFire;
var float	ResidualAmbientDamage;

//
// Foot print
//
var int		rightFootDirtyness;
var int		leftFootDirtyness;
var int		currentDirtynessFactor;

function AssignAnimStPack(SAnimPack inPack)
{
	ARelax = inPack.m_Relax;
	AWalk = inPack.m_Walk;
	AWait = inPack.m_Wait;
	AJogg = inPack.m_Jog;
}

function AssignAnimCrPack(SAnimPack inPack)
{
	ARelaxCrouch = inPack.m_Relax;
	AWalkCrouch = inPack.m_Walk;
	AWaitCrouch = inPack.m_Wait;
	AJoggCrouch = inPack.m_Jog;
}

event bool IsTransitionQueueEmpty()
{
	if (TransitionQueue.Length == 0)
		return true;

	return false;
}

event bool CanSplash()
{
	if (Controller != None)
		return Controller.CanSplash();
	else
		return true;
}

function EWeapon GetWeaponForFireEffect()
{
	local EWeapon l_weapon;
	local Actor l_retrieve;
	l_weapon = None;
	//will make the gun flash like firing a bullet and spawn the according sound
	log("NotifyWeaponFireEffect " $ Self $ " curweapon= " $ CurrentWeapon $ " muzzle= " $ CurrentWeapon.MuzzleFlash $ " Handitem= " $ HandItem);
	if (CurrentWeapon != None)
	{
		l_weapon = CurrentWeapon;
	}
	else
	{
		//try with hand item if any
		if (HandItem != None)
		{
			if (HandItem.IsA('EWeapon'))
			{
				l_weapon = EWeapon(HandItem);
			}
		}
		else //any weapon attached to onehand item
		{
			l_retrieve = GetAttachedItems('OneHandWeaponBone'); //
			if (l_retrieve != None)
			{
				log("NotifyWeaponFireEffect " $ Self $ " OneHandWeaponBone= " $ l_retrieve $ " isaweapon= " $ l_retrieve.IsA('EWeapon'));
				if (l_retrieve.IsA('EWeapon'))
				{
					l_weapon = EWeapon(l_retrieve);
				}
			}
			else //really out of luck, check dummyattach
			{
				l_retrieve = GetDummyAttachedItems(0); //
				if (l_retrieve != None)
				{
					log("NotifyWeaponFireEffectDummy " $ Self $ " OneHandWeaponBone= " $ l_retrieve $ " isaweapon= " $ l_retrieve.IsA('EWeapon'));
					if (l_retrieve.IsA('EWeapon'))
					{
						l_weapon = EWeapon(l_retrieve);
					}
				}
			}
		}
	}
	return l_weapon;
}

function NotifyPutWeaponAway()
{
	AttachWeaponToHand(true);
	//Resetting this variable should eventually be made in AttachWeaponToHand.
	HandItem = None;

	if (!bHasHolster)
		CurrentWeapon.bHidden = true;
}

function NotifyDrawWeapon()
{
	AttachWeaponToHand(false);
}

function NotifyWeaponFireEffect()
{
	//used by shetland animation...a very big Hack to make firearms make a sound and a flash
	local EWeapon l_weapon;
	l_weapon = GetWeaponForFireEffect();

	if (l_weapon != None)
	{
		if (l_weapon.MuzzleFlash != None)
		{
			l_weapon.MuzzleFlash.bStasis = false;
			l_weapon.MuzzleFlash.Flash(0.05);
			PlaySound(l_weapon.FireSingleShotSound, SLOT_SFXNoOcc);
		}
	}
}


//Should not be used, now handled with the l_weapon.MuzzleFlash.bStasis = false; in NotifyWeaponFireEffect()
function NotifyWeaponFireEffectStop()
{
	//used by shetland animation...a very big Hack to make firearms make a sound and a flash
	local EWeapon l_weapon;
	l_weapon = GetWeaponForFireEffect();

	if (l_weapon != None)
	{
		if (l_weapon.MuzzleFlash != None)
		{
			l_weapon.MuzzleFlash.Timer();	//stop the flash
		}
	}
}

event vector GetSplashPos()
{
	if (Controller != None)
		return Controller.GetSplashPos();
	else
		return Location;
}

event UpdatePeekingAnimationSet(int bIsRight, bool bCrouch, bool bBTW)
{
}

event bool CheckForSettingOffFeetIK()
{
	local bool l_ret;
	l_ret = ((GetStateName() == 's_Inert') ||
				(GetStateName() == 's_Unconscious') ||
				(GetStateName() == 's_Dying') ||
				(GetStateName() == 's_Electrocuted') ||
				(GetStateName() == 's_Grabbed'));
	if (l_ret == false)
		l_ret = IsDisableFeetIKFlag();
	return l_ret;
}
// NATIVE FUNCTIONS

native(1375) final function ResetRootBone();
native(1376) final function HavokReturnSkeletalActorToAnimationSystem(vector reviverPos, optional bool bUseGoalAnim);
native(1377) final function GetPelvinSpineOrigin(out vector pelvis, out vector spine);
native(1196) final function ChooseDeath(int PillTag, vector momentum, EDamageType DamageType);
native(1503) final function bool ReachedDestination(vector Direction, Actor GoalActor);
native(1537) final function ExitRootMotion(name TargetAnim);

native(1083) final function AddExtraLinkTest();

native(1531) final function PlayAnimOnly(name Sequence, optional float Rate, optional float TweenTime, optional bool bBackward, optional bool bContinueAtFrame, optional bool bNoResetAction, optional bool bNoFade);
native(1533) final function LoopAnimOnly(name Sequence, optional float Rate, optional float TweenTime, optional bool bBackward, optional bool bContinueAtFrame, optional bool bSkipTweenTarget);
native(1538) final function BlendAnimOverCurrent(name Sequence, optional float BlendStrength, optional name BoneName, optional float Rate, optional float TweenTime, optional int Channel, optional bool bBackward, optional float BlendTime, optional bool in_loop, optional float in_pauseatframe);
native(1542) final function PlayBlend(SAnimBlend anims, Rotator lookDir, vector moveDir, float minForwardRatio, float tweenTime, optional bool noloop);
native(1543) final function PlayMove(SAnimBlend anims, Rotator lookDir, vector moveDir, float tweenTime, optional bool FBNeg, optional bool LRNeg, optional bool FFNeg);
native(1544) final function PlayWait(float turnSpeed, optional float waitTween, optional bool in_snapanims);
native(1547) final function SetFacial(optional name FacialName);
native(1548) final function bool IsAnimPastFrame(INT in_channel, FLOAT in_frame);
native(1549) final function bool IsAnimTweening(INT in_channel);
native(2301) final function CopyAnimation(INT FromChannel, INT ToChannel);
native(1005) final function FromHavokToAnim(vector reviverPos);
native(1687) final function int GetNumDummyAttachs(name inAnimName);

native(1545) final function bool PlayLanding();

native(1546) final function bool IsPawnTalking();
native(1552) final function NavigationPoint GetAnchorForLocation(Vector oLocation);
native(1553) final function NavigationPoint GetAnchor();
native(1554) final function int ArePointsConnected(NavigationPoint Start, NavigationPoint End);

// aiming and stuff
native(1106) final function LookAt(eLookAtType type, vector viewDir, vector originalDir, float minHoriAngle, float maxHoriAngle, float minVertAngle, float maxVertAngle);
native(1108) final function AimAt(eAimAtType type, vector viewDir, vector originalDir, float minHoriAngle, float maxHoriAngle, float minVertAngle, float maxVertAngle);

native(1113) final function Recoil(vector aimDir, float RecoilStrength, float RecoilAngle, float alpha, float FadeIn, float FadeOut);

native(1126) final function RollPawn(int targetRoll);

// LIPSYNC
native(1167) final function StartLipSynch(Sound _hSound);

native(1143) final function EyeBlink();
native(1420) final function SetTweenTarget(int Channel, float TweenTarget);

native(1145) final function CreateHavokShape();
native(1192) final function DestroyHavokShape();

native(3053) final function float GetMoveSpeed(MoveFlags MoveFlag);
native(3052) final function bool RotateTowardsRotator(rotator Target, optional int TurnSpeed, optional float Damping);
native(1194) final function vector GetRotationVector();
native(1699) final function SetRunningState();
native(1700) final function GetBlendParams(int Channel, out float OutBlendAlpha, out float OutBlendTarget, out float OutBlendInTime);
native(1701) final function ResetToIdlePose(optional float in_framepct, optional float in_tween, optional bool in_snapExtraChannel);
native(1702) final function ForceRelax(float inalpha, float intime);
native(1703) final function ResetRelax(optional float in_time);
native(1704) final function BreathReset();
native(1006) final function ApplyHavokImpulse(int havokIndex, vector Impulse);
native(1323) final function ApplyHavokSpasm(float strength);
native(1007) final function ManageEffect(vector dir, EDamageType type);
native(1008) final function AttenuateEffect(float attChances, optional int nbSfxToAttenuate);
native(1009) final function bool IsBodyEffected();
native(1010) final function ToggleLight(bool bOn);
native(1011) final function ShowFlashlight(bool bOn);
native(1655) final function DropDummyAttachItems();
native(1656) final function DropItem(EGameplayObject item);
native(1659) final function DropAttachedItems(optional bool bDropAll);
native(1660) final function FadeAll(float in_alpha, float in_time);
native(2515) final function bool IsFading();
native(2516) final function SetNumFeetIKFloorNormal(int in_num);
native(2517) final function TagAnim(name inTagName, rotator in_rotateto, vector in_posto, float in_time, float in_alpha, bool in_reset);
native(2518) final function ClearTagAnim(name inTagName);
native(2519) final function bool IsDisableFeetIKFlag();
native(2521) final function SpawnSplash(bool leftfoot, optional BYTE type);
native(2523) final function actor GetAttachedItems(name BoneOrTagName);
native(2524) final function actor GetDummyAttachedItems(int Channel, optional int DummyIndex);
native(2526) final function StartMouthMotion(Sound in_sound);
native(2527) final function StopMouthMotion();
// OVERRIDEN FUNCTIONALITY
// Pawn functions we don't want to use - override here...
// Will probably want to remove from base Pawn class entirely in the future ..
event SetDammageAnims(optional bool bShortAnim);

event SpecialTick(float DeltaTime)
{
	local int DamageThisTick;
	local float CumulativeDamage;
	local EDamageType Type;
	local Pawn	Instigator;

	// If Npc is dead .. reduce HeatIntensity
	if (Health <= 0)
	{
		// Reduce body heat to 0
		if (HeatIntensity > 0)
			HeatIntensity -= deltaTime / 45.f/*seconds*/;
		else
			HeatIntensity = 0.f;
	}

	CumulativeDamage = AmbientDamagePerSeconds + AmbientDamageFromFire;
	if (AmbientDamageFromFire > 0)
	{
		Type = DM_Fire;
		Instigator = self;
	}
	else
		Type = DM_Ambient;

	// If no more ambient pain, reset and return
	if (CumulativeDamage == 0)
	{
		ResidualAmbientDamage = 0;
		return;
	}

	ResidualAmbientDamage += CumulativeDamage * DeltaTime;
	DamageThisTick = ResidualAmbientDamage;

	//Log(self $ " SpecialTick ambientDam[" $ AmbientDamagePerSeconds $ "] AmbientFire[" $ AmbientDamageFromFire $ "] ResidualAmbientDamage[" $ ResidualAmbientDamage $ "] DamageThisTick[" $ DamageThisTick $ "]");

	if (DamageThisTick > 0)
	{
		bAmbientDamage = true;
		ResidualAmbientDamage -= DamageThisTick;
		TakeDamage(DamageThisTick, Instigator, Vect(0, 0, 0), Vect(0, 0, 0), Vect(0, 0, 0), Type);
		bAmbientDamage = false;
	}
}

event AddAmbientDamage(optional int Ambient, optional int Fire)
{
	AmbientDamagePerSeconds = Max(0, AmbientDamagePerSeconds + Ambient);
	AmbientDamageFromFire = Max(0, AmbientDamageFromFire + Fire);
}

event EndCrouch(float HeightAdjust)
{
	Super.EndCrouch(HeightAdjust);

	PlaySound(Sound'SCX_FisherFoleyFinal.Play_Fol_CaryStAlBg0_Rev', SLOT_SFX);

	// Reset timer
	IdleTime = 0;

	if (Controller != None && Controller.bIsPlayer)
		EPlayerController(Controller).NotifyEndCrouch();
}

event StartCrouch(float HeightAdjust)
{
	Super.StartCrouch(HeightAdjust);

	PlaySound(Sound'SCX_FisherFoleyFinal.Play_Fol_CaryStAlBg0', SLOT_SFX);

	// Reset timer
	IdleTime = 0;

	if (Controller != None && Controller.bIsPlayer)
		EPlayerController(Controller).NotifyStartCrouch();
}

singular event BaseChange()
{
	local EPawn npc;
	npc = EPawn(Base);

	if (npc == None)
		return;

	if (!npc.bIsPlayerPawn)
	{
		npc.TakeDamage(npc.Health / 2, self, npc.Location, vect(0, 0, 1), vect(0, 0, -1), DM_Knock, P_Head);
		SetPhysics(PHYS_Falling);
	}
	else
	{
		// New Base is Sam
		if (npc.Controller.GetStateName() == 's_NarrowLadder' ||
			npc.Controller.GetStateName() == 's_NarrowLadderSlideDown')
		{
			// Make Sam fall from ladder
			npc.m_topHanging = false;
			npc.m_topClimbing = false;
			EPlayerController(npc.Controller).DuckRelease();
			SetBase(None);
		}
		if (npc.Controller.GetStateName() != 's_Grab' &&
			npc.Controller.GetStateName() != 's_GrabTargeting' &&
			npc.Controller.GetStateName() != 's_Carry')
		{
			// Fall tru Sam
			SetPhysics(PHYS_Falling);
			Move(vect(0, 0, -5));
		}

	}
}


function AnimEnd(int Channel)
{
	if (Base != None && Base.Base != None && Base.Base.DrawType == DT_Mesh)
		Base.Base.UnTrigger(Base, self);
}

function plog(coerce string S)
{
	log(Name $ " - " $ Controller.Name $ " -- STATE:  " $ GetStateName() $ " -- " $ S, , LAICONTROLLER);
}

function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
{
	Super.Trigger(Other, EventInstigator, EventID);
}

//---------------------------------------[Frederic Blais - 10 Apr 2001]-----
//
// Description
//		Initialization (pre-controller possession)
//
//------------------------------------------------------------------------
function PreBeginPlay()
{
	ResetZones();

	// manually create inventory and owner
	FullInventory = new(Level) class'EInventory';
	FullInventory.Owner = self;

	Super.PreBeginPlay();

	BMaxBreath = 600.0 + ((FRand() * 100.0) - 50.0);	//from 550 to 650
}

function PostBeginPlay()
{
	local int i;

	Emotions = new class'EEmotion';
	Emotions.ECharacter = self;
	Emotions.Init();

	StandHeight = CollisionHeight;
	StandRadius = CollisionRadius;

	// set up anims
	InitAnims();

	BaseMoveFlags = MOVE_StandWalk;

	// Set Initial Health
	InitialHealth = Health;

	SwitchAnims();
	m_currentHand = CHNONE;

	BreathReset();
	BInspire = true;
	BDelta = 0.0f;
	BScared = 0.0f;

	if (bDynamicAvoidance)
		Level.NavObstacles[Level.NavObstacles.Length] = self;
	SetPhysics(BasicPhysics);

	m_pDummy = spawn(Class'EDummyActor', self);

	Super.PostBeginPlay();
}

event   TagFL()
{
//	Log("TAGFL");
}

event   TagFLR()
{
//	Log("TAGFLR");
}

event   TagFR()
{
//	Log("TAGFR");
}

event int GetWeaponHandedNess()
{
	return WeaponHandedness; //use for hand IK
}
//------------------------------------------------------------------------
// Description
//		Show actor stealth and lighting info
//------------------------------------------------------------------------
function show_lighting_debug_info(canvas Canvas)
{
	local int i, offset_x, offset_y, inc_y;

	offset_x = 20;
	offset_y = 20;
	inc_y = 10;

	Canvas.Font = Canvas.ETextFont;
	Canvas.SetPos(offset_x, offset_y);
	Canvas.DrawText("Actor Visibility : " $ VisibilityTableLookup(LuminosityFactor), false);
	offset_y = offset_y + inc_y;

	Canvas.SetPos(offset_x, offset_y);
	Canvas.DrawText("Base Luminosity : " $ LuminosityFactor, false);
	offset_y = offset_y + inc_y;

	Canvas.SetPos(offset_x, offset_y);
	Canvas.DrawText("number of light : " $ RelevantLights.Length, false);
	offset_y = offset_y + inc_y;

	Canvas.SetPos(offset_x, offset_y);
	Canvas.DrawText("ambient light Color: R=" $ RelevantAmbientColor.R $ " G=" $ RelevantAmbientColor.G $ " B=" $ RelevantAmbientColor.B $ " A=" $ RelevantAmbientColor.A, false);
	offset_y = offset_y + inc_y;

	for (i = 0; i < RelevantLights.Length; i++)
	{
		Canvas.SetPos(offset_x, offset_y);
		Canvas.DrawText("light name : " $ RelevantLights[i].Name, false);
		offset_y = offset_y + inc_y;
	}
}


//---------------------------------------[Frederic Blais - 22 Oct 2001]-----
//
// Description
//		Return a wait cycle depending on the current MoveFlags.
//		Should be redefined in subclasses.
//
//------------------------------------------------------------------------

event GetRandomWaitAnim(out name ReturnName)
{
	ReturnName = AWait;
}

event SetVolumeZone(bool bEntering, EVolume Volume)
{
	// Entering volume
	if (bEntering)
	{
		/*
		// Cold
		if (Volume.bColdZone && Health > 0)
		{
			if (BreathEmitter == None)
			{
				BreathEmitter = spawn(class'ESmokeBreath', self);
				AttachToBone(BreathEmitter, 'tagMouth', -1, 0);
			}

			BreathEmitter.AutoDestroy						= false;
			BreathEmitter.Emitters[0].ParticlesPerSecond	= BreathEmitter.Emitters[0].default.ParticlesPerSecond;
			BreathEmitter.Emitters[0].RespawnDeadParticles	= true;
		}

		// Water
		if (Volume.bLiquid)
		{
			// If liquid zone .. kill fire emitter
			AttenuateEffect(1);

			// When entering ocean
			if (Volume.bDyingZone)
			{
				StopAllVoicesActor(true);
				Spawn(class'EWaterSplash', self, , Location + CollisionHeight * Vect(0, 0, 1));
			}

			if (IsPlaying(Sound'FisherVoice.Play_SamFallDeath'))
				StopSound(Sound'FisherVoice.Play_SamFallDeath');
		}*/
	}
	// Exiting volumeh
	else
	{
		// Cold
		if (Volume.bColdZone && BreathEmitter != None)
		{
			BreathEmitter.Kill();

			// this emitter will destroy itself over time
			BreathEmitter = None;
		}
	}
}

function SpawnDust(name Bone)
{
	//spawn(class'ELedgeDust', self, , GetBoneCoords(Bone).Origin + (Vect(4, 0, 4) >> Rotation));
}

//---------------------------------------[Frederic Blais - 25 Apr 2001]-----
//
// Description
//		Called by Notifications in animations.
//
//------------------------------------------------------------------------

function Touch(Actor Other)
{
	local EVolumeTrigger volumeTrigger;
	local EVolume volume;
	local EPawn Touched;

	Super.Touch(Other);

	// While EVolumeTrigger is not a volume
	volume			= EVolume(Other);
	volumeTrigger	= EVolumeTrigger(Other);
	Touched         = ePawn(Other);

	if (volumeTrigger != None && volumeTrigger.iDirtynessFactor != 0)
	{
		currentDirtynessFactor = volumeTrigger.iDirtynessFactor;
	}
	else if (volume != None && volume.iDirtynessFactor != 0)
	{
		currentDirtynessFactor = volume.iDirtynessFactor;
	}

	if (Touched != None)
	{
		if (Touched.IsBodyEffected()  && bIsPlayerPawn)
		{
			AddAmbientDamage(, FIREDAMAGEPEREFFECT);
		}
	}
}

function UnTouch(Actor Other)
{
	local EVolumeTrigger volumeTrigger;
	local EVolume volume;
	local EPawn Touched;

	Super.Touch(Other);

	// While EVolumeTrigger is not a volume
	volume			= EVolume(Other);
	volumeTrigger	= EVolumeTrigger(Other);
	Touched         = ePawn(Other);

	if ((volumeTrigger != None && volumeTrigger.iDirtynessFactor != 0) ||
	   (volume != None && volume.iDirtynessFactor != 0))
	{
		currentDirtynessFactor = 0;
	}

	if (Touched != None)
	{
		if (Touched.IsBodyEffected())
		{
			AddAmbientDamage(, -FIREDAMAGEPEREFFECT);
		}
	}
}

function ProcessFootPrint(bool rightFoot, out int footDirtyness, coords footCoord)
{
//	local int			pill;
	local Rotator		footStepRotator;
	local vector		HitLocation, HitNormal;
	local Material		HitMaterial;
	local Primitive		HitPrimitive;
	local Actor			hitActor;

	local int			slice;
	local int			i;
	local EchelonLevelInfo eLevel;

	eLevel = EchelonLevelInfo(Level);

	footStepRotator = OrthoRotation(footCoord.XAxis, footCoord.YAxis, footCoord.ZAxis);

	if (currentDirtynessFactor != 0)
	{
		footDirtyness = currentDirtynessFactor;
	}

	//hitActor=TraceBone(pill,
	//				   HitLocation,
	//				   HitNormal,
	//				   footCoord.Origin + vect(0, 0, -100),
	//			       footCoord.Origin,
	//				   HitMaterial,
	//				   false);
	//use a cached ray if available to save on ray collision through universe
	if (rightFoot)
		hitActor = CastFeetRay(HitLocation, HitNormal, footCoord.Origin, HitMaterial, HitPrimitive, RAYSID_RIGHTFEET);
	else
		hitActor = CastFeetRay(HitLocation, HitNormal, footCoord.Origin, HitMaterial, HitPrimitive, RAYSID_LEFTFEET);

	while (Modifier(HitMaterial) != none)
	{
		HitMaterial = Modifier(HitMaterial).Material;
	}

	if (hitActor != none && HitMaterial != none && (HitMaterial.bLeaveFootStep == true || footDirtyness != 0) && Level.pProjTexture != none)
	{
		if (hitActor.bBSPGeometry || (hitActor.DrawType == DT_StaticMesh && !hitActor.bIsGamePlayObject))
		{
			footStepRotator.Pitch = -16384;
			footStepRotator.Roll = 0;

			for (i = 0; i < eLevel.FootStepSurfaceToSubTexLink.Length; i++)
			{
				if (hitMaterial.SurfaceType == eLevel.FootStepSurfaceToSubTexLink[i].surfType)
				{
					break;
				}
			}

			if (i != eLevel.FootStepSurfaceToSubTexLink.Length)
			{
				if (!rightFoot)
					eLevel.AddImpact(HitLocation + Vect(0.0f, 0.0f, 1.0f), footStepRotator, footStepRotator, true, true, i);
				else
					eLevel.AddImpact(HitLocation + Vect(0.0f, 0.0f, 1.0f), footStepRotator, footStepRotator, true, false, i);
			}
		}
	}

	if (footDirtyness != 0)
		footDirtyness--;
}

function SpawnHugeSplashUnderLeftFeet()
{
	//will spawn a splash under left feet (costly cpu function, use wisely!)
	//	log("SpawnSplashUnderLeftFeet");
	local bool l_cur;

	l_cur = CurrentFoot;
	CurrentFoot = false;
	SpawnSplash(true, 2);
	CurrentFoot = l_cur;
}

function SpawnHugeSplashUnderRightFeet()
{
	//will spawn a splash under left feet (costly cpu function, use wisely!)
	//	log("SpawnSplashUnderLeftFeet");
	local bool l_cur;

	l_cur = CurrentFoot;
	CurrentFoot = true;
	SpawnSplash(false, 2);
	CurrentFoot = l_cur;
}

function SpawnSplashUnderLeftFeet()
{
	//will spawn a splash under left feet (costly cpu function, use wisely!)
	//	log("SpawnSplashUnderLeftFeet");
	local bool l_cur;

	l_cur = CurrentFoot;
	CurrentFoot = false;
	SpawnSplash(true);
	CurrentFoot = l_cur;
}

function SpawnSplashUnderRightFeet()
{
	//will spawn a splash under right feet (costly cpu function, use wisely!)
//	log("SpawnSplashUnderRightFeet");
	local bool l_cur;

	l_cur = CurrentFoot;
	CurrentFoot = true;
	SpawnSplash(false);
	CurrentFoot = l_cur;
}

function PlayRightFootStepBwd()
{
	if (bStrafeBack == true)
	{
		ProcessRightFootStep();
	}
}

function PlayRightFootStep()
{
	if (bStrafeBack == false)
	{
		ProcessRightFootStep();
	}
}

function PlayLeftFootStepBwd()
{
	if (bStrafeBack == true)
	{
		ProcessLeftFootStep();
	}
}

function PlayLeftFootStep()
{
	if (bStrafeBack == false)
	{
		ProcessLeftFootStep();
	}
}

function ProcessRightFootStep()
{
	//use PlayRightFootStepBwd or PlayRightFootStep in notify.
	local EPlayerController Epc;
	local vector l_velo;
	Epc = EPlayerController(Controller);

	SetRunningState();
	CurrentFoot = true;

	l_velo = Velocity;
	l_velo.Z = 0;
	if (VSize(l_velo) > 200.0f)
		SpawnSplash(false, 0);
	else
		SpawnSplash(false, 1);

	PlaySound(Sounds_Move, SLOT_SFX);


	if (Epc != None) //only for Sam
	{
		GenerateAINoise(Sounds_Move, LastAction, LastMaterial);
	}

	ProcessFootPrint(true, rightFootDirtyness, GetBoneCoords(ToeRightBoneName));
}

function ProcessLeftFootStep()
{
	local EPlayerController Epc;
	local vector l_velo;
	Epc = EPlayerController(Controller);

	SetRunningState();
	CurrentFoot = false;

	l_velo = Velocity;
	l_velo.Z = 0;
	if (VSize(l_velo) > 200.0f)
		SpawnSplash(true, 0);
	else
		SpawnSplash(true, 1);

	PlaySound(Sounds_Move, SLOT_SFX);

	if (Epc != None) //only for Sam
	{
		GenerateAINoise(Sounds_Move, LastAction, LastMaterial);
	}

	ProcessFootPrint(false, leftFootDirtyness, GetBoneCoords(ToeLeftBoneName));
}

function PlaySoundWithMouthNoise(sound inSound, ESoundSlot Slot)
{
	PlaySound(inSound, Slot);
	StartMouthMotion(inSound);
}

function PlayQuietRightFootStep()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);

	SetRunningState();
	CurrentFoot = true;

	SpawnSplash(false, 1);

	PlaySound(Sounds_Move, SLOT_SFX);

	ProcessFootPrint(true, rightFootDirtyness, GetBoneCoords(ToeRightBoneName));
}

function PlayQuietLeftFootStep()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);

	SetRunningState();
	CurrentFoot = false;

	SpawnSplash(true, 1);

	PlaySound(Sounds_Move, SLOT_SFX);

	ProcessFootPrint(false, leftFootDirtyness, GetBoneCoords(ToeLeftBoneName));
}

function PlayRightHand()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);
	CurrentFoot = true;

	PlaySound(Sound'FisherFoley.Play_Switch_FisherLedgeHand', SLOT_SFX, 0.0f, FADE_LINEAR);

	SpawnDust('B R hand');
}

function PlayLeftHand()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);
	CurrentFoot = false;

	PlaySound(Sound'FisherFoley.Play_Switch_FisherLedgeHand', SLOT_SFX, 0.0f, FADE_LINEAR);

	SpawnDust('B L Hand');
}

function PlayQuietLand()
{
	PlaySound(Sound'SCX_Special.Play_Sam_LandQuiet', SLOT_SFX);
	GenerateAINoise(Sound'SCX_Special.Play_Sam_LandQuiet', SA_QuietLand, LastMaterial);
}

function PlayLandHard()
{
	PlaySound(Sound'SCX_Special.Play_Sam_Land', SLOT_SFX);
	GenerateAINoise(Sound'SCX_Special.Play_Sam_Land', SA_LandHard, LastMaterial);
}

function PlayJump()
{
	PlaySound(Sound'SCX_Special.Play_Sam_Jump', SLOT_SFX);
	GenerateAINoise(Sound'SCX_Special.Play_Sam_Jump', SA_Jump, LastMaterial);
}

function PlayRunJump()
{
	PlaySound(Sound'SCX_Special.Play_Sam_RunJump', SLOT_SFX);
	GenerateAINoise(Sound'SCX_Special.Play_Sam_RunJump', SA_JumpRun, LastMaterial);
}

function PlayBodyFall()
{
	PlaySound(Sound'SCX_Special.Play_Sam_BodyFall', SLOT_SFX);
	GenerateAINoise(Sound'SCX_Special.Play_Sam_BodyFall', SA_BodyFall, LastMaterial);
}

function PlayFenceFoot()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);

	PlaySound(Sound'FisherFoley.Play_Random_FisherClimbFenceFo', SLOT_SFX);
}

function PlayFenceHand()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);

	PlaySound(Sound'FisherFoley.Play_Random_FisherClimbFenceHa', SLOT_SFX);
}

function PlayVerticalPipeFoot()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);

	PlaySound(Sound'FisherFoley.Play_Switch_FisherClimbTubeFo', SLOT_SFX);
}

function PlayVerticalPipeHand()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);

	PlaySound(Sound'FisherFoley.Play_Random_FisherClimbTubeVHa', SLOT_SFX);
}

function PlayHorizontalPipeHand()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);

	PlaySound(Sound'FisherFoley.Play_Random_FisherClimbTubeHHa', SLOT_SFX);
}

function PlayFenceVibration()
{
	local EPlayerController Epc;
	Epc = EPlayerController(Controller);

	PlaySound(Sound'FisherFoley.Play_Random_FisherFenceVib', SLOT_SFX, 0.0, FADE_LINEAR, 30.0f, false);
	MakeNoise(GetSoundRad(30.0f), AI_HEAR_QUIET_FOOTSTEP, Location, self);
}

function PlayGearRun()
{
	if (SoundWalkingRatio > 0.65f)
		PlaySound(Sound'SCX_FisherFoleyFinal.Play_random_Fol_JoggStNmFd0', SLOT_SFX);
}

function PlayGearCarry()
{
	if (SoundWalkingRatio <= 0.65f)
		PlaySound(Sound'SCX_FisherFoleyFinal.Play_random_Fol_CaryStAlFd0', SLOT_SFX);
}

function PlayGearRoll()
{
	if (EPlayerController(Controller).CurrentVolume != None && EPlayerController(Controller).CurrentVolume.bLiquid == true)
	{
		PlaySound(Sound'FisherFoley.Play_FisherRollWater', SLOT_SFX, 0.0f, FADE_LINEAR, 30.0f, false);
		MakeNoise(GetSoundRad(30.0f), AI_HEAR_QUIET_FOOTSTEP, Location, self);
	}
	else
	{
		PlaySound(Sound'FisherFoley.Play_FisherRollGear', SLOT_SFX, 0.0f, FADE_LINEAR, 10.0f, false);
		MakeNoise(GetSoundRad(10.0f), AI_HEAR_QUIET_FOOTSTEP, Location, self);
	}
}

function PlayPivot()
{
	PlaySound(Sound'SCX_Special.Play_Sam_Pivot', SLOT_SFX);
}

function PlayAttackMove()
{
	PlaySound(Sounds_AttackMove, SLOT_Barks);
}

function PlayAttackGetDown()
{
	PlaySound(Sounds_AttackGetDown, SLOT_Barks);
}

function PlayAttackStop()
{
	PlaySound(Sounds_AttackStop, SLOT_Barks);
}

function PlayKnifeCut()
{
	if (ESBSlashInteraction(Controller.Interaction) != None)
	{
		if (ESBSlashInteraction(Controller.Interaction).ToBeSlashed != None)
		{
			if (ESBSlashInteraction(Controller.Interaction).ToBeSlashed.SB_Type == SB_Tent)
				PlaySound(Sound'SCX_FisherFoleyFinal.Play_Fol_cut_Tent', SLOT_SFX);
			else if (ESBSlashInteraction(Controller.Interaction).ToBeSlashed.SB_Type == SB_Plastic)
				PlaySound(Sound'SCX_FisherFoleyFinal.Play_Fol_cut_Plastic', SLOT_SFX);
		}
	}
}

function PlayNPCMop_1()
{
	PlaySound(Sound'SCX_NpcFoley.Play_random_Fol_NPCMop_1', SLOT_SFX);
}

function PlayNPCMop_2()
{
	PlaySound(Sound'SCX_NpcFoley.Play_random_Fol_NPCMop_2', SLOT_SFX);
}

function PlayCoinConH()
{
	PlaySound(Sound'SCX_NpcFoley.Play_random_Fol_CoinConH', SLOT_SFX);
}

function PlaySaberWoosh()
{
	PlaySound(Sound'SCX_NpcFoley.Play_Fol_SaberWoosh', SLOT_SFX);
}

function PlayMorgenDeath()
{
	PlaySound(Sound'SCX_NpcFoley.Play_Fol_MorgenDeath', SLOT_SFX);
}

function PlayNPCZippo()
{
	PlaySound(Sound'SCX_NpcFoley.Play_Fol_NPCZippo', SLOT_SFX);
}

function PlayCandleLight()
{
	PlaySound(Sound'SCX_NpcFoley.Play_Fol_CandleLight', SLOT_SFX);
}

function PlayTVHit()
{
	PlaySound(Sound'SCX_NpcFoley.Play_Fol_TVHit', SLOT_SFX);
}

function Play_COOP_FO_RaplNmWlkRt()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_RaplNmWlkRt', SLOT_SFX);
}

function Stop_COOP_FO_RaplNmWlkRt()
{
	PlaySound(Sound'Coop_FoleyMoves.Stop_COOP_FO_RaplNmWlkRt', SLOT_SFX);
}

function Play_COOP_FO_RaplNmWlkLt()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_RaplNmWlkLt', SLOT_SFX);
}

function Stop_COOP_FO_RaplNmWlkLt()
{
	PlaySound(Sound'Coop_FoleyMoves.Stop_COOP_FO_RaplNmWlkLt', SLOT_SFX);
}

function Play_COOP_FO_HckUp()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_HckUp', SLOT_SFX);
}

function Play_COOP_FO_HckRopeLp()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_HckRopeLp', SLOT_SFX);
}

function Stop_COOP_FO_HckRopeLp()
{
	PlaySound(Sound'Coop_FoleyMoves.Stop_COOP_FO_HckRopeLp', SLOT_SFX);
}

function Play_COOP_FO_HckPc()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_HckPc', SLOT_SFX);
}

function Stop_COOP_FO_HckPc()
{
	PlaySound(Sound'Coop_FoleyMoves.Stop_COOP_FO_HckPc', SLOT_SFX);
}

function Play_COOP_FO_HckMidUp()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_HckMidUp', SLOT_SFX);
}

function Play_COOP_FO_HckMidDown()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_HckMidDown', SLOT_SFX);
}

function Play_COOP_FO_HckMidUp_Reverse()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_HckMidDown', SLOT_SFX);
}

function PlayKnockOut()
{
	if (bIsPlayerPawn)
	{
		if (Controller != None)
			Controller.RumbleShake(1.0, 0.5, -1.0);

		if (EPlayerController(Controller).m_AttackTarget.bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Kno_Out', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Kno_Out', SLOT_Barks);
	}
	else
	{
		if (bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Kno_Out', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Kno_Out', SLOT_Barks);
	}
}

function PlayKnifeHit()
{

	if (bIsPlayerPawn)
	{


		if (Controller != None)
			Controller.RumbleShake(1.0, 0.5, -1.0);

		if (EPlayerController(Controller).m_AttackTarget.bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Kni_Hit', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Kni_Hit', SLOT_Barks);
	}
	else
	{
		if (bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Kni_Hit', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Kni_Hit', SLOT_Barks);
	}
}

function PlayKnifeDie()
{
	if (bIsPlayerPawn)
	{
		if (Controller != None)
			Controller.RumbleShake(1.0, 0.5, -1.0);

		if (EPlayerController(Controller).m_AttackTarget.bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Kni_Dy', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Kni_Dy', SLOT_Barks);
	}
	else
	{
		if (bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Kni_Dy', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Kni_Dy', SLOT_Barks);
	}
}

function PlayCutThroat()
{

	if (bIsPlayerPawn)
	{


		if (EPlayerController(Controller).m_AttackTarget.bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Cut_Thr', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Cut_Thr', SLOT_Barks);
	}
	else
	{
		if (bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Cut_Thr', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Cut_Thr', SLOT_Barks);
	}
}

function PlaySuffocate()
{


	if (bIsPlayerPawn)
	{
		if (EPlayerController(Controller).m_AttackTarget.bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Suf_Gas', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Suf_Gas', SLOT_Barks);
	}
	else
	{
		if (bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Suf_Gas', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Suf_Gas', SLOT_Barks);
	}
}

function PlayNeckCreak()
{
	if (bIsPlayerPawn)
	{
		if (EPlayerController(Controller).m_AttackTarget.bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Nec_Cre', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Nec_Cre', SLOT_Barks);
	}
	else
	{
		if (bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Nec_Cre', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Nec_Cre', SLOT_Barks);
	}
}

function PlayHandMouth()
{
	if (bIsPlayerPawn)
	{
		if (EPlayerController(Controller).m_AttackTarget.bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Han_Mou', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Han_Mou', SLOT_Barks);
	}
	else
	{
		if (bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Han_Mou', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Han_Mou', SLOT_Barks);
	}
}

function Play_COOP_FO_BGC_Pipe()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_BGC_Pipe', SLOT_SFX);
}

function Play_COOP_FO_HckHoldDown()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_HckHoldDown', SLOT_SFX);
}

function Play_COOP_FO_HckDown()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_HckDown', SLOT_SFX);
}

function Play_COOP_FO_DulRapEWlkRt()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_DulRapEWlkRt', SLOT_SFX);
}

function Stop_COOP_FO_DulRapEWlkRt()
{
	PlaySound(Sound'Coop_FoleyMoves.Stop_COOP_FO_DulRapEWlkRt', SLOT_SFX);
}

function Play_COOP_FO_DulRapEWlkLt()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_DulRapEWlkLt', SLOT_SFX);
}

function Stop_COOP_FO_DulRapEWlkLt()
{
	PlaySound(Sound'Coop_FoleyMoves.Stop_COOP_FO_DulRapEWlkLt', SLOT_SFX);
}

function Play_COOP_FO_BtwAlUpBgP()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_BtwAlUpBgP', SLOT_SFX);
}

function Play_COOP_FO_BoostOver()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_BoostOver', SLOT_SFX);
}

function Play_COOP_FO_HckHoldUp()
{
	PlaySound(Sound'Coop_FoleyMoves.Play_COOP_FO_HckHoldUp', SLOT_SFX);
}

function PlayPadButton()
{
}

function PlayPadOK()
{
}

function PlayPadNOK()
{
}

function PlayOrganicFallHigh()
{
	if (bInexperienced)
		PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Fal_Hig', SLOT_Barks, , , 30.0f, false);
	else
		PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Fal_Hig', SLOT_Barks, , , 30.0f, false);
	MakeNoise(200.0f, AI_HEAR_VOICE, Location, self);
}

event GenerateAINoise(Sound Snd, ESoundAction iAction, ESurfaceType iSurface, optional float Speed)
{
	local float NoiseLevel;
	local vector TargetLoc;

	TargetLoc = Location + tmpVect(0, 0, CollisionHeight);

	switch (iAction)
	{
		case SA_QuietLand:
			switch (iSurface)
			{
				case SURFACE_Carpet:
				case SURFACE_RoofCanevas:
				case SURFACE_SnowPowder:
				case SURFACE_Grass:
				case SURFACE_Sand:
				case SURFACE_Generic:
				case SURFACE_ConcreteHard:
				case SURFACE_ConcreteDirt:
				case SURFACE_WoodHard:
				case SURFACE_MetalHard:
				case SURFACE_WoodBoomy:
				case SURFACE_PlasticSheet:
				case SURFACE_RoofTile:
				case SURFACE_Scaffolding:
				case SURFACE_Mud:
				case SURFACE_None:
				case SURFACE_Plastic:
				case SURFACE_SandBag:
				case SURFACE_Plant:
				case SURFACE_WaterPuddle:
					//No noise
					break;
				case SURFACE_MetalReverb:
				case SURFACE_MetalSheet:
				case SURFACE_Snow:
					Add_dBInfo_ToSound(20.0f, Snd, false);
					MakeNoise(GetSoundRad(20.0f), AI_HEAR_QUIET_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_MediumWater:
				case SURFACE_BubbleWrap:
				case SURFACE_BreakingGlass:
				case SURFACE_Gravel:
					Add_dBInfo_ToSound(40.0f, Snd, false);
					MakeNoise(GetSoundRad(40.0f), AI_HEAR_QUIET_FOOTSTEP, TargetLoc, self);
					break;
			}
			break;
		case SA_Sneak:
			switch (iSurface)
			{
				case SURFACE_Carpet:
				case SURFACE_RoofCanevas:
				case SURFACE_SnowPowder:
				case SURFACE_Grass:
				case SURFACE_Sand:
				case SURFACE_ConcreteDirt:
				case SURFACE_Generic:
				case SURFACE_ConcreteHard:
				case SURFACE_WoodHard:
				case SURFACE_MetalHard:
				case SURFACE_WoodBoomy:
				case SURFACE_PlasticSheet:
				case SURFACE_RoofTile:
				case SURFACE_Scaffolding:
				case SURFACE_Mud:
				case SURFACE_None:
				case SURFACE_Plastic:
				case SURFACE_SandBag:
				case SURFACE_Plant:
				case SURFACE_WaterPuddle:
				case SURFACE_MetalReverb:
				case SURFACE_MetalSheet:
				case SURFACE_Snow:
					//No noise
					break;

				case SURFACE_MediumWater:
				case SURFACE_BubbleWrap:
				case SURFACE_BreakingGlass:
				case SURFACE_Gravel:
					NoiseLevel = 20.0f * (SoundWalkingRatio / 0.65f);
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					if (!NONoisewhenCrouched)
						MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_QUIET_FOOTSTEP, TargetLoc, self);
					break;
			}
			break;
		case SA_Walk:
			switch (iSurface)
			{
				case SURFACE_Carpet:
				case SURFACE_RoofCanevas:
				case SURFACE_SnowPowder:
				case SURFACE_Grass:
					NoiseLevel = 5.0f * (SoundWalkingRatio / 0.65f);
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_QUIET_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_Sand:
				case SURFACE_ConcreteHard:
				case SURFACE_ConcreteDirt:
				case SURFACE_Generic:
				case SURFACE_WoodHard:
				case SURFACE_MetalHard:
					NoiseLevel = 20.0f * (SoundWalkingRatio / 0.65f);
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_QUIET_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_WoodBoomy:
				case SURFACE_PlasticSheet:
				case SURFACE_RoofTile:
				case SURFACE_Scaffolding:
				case SURFACE_Mud:
				case SURFACE_None:
				case SURFACE_Plastic:
				case SURFACE_SandBag:
				case SURFACE_Plant:
				case SURFACE_WaterPuddle:
				case SURFACE_MetalReverb:
				case SURFACE_MetalSheet:
				case SURFACE_Snow:
				case SURFACE_MediumWater:
				case SURFACE_BubbleWrap:
				case SURFACE_BreakingGlass:
				case SURFACE_Gravel:
					NoiseLevel = 40.0f * (SoundWalkingRatio / 0.65f);
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_QUIET_FOOTSTEP, TargetLoc, self);
					break;
			}
			break;
		case SA_RunCrouched:
			switch (iSurface)
			{
				case SURFACE_Carpet:
				case SURFACE_RoofCanevas:
				case SURFACE_SnowPowder:
				case SURFACE_Grass:
					NoiseLevel = 20.0f * ((SoundWalkingRatio - 0.65f) / 0.35f);
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					if (!NONoisewhenCrouched)
						MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_QUIET_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_Sand:
				case SURFACE_ConcreteHard:
				case SURFACE_ConcreteDirt:
				case SURFACE_WoodHard:
				case SURFACE_Generic:
				case SURFACE_MetalHard:
				case SURFACE_WoodBoomy:
				case SURFACE_PlasticSheet:
				case SURFACE_RoofTile:
				case SURFACE_Scaffolding:
				case SURFACE_Mud:
				case SURFACE_None:
				case SURFACE_Plastic:
				case SURFACE_SandBag:
				case SURFACE_Plant:
				case SURFACE_WaterPuddle:
					NoiseLevel = 50.0f * ((SoundWalkingRatio - 0.65f) / 0.35f);
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					if (!NONoisewhenCrouched)
						MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_QUIET_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_MetalReverb:
				case SURFACE_MetalSheet:
				case SURFACE_Snow:
					NoiseLevel = 65.0f * ((SoundWalkingRatio - 0.65f) / 0.35f);
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					if (!NONoisewhenCrouched)
						MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_QUIET_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_MediumWater:
				case SURFACE_BubbleWrap:
				case SURFACE_BreakingGlass:
				case SURFACE_Gravel:
					NoiseLevel = (45.0f * ((SoundWalkingRatio - 0.65f) / 0.35f)) + 20.0f;
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					if (!NONoisewhenCrouched)
						MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_QUIET_FOOTSTEP, TargetLoc, self);
					break;
			}
			break;
		case SA_Jump:
			switch (iSurface)
			{
				case SURFACE_Carpet:
				case SURFACE_RoofCanevas:
				case SURFACE_SnowPowder:
				case SURFACE_Grass:
					Add_dBInfo_ToSound(20.0f, Snd, false);
					MakeNoise(GetSoundRad(20.0f), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_Sand:
				case SURFACE_ConcreteHard:
				case SURFACE_ConcreteDirt:
				case SURFACE_Generic:
				case SURFACE_WoodHard:
				case SURFACE_MetalHard:
				case SURFACE_WoodBoomy:
				case SURFACE_PlasticSheet:
				case SURFACE_RoofTile:
				case SURFACE_Scaffolding:
				case SURFACE_Mud:
				case SURFACE_None:
				case SURFACE_Plastic:
				case SURFACE_SandBag:
				case SURFACE_Plant:
				case SURFACE_WaterPuddle:
					Add_dBInfo_ToSound(30.0f, Snd, false);
					MakeNoise(GetSoundRad(30.0f), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_MetalReverb:
				case SURFACE_MetalSheet:
				case SURFACE_Snow:
				case SURFACE_MediumWater:
				case SURFACE_BubbleWrap:
				case SURFACE_BreakingGlass:
				case SURFACE_Gravel:
					Add_dBInfo_ToSound(40.0f, Snd, false);
					MakeNoise(GetSoundRad(40.0f), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
			}
			break;
		case SA_Run:
			switch (iSurface)
			{
				case SURFACE_Carpet:
				case SURFACE_RoofCanevas:
				case SURFACE_SnowPowder:
				case SURFACE_Grass:
					NoiseLevel = (35.0f * ((SoundWalkingRatio - 0.65f) / 0.35f)) + 5.0f;
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_Sand:
				case SURFACE_ConcreteHard:
				case SURFACE_ConcreteDirt:
				case SURFACE_Generic:
				case SURFACE_WoodHard:
				case SURFACE_MetalHard:
					NoiseLevel = (40.0f * ((SoundWalkingRatio - 0.65f) / 0.35f)) + 20.0f;
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_WoodBoomy:
				case SURFACE_PlasticSheet:
				case SURFACE_RoofTile:
				case SURFACE_Scaffolding:
				case SURFACE_Mud:
				case SURFACE_None:
				case SURFACE_Plastic:
				case SURFACE_SandBag:
				case SURFACE_Plant:
				case SURFACE_WaterPuddle:
					NoiseLevel = (20.0f * ((SoundWalkingRatio - 0.65f) / 0.35f)) + 40.0f;
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_MetalReverb:
				case SURFACE_MetalSheet:
				case SURFACE_Snow:
					NoiseLevel = (25.0f * ((SoundWalkingRatio - 0.65f) / 0.35f)) + 40.0f;
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_MediumWater:
				case SURFACE_BubbleWrap:
				case SURFACE_BreakingGlass:
				case SURFACE_Gravel:
					NoiseLevel = (30.0f * ((SoundWalkingRatio - 0.65f) / 0.35f)) + 40.0f;
					Add_dBInfo_ToSound(NoiseLevel, Snd, false);
					MakeNoise(GetSoundRad(NoiseLevel), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
			}
			break;
		case SA_JumpRun:
		case SA_LandHard:
			switch (iSurface)
			{
				case SURFACE_Carpet:
				case SURFACE_RoofCanevas:
				case SURFACE_SnowPowder:
				case SURFACE_Grass:
					Add_dBInfo_ToSound(40.0f, Snd, false);
					MakeNoise(GetSoundRad(40.0f), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_Sand:
				case SURFACE_ConcreteHard:
				case SURFACE_ConcreteDirt:
				case SURFACE_Generic:
				case SURFACE_WoodHard:
				case SURFACE_MetalHard:
				case SURFACE_WoodBoomy:
				case SURFACE_PlasticSheet:
				case SURFACE_RoofTile:
				case SURFACE_Scaffolding:
				case SURFACE_Mud:
				case SURFACE_None:
				case SURFACE_Plastic:
				case SURFACE_SandBag:
				case SURFACE_Plant:
				case SURFACE_WaterPuddle:
					Add_dBInfo_ToSound(60.0f, Snd, false);
					MakeNoise(GetSoundRad(60.0f), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_MetalReverb:
				case SURFACE_MetalSheet:
				case SURFACE_Snow:
					Add_dBInfo_ToSound(65.0f, Snd, false);
					MakeNoise(GetSoundRad(65.0f), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
				case SURFACE_MediumWater:
				case SURFACE_BubbleWrap:
				case SURFACE_BreakingGlass:
				case SURFACE_Gravel:
					Add_dBInfo_ToSound(70.0f, Snd, false);
					MakeNoise(GetSoundRad(70.0f), AI_HEAR_HEAVY_FOOTSTEP, TargetLoc, self);
					break;
			}
			break;
		case SA_BodyFall:

			//If the body is an NPC and he is dead and he as not been killed by the player don't makenoise
			if (bIsNPCPawn && Health <= 0 && !bKilledByPlayer)
				break;

			if (BodyFallType == BF_None)
				return;
			else if (BodyFallType == BF_Quiet)
				NoiseLevel = 0.1f;
			else if (BodyFallType == BF_Medium)
				NoiseLevel = 0.75f;
			else if (BodyFallType == BF_Loud)
				NoiseLevel = 1.0f;
			else if (BodyFallType == BF_Speed)
			{
				if (Speed <= 2.5f)
					NoiseLevel = 0.1f;
				else if (Speed > 2.5f && Speed <= 5.0f)
					NoiseLevel = 0.5f;
				else
					NoiseLevel = 1.0f;
			}

			switch (iSurface)
			{
				case SURFACE_Carpet:
				case SURFACE_RoofCanevas:
				case SURFACE_SnowPowder:
				case SURFACE_Grass:
					Add_dBInfo_ToSound(40.0f * NoiseLevel, Snd, false);
					KillerActor.MakeNoise(GetSoundRad(40.0f * NoiseLevel), AI_HEAR_WHISPER, TargetLoc, self);
					break;
				case SURFACE_Sand:
				case SURFACE_ConcreteHard:
				case SURFACE_ConcreteDirt:
				case SURFACE_Generic:
				case SURFACE_WoodHard:
				case SURFACE_MetalHard:
				case SURFACE_WoodBoomy:
				case SURFACE_PlasticSheet:
				case SURFACE_RoofTile:
				case SURFACE_Scaffolding:
				case SURFACE_Mud:
				case SURFACE_None:
				case SURFACE_Plastic:
				case SURFACE_SandBag:
				case SURFACE_Plant:
				case SURFACE_WaterPuddle:
					Add_dBInfo_ToSound(60.0f * NoiseLevel, Snd, false);
					KillerActor.MakeNoise(GetSoundRad(60.0f * NoiseLevel), AI_HEAR_WHISPER, TargetLoc, self);
					break;
				case SURFACE_MetalReverb:
				case SURFACE_MetalSheet:
				case SURFACE_Snow:
					Add_dBInfo_ToSound(65.0f * NoiseLevel, Snd, false);
					KillerActor.MakeNoise(GetSoundRad(65.0f * NoiseLevel), AI_HEAR_WHISPER, TargetLoc, self);
					break;
				case SURFACE_MediumWater:
				case SURFACE_BubbleWrap:
				case SURFACE_BreakingGlass:
				case SURFACE_Gravel:
					Add_dBInfo_ToSound(70.0f * NoiseLevel, Snd, false);
					KillerActor.MakeNoise(GetSoundRad(70.0f * NoiseLevel), AI_HEAR_WHISPER, TargetLoc, self);
					break;
			}

			BodyFallType = BF_None;

			break;
	}
}

//-------------------------------[Matthew Clarke - August 16th 2002]-----
//
// Description
//
//
//------------------------------------------------------------------------
event bool ICanBark()
{
	return false;
}

//************************************************************************
//************************************************************************
//*********														   *******
//********					INVENTORY STUFF                         ******
//*********														   *******
//************************************************************************
//************************************************************************

//------------------------------------------------------------------------
//
// Description
//		Called when Pawn anim state changes - also called to setup
//		initial animations.  MUST BE DEFINED IN SUBCLASS.
//
//------------------------------------------------------------------------
function InitAnims()
{
}
event SwitchAnims()
{
}

// Called from certain animation (context specific)
function NotifyAction();

//---------------------------------------[Frederic Blais - 19 Jun 2001]-----
//
// Description
//		Makes sure BaseMoveFlags and current AMove<..> anim set are coherent.
//		Check for potential transition animation and goto transition state
//		if necessary.
//
// Input
//		NewMoveFlags : Current set of movement animations to choose.
//		bForceUpdate : will update even if MoveFlags are the same (called when changing weapons, e.g.)
//
//------------------------------------------------------------------------

event UpdateAnimationSet(MoveFlags NewMoveFlags, optional bool bForceUpdate)
{
}


//----------------------------------------[Frederic Blais - 9 Apr 2001]-----
//
// Description
//		Get a weapon from our inventory.
//
//------------------------------------------------------------------------
event SelectWeapon(optional bool bSelectOneHanded)
{
	local EInventoryItem	NewItem;
	local EInventoryItem	item;
	local bool bItemAdded;
	local int i;

	// Parse Extras Category and if find a weapon, select it
	if (bSelectOneHanded)
		NewItem = FullInventory.GetItemByClass('EOneHandedWeapon');
	else
		NewItem = FullInventory.GetItemByClass('ETwoHandedWeapon');

	if (NewItem == none)
		NewItem = FullInventory.GetItemByClass('EWeapon');

	if (NewItem == none)
	{
		//Check if we had one handed gun in DynInitialInventory
		//If so, spawn one in FullInventory
		bItemAdded = false;
		for (i = 0; i < DynInitialInventory.Length; i++)
		{
			if (DynInitialInventory[i] != none)
			{
				if (ClassIsChildOf(DynInitialInventory[i], class'EOneHandedWeapon'))
				{
					item = Spawn(DynInitialInventory[i], Controller);
					if (item == None)
					{
						Log(self $ " ERROR: Bad inventory item in DynInitialInventory at index" @ i);
						continue;
					}

					if (FullInventory.CanAddItem(item))
					{
						bItemAdded = true;
						item.Add(Controller, Controller, FullInventory);
					}
					else
					{
						Log(self $ " ERROR: Can't add item in Pawn's inventory from DynInitialInventory [" $ item $ "]");
						item.Destroy();
					}
				}
			}
		}

		if (bItemAdded)
		{
			NewItem = FullInventory.GetItemByClass('EWeapon');
			log(self $ "###### new item spawned in FullInventory ######" $ NewItem);
		}
	}

	if (NewItem != none)
	{
		CurrentWeapon	= EWeapon(NewItem);

		SetWeaponLethalness();

		if (NewItem.IsA('EOneHandedWeapon'))
			WeaponHandedness = 1;
		else
			WeaponHandedness = 2;
	}
	else
	{
		// no weapon available -- make sure everything is set accordingly
		HandItem			= none;
		CurrentWeapon		= none;
		WeaponHandedness	= 0;
		WeaponStance		= 0;
	}

	// update anim set after getting weapon
	UpdateAnimationSet(BaseMoveFlags, true);
}

function SetWeaponLethalness()
{
	if (CurrentWeapon != None)
	{
		if (bUseNonLethalWeapon)
		{
			fBulletDamage = 0;
			CurrentWeapon.AmmoPool.BulletType = BU_Shocker;
			CurrentWeapon.bOnlySingle = true;
			CurrentWeapon.BackupSound = CurrentWeapon.FireSingleShotSound;
			CurrentWeapon.FireSingleShotSound = Sound'FisherEquipement.Play_FN2000Launch';
			if (CurrentWeapon.MuzzleFlash != None)
			{
				CurrentWeapon.MuzzleFlash.Destroy();
				CurrentWeapon.MuzzleFlash = None;
			}
		}
		else if (bUseLethalWeapon)
		{
			fBulletDamage = default.fBulletDamage;
			CurrentWeapon.AmmoPool.BulletType = BU_Standard;
			CurrentWeapon.bOnlySingle = false;
			CurrentWeapon.FireSingleShotSound = CurrentWeapon.BackupSound;
			CurrentWeapon.BackupSound = None;
			if (CurrentWeapon.MuzzleFlash == None)
			{
				CurrentWeapon.RefreshMuzzleFlash();
			}
		}
	}
}

//---------------------------------------[Frederic Blais - 25 Sep 2001]-----
//
// Description
//		Intended to check EAIController state and ensure that our
//		MoveFlags match the current state.
//
//		Redefined in EAIPawn.
//
// Input
//		NewMoveFlags :
//
//------------------------------------------------------------------------

event MoveFlags UpdateMoveFlagState(MoveFlags NewMoveFlags, optional bool _bForceAware)
{
	return NewMoveFlags;
}

//---------------------------------------[Frederic Blais - 25 Mar 2002]-----
//
// Description
//		Return appropriate Reaction Animation based on character and anim state.
//
//------------------------------------------------------------------------

function GetReactionAnim(out name Anim, out name AnimB, out float BlendAlpha, optional eReactionAnimGroup ReactionGroup)
{
}


//---------------------------------------[Frederic Blais - 13 Aug 2001]-----
//
// Description
//		Check for possible transition animation between
//		our current BaseMoveFlags and the input NewMoveFlags.
//
//------------------------------------------------------------------------

event CheckForTransition(MoveFlags NewMoveFlags);




//************************************************************************
//************************************************************************
//*********														   *******
//********				     BLENDING WRAPPERS                      ******
//*********														   *******
//************************************************************************
//************************************************************************

//returns
// 1 if going up
// 2 if going down
// 4 if going left
// 8 if going right
function int PlayFenceBlend(float rate, float deltaTime)
{
	local float fRatio, newratio, blendalpha, blendtarget, blendtime;
	local vector vMoveDir;
	local int l_dir;
//	local bool l_willtween;
	l_dir = 0;

	SetPhysics(PHYS_Fence);

	if (VSize(Velocity) == 0.0)
	{
		return l_dir;
	}

	vMoveDir = Normal(Velocity);
//	l_willtween = false;
	if (vMoveDir.Z > -0.1)
	{
		//if (IsTweening(BASEMOVEMENTCHANNEL) ||
		//    ((GetAnimName(BASEMOVEMENTCHANNEL) != ABlendFence.m_forward) ||
		//	  ((GetAnimName(BASEMOVEMENTCHANNEL) == ABlendFence.m_forward) &&
		//	   (IsAnimBackward(BASEMOVEMENTCHANNEL)))))
		//{
		//	log("willtween1 " $ IsTweening(BASEMOVEMENTCHANNEL) $ " " $ GetAnimName(BASEMOVEMENTCHANNEL) $ " " $ ABlendFence.m_forward $ " " $ IsAnimBackward(BASEMOVEMENTCHANNEL));
		//	l_willtween = true;
		//}
		LoopAnim(ABlendFence.m_forward, rate, 0.1);
		l_dir = 1;
	}
	else
	{
		//if (IsTweening(BASEMOVEMENTCHANNEL) ||
		//	((GetAnimName(BASEMOVEMENTCHANNEL) != ABlendFence.m_forward) ||
		//	 ((GetAnimName(BASEMOVEMENTCHANNEL) == ABlendFence.m_forward) &&
		//	  (IsAnimBackward(BASEMOVEMENTCHANNEL) == false))))
		//{
		//	log("willtween2 " $ IsTweening(BASEMOVEMENTCHANNEL) $ " " $ GetAnimName(BASEMOVEMENTCHANNEL) $ " " $ ABlendFence.m_forward $ " " $ IsAnimBackward(BASEMOVEMENTCHANNEL));
		//	l_willtween = true;
		//}
		LoopAnim(ABlendFence.m_forward, rate, 0.1, , true);
		l_dir = 2;
	}

	if (Abs(vMoveDir.Z) < 0.999)
	{
		newratio = Acos(Abs(vMoveDir.Z)) * TWOOVERPI;
		GetBlendParams(BLENDMOVEMENTCHANNEL, blendalpha, blendtarget, blendtime);
		fRatio = DampFloat(blendalpha, newratio, 1, deltaTime);

		if ((ToWorldDir(vect(0, 1, 0)) dot vMoveDir) > 0)
		{
			//make sure there are not 2 channel that will tween, avoids pops
			//if (l_willtween &&
			//	((GetAnimName(BLENDMOVEMENTCHANNEL) != ABlendFence.m_forwardRight) ||
			//	  ((GetAnimName(BLENDMOVEMENTCHANNEL) == ABlendFence.m_forwardRight) &&
			//		(IsAnimBackward(BLENDMOVEMENTCHANNEL)) ||
			//		(blendalpha <0.0001f))))
			//{
			//	//wait for tweening to be done on other channel
			//	log("tween1 " $ l_willtween $ " " $ GetAnimName(BLENDMOVEMENTCHANNEL) $ " " $ ABlendFence.m_forwardRight $ " " $ IsAnimBackward(BLENDMOVEMENTCHANNEL) $ " " $ blendalpha);
			//}
			//else
			//{
			//	log("notween1 " $ l_willtween $ " " $ GetAnimName(BLENDMOVEMENTCHANNEL) $ " " $ ABlendFence.m_forwardRight $ " " $ IsAnimBackward(BLENDMOVEMENTCHANNEL) $ " " $ blendalpha);
			SynchAnim(ABlendFence.m_forwardRight, BLENDMOVEMENTCHANNEL, true, 0.1, fRatio);
			if (l_dir <= 1)
				l_dir = 8;
		//}
		}
		else
		{
			//make sure there are not 2 channel that will tween, avoids pops
			//if (l_willtween &&
			//	 ((GetAnimName(BLENDMOVEMENTCHANNEL) != ABlendFence.m_forwardRight) ||
			//	  ((GetAnimName(BLENDMOVEMENTCHANNEL) == ABlendFence.m_forwardRight) &&
			//	    (IsAnimBackward(BLENDMOVEMENTCHANNEL) == false) ||
			//	    (blendalpha <0.0001f))))
			//{
			//	//wait for tweening to be done on other channel
			//	log("tween2 " $ l_willtween $ " " $ GetAnimName(BLENDMOVEMENTCHANNEL) $ " " $ ABlendFence.m_forwardRight $ " " $ IsAnimBackward(BLENDMOVEMENTCHANNEL) $ " " $ blendalpha);
			//}
			//else
			//{
			//	log("notween2 " $ l_willtween $ " " $ GetAnimName(BLENDMOVEMENTCHANNEL) $ " " $ ABlendFence.m_forwardRight $ " " $ IsAnimBackward(BLENDMOVEMENTCHANNEL) $ " " $ blendalpha);
			SynchAnim(ABlendFence.m_forwardRight, BLENDMOVEMENTCHANNEL, true, 0.1, fRatio, , , true);
			if (l_dir <= 1)
				l_dir = 4;
		//}
		}
	}
	else
		AnimBlendToAlpha(BLENDMOVEMENTCHANNEL, 0, 0.2);
	return l_dir;
}

function PlaySTWAnim(name animSt, name animCr, float rate, float tweenTime, bool continueAtFrame, optional bool skipTweenTarget)
{
	MirrorAnim(m_currentHand == CHRIGHT);

	if (bIsCrouched)
		LoopAnimOnly(animCr, rate, tweenTime, , continueAtFrame, skipTweenTarget);
	else
		LoopAnimOnly(animSt, rate, tweenTime, , continueAtFrame, skipTweenTarget);
}

//---------------------------------------[Frederic Blais - 25 Apr 2001]-----
//
// Description
//		For EAIController - calls PlayAnimOnly and makes sure the
//		character stops moving.
//
//		Returns TRUE if animation gets played.
//
//------------------------------------------------------------------------

event bool PlayAnimNoMovement(name Sequence, optional float Rate, optional float TweenTime, optional bool bBackward)
{
	Acceleration = vect(0, 0, 0);       // stop moving dammit
	GroundSpeed  = 0;

	if (Sequence == '')
		PlayAnimOnly(AWait, Rate, TweenTime, bBackward);
	else
		PlayAnimOnly(Sequence, Rate, TweenTime, bBackward);

	return true;
}

function vector GetExtent()
{
	local vector Extent;

	Extent.X = CollisionRadius;
	Extent.Y = CollisionRadius;
	Extent.Z = CollisionHeight;

	return Extent;
}


function vector GetFullExtent()
{
	local vector Extent;

	Extent.X = StandRadius;
	Extent.Y = StandRadius;
	Extent.Z = StandHeight;

	return Extent;
}

function vector GetCrouchExtent()
{
	local vector Extent;

	Extent.X = CrouchRadius;
	Extent.Y = CrouchRadius;
	Extent.Z = CrouchHeight;

	return Extent;
}

//----------------------------------------[Frederic Blais - 9 Apr 2001]-----
//
// Description
//		Called after Controller possesses us so we know it's time to initialize.
//		Spawn & Add Inventory to Controller.
//
//------------------------------------------------------------------------
function PossessedBy(Controller C)
{
	local int i;
	local EInventoryItem item;
	local EchelonLevelInfo elevel;

	Super.PossessedBy(C);
	eGame = EchelonGameInfo(Level.Game);

	ELevel = EchelonLevelInfo(Level);

	// Load all special sequence anims specified per maps
	if (bIsPlayerPawn)
	{
		for (i = 0; i < elevel.SpecialEventAnimsPlayer.Length; i++)
		{
			LinkSkelAnim(elevel.SpecialEventAnimsPlayer[i]);
		}
	}
	else
	{
		for (i = 0; i < elevel.SpecialEventAnims.Length; i++)
		{
			LinkSkelAnim(elevel.SpecialEventAnims[i]);
		}
	}

	if (C != none)
	{
		// spawn & add inventory items to our controller
		for (i = 0; i < DynInitialInventory.Length; i++)
		{
			if (DynInitialInventory[i] != none)
			{
				item = Spawn(DynInitialInventory[i], C);
				if (item == None)
				{
					Log(self $ " ERROR: Bad inventory item in DynInitialInventory at index" @ i);
					continue;
				}

				if (FullInventory.CanAddItem(item))
					item.Add(C, C, FullInventory);
				else
				{
					Log(self $ " ERROR: Can't add item in Pawn's inventory from DynInitialInventory [" $ item $ "]");
					item.Destroy();
				}
			}
		}
	}
	else
		Log("Warning!  EPAWN JustPossessed - no Controller yet, can't add inventory.");

}

//----------------------------------------[Frederic Blais - 6 Apr 2001]-----
//
// Description
//		Given position, rotate Pawn around Z so that it is oriented
//		towards that position.
//
// Input
//		Target : position of target
//		deltaTime :
//
//------------------------------------------------------------------------
event bool RotateTowardsPosition(vector Target, optional int TurnSpeed)
{
	local vector vDirection;

	vDirection		= Target - location;		// get difference between our position and target position
	vDirection		= Normal(vDirection);		// normalize

	return RotateTowardsRotator(Rotator(vDirection), TurnSpeed);
}



//************************************************************************
//************************************************************************
//*********														   *******
//********			 ANIMATION PLAYBACK & MANAGEMENT                ******
//*********														   *******
//************************************************************************
//************************************************************************

//------------------------------------------------------------------------
// Description
//		Quick wrapper around old AnimSequence
//------------------------------------------------------------------------
event name GetAnimName(optional int Channel)
{
	local name CurrentAnimSeq;
	local float CurrentFrame, CurrentRate, NumFrames;
	GetAnimParams(Channel, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrames);
	return CurrentAnimSeq;
}

event float GetAnimBlendAlpha(optional int Channel)
{
	local float blendalpha, blendtarget, blendtime;
	GetBlendParams(Channel, blendalpha, blendtarget, blendtime);
	return blendalpha;
}

event bool ShouldPlaySpecialWait()
{
	local bool bRet;

	bRet = WeaponStance == 0	&&		// Pevent the case where it would continue to loop an extra anim with gun in hand
			!IsExtraWaiting()	&&
			!IsPawnTalking()		&&
			EPlayerController(Controller).CanPlayBoredSounds() &&
			IdleTime != 0		&&
			Level.TimeSeconds - IdleTime > 60.f;

	if (bRet)
		IdleTime = 0.0f;

	return bRet;
}

//------------------------------------------------------------------------
// Description
//		Is playing specific waiting anims
//		f=0 stand or crouch, f=1 stand only, f=2 crouch only
//------------------------------------------------------------------------
event bool IsExtraWaiting(optional int f);

//------------------------------------------------------------------------
// Description
//		is playing any waiting anims
//------------------------------------------------------------------------
event bool IsWaiting()
{
	local name CurrentAnimSeq;
	CurrentAnimSeq = GetAnimName();

	return (IsExtraWaiting()					||
			CurrentAnimSeq == ARelax			||
			CurrentAnimSeq == AWait				||
			CurrentAnimSeq == ARelaxCrouch		||
			CurrentAnimSeq == AWaitCrouch		||
			CurrentAnimSeq == AWaitCrouchIn);
}


//---------------------------------------[Frederic Blais - 29 Aug 2001]-----
//
// Description
//
//		For the NPC : Wait while facing Focus with body oriented on ForwardRotation.
//		Handles turning, etcetera.
//
//------------------------------------------------------------------------

event PlayWaitingBlend(vector ForwardDirection, vector FocusDirection, float YawDiff, float TweenTime)
{
	local name CurrentAnimSeq;
	local float CurrentFrame, CurrentRate;
	local vector vCross;
	local int i;

	plog("PlayWaitingBlend in default state... AWaitIn: " $ AWaitIn $ " AWait: " $ AWait);

	if (AWaitIn != '')
	{
		// special stop transition anim
		//AddTransition('s_Waiting', AWaitIn, , 0.45f, 0.3f, , true);
	}
	else
	{
		// tweening to wait anims
		//AddTransition('s_Waiting', AWait, , 0.275f, 0.3f, , true);
	}

	if (TransitionQueue.Length > 0)
		GotoState('s_Transition');

}

function PlayMoveTo(Rotator ViewRotation, optional Actor ViewTarget)
{
	if (!bIsCrouched)
		LoopAnimOnly(AWalk, , 0.2);
//	else
//		LoopAnim(AWalkCrouch, , 0.2);
}

function DoJumping()
{
	Velocity.Z = JumpZ;
	bWantsToCrouch = false;

	// if we are on a platform
	if (Base != None && Base.bIsMover)
		Velocity.Z += Base.Velocity.Z;
}

event bool IsJumpingForward()
{
	local name CurrentAnimSeq;
	CurrentAnimSeq = GetAnimName();

	return CurrentAnimSeq == AJumpForwardR || CurrentAnimSeq == AJumpForwardL;
}

function bool PlayJumpStart(int GEOProbability)
{
	local vector horiSpeed;
	local name CurrentAnimSeq;
	local float CurrentFrame, CurrentRate, tweenTime, NumFrame;

	GetAnimParams(0, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrame);

	horiSpeed = Velocity;
	horiSpeed.Z = 0;
	if (VSize(horiSpeed) <= 10.0)
	{
		Velocity = vect(0, 0, 0);
		Acceleration = vect(0, 0, 0);

		if (GEOProbability == 0)
			AJumpStart = 'jumpStAlUm0';
		else
			AJumpStart = 'jumpStAlUp0';

		if (bWantsToCrouch)
		{
			SetAnimFrame(0, 0.1);
			PlayAnimOnly(AJumpStart, , 0.2, , true);
		}
		else
		{
			if (GetAnimName() == 'BkWlStNrFd0')
				PlayAnimOnly(AJumpStart, , 0.2);
			else
				PlayAnimOnly(AJumpStart);
		}

		return true;
	}
	else
	{
		if (bIsCrouched)
			tweenTime = 0.1;
		else
			tweenTime = 0.03;
		if (CurrentFrame < 0.10 || CurrentFrame > 0.70)
			PlayAnimOnly(AJumpForwardR, , tweenTime);
		else
			PlayAnimOnly(AJumpForwardL, , tweenTime);
	}

	return false;
}

function PlayInAir()
{
	local name AnimName;

	if (!Controller.bIsPlayer)
		return;

	AnimName = GetAnimName();

	if (AnimName == ALandAttack)
		return;

	switch (AnimName)
	{
		case AJumpStart:
			if (!IsAnimating())
			{
				if (AJumpStart == 'jumpStAlUm0')
					LoopAnimOnly(AFall, , 0.75);
				else
					LoopAnimOnly(AFall, 1.0, 1.2);
			}
			break;

		case AJumpForwardR:
		case AJumpForwardL:
			if (IsAnimating())
				return;

			if (SpecialAnim != '')
				LoopAnimOnly(SpecialAnim, , 0.2);
			else
			{
				if (!bWantsToCrouch)
				{
					LoopAnimOnly(AFall, , 0.2);
				}
				else
					LoopAnimOnly(AFallQuiet, , 0.3);
			}
			break;

		case AFall:
		case AFallQuiet:
		case AFallFree:
			// Play fall to death animation if velocity is exceeding defined value
			if (Abs(Velocity.Z) >= (eGame.MaxBeforeDeath + 100.0)) // 100.0 is for safety, not to play sound before really dying
			{
				if (Health > 0 && (!EPlayerController(Controller).bInvincible) &&
					(EPlayerController(Controller).CurrentVolume == None || !EPlayerController(Controller).CurrentVolume.bLiquid))
				{
					if (!Level.bMultiplayerMap)
					{
						if (!IsPlaying(Sound'FisherVoice.Play_SamFallDeath'))
							PlaySound(Sound'FisherVoice.Play_SamFallDeath', SLOT_SFX);
					}
					else
					{
						if (!IsPlaying(Sound'FisherVoice.Play_CO_FallDeath'))
							PlaySound(Sound'FisherVoice.Play_CO_FallDeath', SLOT_SFX);
					}
				}
				LoopAnimOnly(AFallFree, , 0.2);
				return;
			}
		default:
			if (SpecialAnim != '')
				LoopAnimOnly(SpecialAnim, , 0.2);
			else
			{
				if (!bWantsToCrouch)
				{
					if (Controller.bIsPlayer)
					{
						if (AnimName != AFall)
						{
							LoopAnimOnly(AFall, , 0.2);
							BlendAnimOverCurrent(ALandQuiet, 0.2f, /*bonename*/, /*rate*/, /*tweentime*/, BLENDMOVEMENTCHANNEL, /*backward*/, 0.3f, true);
						}
					}
					else
						LoopAnimOnly(AFall, , 0.2);

				}
				else
				{
					LoopAnimOnly(AFallQuiet, , 0.3);
				}
			}
			break;
	}
}

function PlayDoorOpen(optional bool RightSide)
{
	if (RightSide)
	{
		if (!bIsCrouched)
			PlayAnimOnly(ADoorOpenRt, , 0.20);
		else
			BlendAnimOverCurrent(ADoorOpenRt, 1, UpperBodyBoneName, , 0.2);
	}
	else
	{
		if (!bIsCrouched)
			PlayAnimOnly(ADoorOpenLt, , 0.20);
		else
			BlendAnimOverCurrent(ADoorOpenLt, 1, UpperBodyBoneName, , 0.2);
	}
}

function PlayReload(optional bool upperOnly, optional bool bigTween, optional name AnimName)
{
	local name BoneName;
	local float tweenTime;
	if (bigTween)
		tweenTime = 0.3;
	else
		tweenTime = 0.2;
	if (VSize(Velocity) > 0 || upperOnly)
		BoneName = UpperBodyBoneName;

	if (AnimName != '')
	{
		BlendAnimOverCurrent(AnimName, 1, BoneName, , tweenTime);
	}
	else
	{
		if (!bIsCrouched)
			BlendAnimOverCurrent(AReload, 1, BoneName, , tweenTime);
		else
			BlendAnimOverCurrent(AReloadCrouch, 1, BoneName, , tweenTime);
	}
}

event bool IsReloading()
{
	local name CurrentAnimSeq;
	CurrentAnimSeq = GetAnimName(ACTIONCHANNEL);

	return ((CurrentAnimSeq == AReload || CurrentAnimSeq == AReloadCrouch) && IsAnimating(ACTIONCHANNEL));
}

function ForceWaitingPose(EPhysics inPhysictype, optional bool bForceRelax, optional float in_framepct, optional float in_tween, optional float in_relaxtime)
{
//	Log("befpct=" $ in_framepct $ " beffram=" $ in_tween);

	if (inPhysictype != PHYS_None)
		SetPhysics(inPhysictype);

//	if (in_framepct == 0.0f)
//		in_framepct = 0.92f;	//no parameter passed, default value
	if (in_framepct < 0.0f)
		in_framepct = 0.0f;		//we want a real 0.0f !

	if (in_tween == 0.0f)
		in_tween = 0.2f;	//no parameter passed, default value
	if (in_tween < 0.0f)
		in_tween = 0.0f;	//we want a real 0.0f !
	if (in_relaxtime == 0.0f)
		in_relaxtime = 0.1f;//no parameter passed, default value
	if (in_relaxtime < 0.0f)
		in_relaxtime = 0.0f;//we want a real 0.0f !

//	Log("pct=" $ in_framepct $ " fram=" $ in_tween);

	if (bForceRelax == false)
		ResetRelax();

	if (bIsCrouched)
	{
		if (bIsNPCPawn)
			PlayAnimOnly(AWaitCrouch);		//since NPC don't have the same walk/wait system pose than Sam
		else
		{
			PlayAnimOnly(AWalkCrouch);
			if (bForceRelax)
				ForceRelax(1.0, in_relaxtime);
			ResetToIdlePose(in_framepct, in_tween);
		}
	}
	else
	{
		if (bIsNPCPawn)
			PlayAnimOnly(AWait);			//since NPC don't have the same walk/wait system pose than Sam
		else
		{
			PlayAnimOnly(AWalk, 1.0f, in_tween);	//should be commented sine ResetBoneRoot must be called
			if (bForceRelax)
				ForceRelax(1.0, in_relaxtime);
			ResetToIdlePose(in_framepct, in_tween);
		}
	}
}

//************************************************************************
//************************************************************************
//*********														   *******
//********			        NARROW LADDER STUFF                     ******
//*********														   *******
//************************************************************************
//************************************************************************

function PlayNarrowLadderInBottom()
{
	PlayAnimOnly(ANLInBottom);
	SetPhysics(PHYS_RootMotion);
}

function PlayNarrowLadderInTop()
{
	SetPhysics(PHYS_Linear);
	PlayAnimOnly(ANLInTop, , 0.1f);
}

function PlayNarrowLadderOutBottom()
{
	if (m_currentHand == CHLEFT)
		PlayAnimOnly(ANLOutBottomRight, , 0.15, true);
	else
		PlayAnimOnly(ANLOutBottomLeft, , 0.15, true);
}

function PlayNarrowLadderUp(float rate)
{
	switch (m_currentHand)
	{
		case CHNONE:
			PlayAnimOnly('LaddStAlBgR', rate);
			m_currentHand = CHLEFT;
			break;
		case CHLEFT:
			PlayAnimOnly(ANLUpLeft, rate);
			m_currentHand = CHRIGHT;
			break;
		case CHRIGHT:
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
			PlayAnimOnly(ANLTopUpRight, rate, , true);
			m_currentHand = CHLEFT;
			return true;
		case CHLEFT:
			PlayAnimOnly(ANLUpRight, rate, , true);
			m_currentHand = CHRIGHT;
			return false;
		case CHRIGHT:
			PlayAnimOnly(ANLUpLeft, rate, , true);
			m_currentHand = CHLEFT;
			return false;
	}
}

function PlayNarrowLadderSlideDown(float tweenTime)
{
	m_currentHand = CHNONE;
	LoopAnimOnly(ANLSlideDown, , tweenTime);
}

function PlayNarrowLadderWait(float tweenTime)
{
	switch (m_currentHand)
	{
		case CHNONE:
			LoopAnimOnly(ANLWaitTop, , tweenTime);
			break;
		case CHLEFT:
			LoopAnimOnly(ANLWaitRight, , tweenTime);
			break;
		case CHRIGHT:
			LoopAnimOnly(ANLWaitLeft, , tweenTime);
			break;
	}
}

function PlayNarrowLadderTopUp(float rate)
{
	switch (m_currentHand)
	{
		case CHLEFT:
			PlayAnimOnly(ANLTopUpRight, rate);
			break;
		case CHRIGHT:
			PlayAnimOnly(ANLTopUpLeft, rate);
			break;
	}
	m_currentHand = CHNONE;
}

function PlayNarrowLadderTopDown()
{
	// Always right
	PlayAnimOnly(ANLTopDownRight);
	m_currentHand = CHRIGHT;
}

function bool PlayNLPLand(bool crouch, float zSpeed)
{
	local name AnimName;

	MirrorAnim(false);
	if (crouch)
		AnimName = ALandQuiet;
	else if (zSpeed < -400.0f)
		AnimName = ALandLow;
	SetPhysics(PHYS_Walking);

	if (AnimName != '')
	{
		PlayAnimOnly(AnimName, , 0.1);
		return true;
	}
	else
	{
		LoopAnimOnly(AWait, 1.0, 0.15);
		return false;
	}
}

//************************************************************************
//************************************************************************
//*********														   *******
//********			              ZIPLINE                           ******
//*********														   *******
//************************************************************************
//************************************************************************
function PlayZipLineWait(bool crouched)
{
	local name CurrentAnimSeq;
	CurrentAnimSeq = GetAnimName();

	if ((CurrentAnimSeq == 'ZippStAlBg0' || CurrentAnimSeq == 'ZippCrAlEd0' || CurrentAnimSeq == 'ZippCrAlBg0') &&
		IsAnimating())
		return;

	if (crouched)
		LoopAnimOnly('ZippCrAlDn0', 1.0, 0.1);
	else
		LoopAnimOnly('ZippStAlDn0', 1.0, 0.1);
}

function PlayZipLineTransition(bool crouched)
{
	local name CurrentAnimSeq;
	CurrentAnimSeq = GetAnimName();

	if (crouched && CurrentAnimSeq != 'ZippCrAlBg0')
		PlayAnimOnly('ZippCrAlBg0', 1.0, 0.1);
	else if (!crouched && CurrentAnimSeq != 'ZippCrAlEd0')
		PlayAnimOnly('ZippCrAlBg0', 1.0, 0.1, true);
}

function bool ZipInTrans()
{
	local name CurrentAnimSeq;
	CurrentAnimSeq = GetAnimName();

	return ((CurrentAnimSeq == 'ZippCrAlBg0') || (CurrentAnimSeq == 'ZippCrAlEd0'));
}

//************************************************************************
//************************************************************************
//*********														   *******
//********			              PIPE STUFF                        ******
//*********														   *******
//************************************************************************
//************************************************************************
function FlipHands()
{
	if (m_currentHand == CHLEFT)
		m_currentHand = CHRIGHT;
	else
		m_currentHand = CHLEFT;
}

function PlayPipe(name rAnim,
					float rate,
					optional float tween,
					optional bool reverse,
					optional bool noFlip,
					optional bool flipMirror,
					optional bool noLoop)
{
	if (m_currentHand == CHLEFT)
		MirrorAnim(!flipMirror);
	else
		MirrorAnim(flipMirror);

	if (!noLoop)
		LoopAnimOnly(rAnim, rate, tween, reverse);
	else
		PlayAnimOnly(rAnim, rate, tween, reverse);

	if (!noFlip)
		FlipHands();
}

function PlayPipeOutBottom()
{
	if (m_currentHand == CHLEFT)
	{
		MirrorAnim(true);
		PlayAnimOnly('pipvstalior', , 0.15, true);
	}
	else
	{
		MirrorAnim(false);
		PlayAnimOnly('pipvstalior', , 0.15, true);
	}
}

function PlayRoll()
{
	local name CurrentAnimSeq;
	local float CurrentFrame, CurrentRate, NumFrame;

	GetAnimParams(0, CurrentAnimSeq, CurrentFrame, CurrentRate, NumFrame);

	if (CurrentFrame > 0.25 && CurrentFrame < 0.75)
		PlayAnimOnly('RollStAlFdL', , 0.1);
	else
		PlayAnimOnly('RollStAlFdR', , 0.1);
}

//************************************************************************
//************************************************************************
//*********														   *******
//********			        DAMAGE, DEATH, AND DYING                ******
//*********														   *******
//************************************************************************
//************************************************************************
event bool IsHurt()
{
	return (float(Health) / float(InitialHealth)) < 0.2;
}

function GetApproxPillFromHit(out int PillTag, eDamageType DType, Vector HitLocation)
{
	local Vector	Y, HitDir;
	local float		DotY, Percent;

	// Always keep a valid PillTag and even if 0, if Damage == DM_None, keep this (ShotGun)
	if (PillTag != 0 || DType == DM_None)
		return;

	Y		= Vect(0, 1, 0) >> Rotation;
	HitDir	= HitLocation - Location;
	HitDir.Z = 0;
	HitDir	= Normal(HitDir);
	DotY	= HitDir Dot Y;
	Percent = (HitLocation.Z - Location.Z) / CollisionHeight;

	// Head zone
	if (Percent > 0.68)
		PillTag = P_Head;

	// Middle zone .. Check for chest(front) or arms(left/right)
	else if (Percent >= 0)
	{
		// Chest
		if (DotY < 0)
			PillTag = P_LBody;
		else
			PillTag = P_RBody;
	}

	// legs
	else
	{
		if (DotY < 0)
			PillTag = P_LThigh;
		else
			PillTag = P_RThigh;
	}

	if (PillTag == 0)
		Log("ERROR in GetApproxBoneFromHit to calculate pill from cylinder");

	//log("GetApproxPillFromHit returned pill" @ PillTag);
}

function UnValidateFacial(INT in_facial)
{
	if (Emotions != None)
		Emotions.UnSetMood(in_facial);
}

function ValidateFacial(INT in_facial, FLOAT in_fadein)
{
	//now animation dependant except for whistle, uses curious
	local float l_holdfacialtime;
	if (Emotions == None)
		return;
	if (in_facial == Emotions.EMT_Whistle)
	{
		//use for whistle purpose !
		Emotions.SetMood(in_facial, 255, in_fadein, 0.05f, 0.5f, true);
	}
	else if (in_facial == Emotions.EMT_Unconscious)
	{
		Emotions.SetMood(in_facial, 255, in_fadein, 0.1f, -1, true);
	}
	else if (in_facial == Emotions.EMT_Drop)
	{
		//the guy drops an item !
		if (Emotions.GetRemainingTime(in_facial) < 0)
		{
			l_holdfacialtime = (FRand() * 1.0f) + 3.0f; //from 3 to 4 seconds;
			Emotions.SetMood(in_facial, 255, in_fadein, 0.1f, l_holdfacialtime, true);
		}
	}
	//else if (in_facial == Emotions.EMT_Grab)
	//{
	//	//grab facial, stay there for a couple of seconds, and redo the random for another face of the same emotion
	//	if (Emotions.GetRemainingTime(in_facial) < 0)
	//	{
	//		l_holdfacialtime = (FRand() * 2.5f) + 1.5f; //from 1.5 to 4 seconds
	//		Emotions.SetMood(in_facial, 255, in_fadein, 0.1f, l_holdfacialtime, true);
	//	}
	//}
	//else if (in_facial == Emotions.EMT_Grabbed)
	//{
	//	//the guy is grabbed, stay there for a couple of seconds, and redo the random for another face of the same emotion
	//	if (Emotions.GetRemainingTime(in_facial) < 0)
	//	{
	//		l_holdfacialtime = (FRand() * 2.5f) + 1.5f; //from 1.5 to 4 seconds
	//		Emotions.SetMood(in_facial, 255, in_fadein, 0.1f, l_holdfacialtime, true);
	//	}
	//}
	//else if (in_facial == Emotions.EMT_Electrocution)
	//{
	//	//the guy is getting electrocuted,
	//	if (Emotions.GetRemainingTime(in_facial) < 0)
	//	{
	//		l_holdfacialtime = (FRand() * 1.5f) + 0.5f; //from 0.5 to 2 seconds
	//		Emotions.SetMood(in_facial, 255, in_fadein, 0.1f, l_holdfacialtime, true);
	//	}
	//}
	//else if (in_facial == Emotions.EMT_AtWork)
	//{
	//	//the guy is working hard !
	//	if (Emotions.GetRemainingTime(in_facial) < 0)
	//	{
	//		l_holdfacialtime = (FRand() * 2.5f) + 1.5f; //from 1.5 to 4 seconds
	//		Emotions.SetMood(in_facial, 255, in_fadein, 0.1f, l_holdfacialtime, true);
	//	}
	//}
	//else if (in_facial == Emotions.EMT_Precision)
	//{
	//	//the guy is precise !
	//	if (Emotions.GetRemainingTime(in_facial) < 0)
	//	{
	//		l_holdfacialtime = (FRand() * 2.0f) + 2.0f; //from 2 to 4 seconds;
	//		Emotions.SetMood(in_facial, 255, in_fadein, 0.1f, l_holdfacialtime, true);
	//	}
	//}
	//else if (in_facial == Emotions.EMT_Pickup)
	//{
	//	//the guy picks an item !
	//	if (Emotions.GetRemainingTime(in_facial) < 0)
	//	{
	//		l_holdfacialtime = (FRand() * 1.0f) + 3.0f; //from 3 to 4 seconds;
	//		Emotions.SetMood(in_facial, 255, in_fadein, 0.1f, l_holdfacialtime, true);
	//	}
	//}
	//else if (in_facial == Emotions.EMT_Falls)
	//{
	//	//the guy drops an item !
	//	if (Emotions.GetRemainingTime(in_facial) < 0)
	//	{
	//		l_holdfacialtime = (FRand() * 1.8f) + 0.2f; //from 0.2 to 2 seconds;
	//		Emotions.SetMood(in_facial, 255, in_fadein, 0.1f, l_holdfacialtime, true);
	//	}
	//}
	//else if (in_facial == Emotions.EMT_Relief)
	//{
	//	//the guy drops an item !
	//	if (Emotions.GetRemainingTime(in_facial) < 0)
	//	{
	//		l_holdfacialtime = 2.0f; //2 seconds;
	//		Emotions.SetMood(in_facial, 255, in_fadein, 0.1f, l_holdfacialtime, true);
	//	}
	//}
	//EMT_Neutral
	//EMT_Stress
	//EMT_Hurt
	//EMT_OutofBreath
	//EMT_Surprise
	//EMT_Pain
	//EMT_Relief
	//EMT_Curious
	//EMT_Satisfaction
	//EMT_Deception
	//EMT_Precision
	//EMT_AtWork
	//EMT_Dead
	//EMT_Unconscious
	//EMT_Waiting
	//EMT_Falls
	//EMT_Grab
	//EMT_Electrocution
	//EMT_Fire
	//EMT_Pickup
	//EMT_Drop
	//EMT_Rappeling
	//EMT_Trade
	//EMT_Balance
	//EMT_PartnerDied
	//EMT_Grabbed
	//EMT_GrabMove
}

function ApplyFacialDamageEmotion(float in_pctloss, EDamageType DamageType)
{
	local float l_alpha;

	//if (DamageType == DM_None)
	//if (DamageType == DM_Electrostatic)
	//if (DamageType == DM_Ambient)
	//if (DamageType == DM_Fire)
	//if (DamageType == DM_Electrocution)
	//if (DamageType == DM_Knock)
	//if (DamageType == DM_Gas)
	//if (DamageType == DM_Stun)
	//if (DamageType == DM_Crush)
	//if (DamageType == DM_Knife)

	//if character loses more than 0.25% of his health, make full Hurt facial
	l_alpha = FClamp(in_pctloss, 0.0f, 0.25f);
	l_alpha = l_alpha / 0.25f;

	//log("apply damage [" $ in_pctloss $ "] = " $ l_alpha);
	if (Emotions != None)
		Emotions.SetMood(Emotions.EMT_Pain, l_alpha * 255, 0.0f, 0.1f, 1.0f, true);
}


function PlayDamageSound(EDamageType damageType, Sound DamageSound, float fNoiseEventRange, AIEventType EventType)
{
	if (Controller.GetStateName() != 's_Unconscious' && Health > 0 && !bIsInert)
	{
		MakeNoise(fNoiseEventRange, EventType, Location, self);

		if (damageType == DM_None)
			PlaySound(DamageSound, SLOT_SFX);
	}
}

//------------------------------------------------------------------------
// Description
//		This version of TakeDamage uses the PillTag for its basic damage
//		treatment.
//------------------------------------------------------------------------
function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, vector HitNormal, Vector momentum, EDamageType DamageType, optional int PillTag)
{
	local Controller Killer;
	local bool bAlreadyDead, bTran;
	local EDamageType backUpdamageType;
	local int backUpHealth;
	local float pctloss;

	// For any NPCs that can't be damaged
	if (bIgnoreDamage)
	{

		return;
	}

	if (bIsMorgenholt)
	{
		if (instigatedBy != None && instigatedBy.bIsPlayerPawn && DamageType == DM_None)
			Interaction.Trigger(self, instigatedBy, 'EVENT_MorgenholtDamage');

		return;
	}

	//Flash grenade does not affect NPC when there eyes are closed.
	if (bIsNPCPawn && DamageType == DM_Stun && bNoSeeing)
	{

		return;
	}

	// NPCs with a gas mask are immuned to gas damage.
	if ((DamageType == DM_Gas || DamageType == DM_GasStickyCam) && m_bIgnoreGas)
	{

		return;
	}





	if (!bIsPlayerPawn)
		StopAllVoicesActor(true);

	backUpHealth = Health;
	bAlreadyDead = (Health <= 0);
	backUpdamageType = DamageType;

	//log("GLOBAL TAKE DAMAGE [" $ name $ "]: damage[" $ damage $ "] by[" $ instigatedBy $ "] type[" $ GetEnum(enum'edamagetype', DamageType) $ "] pill[" $ pilltag $ "] health[" $ health $ "] ex[" $ AmbientDamagePerSeconds $ "/" $ AmbientDamageFromFire $ "] [" $ GetStateName() $ "]");

	// Check to be sure there is a pill .. else, use body pill
	GetApproxPillFromHit(PillTag, DamageType, HitLocation);

	// Gives real damage depending on the hit zone
	ResolveDamage(instigatedBy, damage, PillTag, DamageType);

	// If knocked but not on head
	if (DamageType == DM_Knock && PillTag != P_Head)
	{

		DamageType = DM_None;
	}

	if (instigatedBy != None && instigatedBy.bIsPlayerPawn)
		Level.AddTotals(GST_damageDone, damage);

	//Log(self @ damage @ GetEnum(enum'edamagetype', DamageType) @ health);

	// Spawn flames on burned actor if fire comes from another source
	ManageEffect(momentum, DamageType);

	if (Controller == None)
	{
		return;
	}

	// play damage animations
	if (Health > 0)
	{
	//	log("Pawn alive...TAKING DAMAGE " $ GetStateName() $ " " $ Controller.GetStateName());
		bTran = false;

		if (!Controller.bIsPlayer)
			bTran = EAIController(Controller).bInTransition;

		// animation
		if ((Controller.GetStateName() != 's_alarmswitch') && (Controller.GetStateName() != 's_Groggy') &&
			!bTran && DamageType == DM_None)
			PlayHitE(PillTag, HitLocation, momentum);

		if (DamageType == DM_None)
		{
			if (bInexperienced)
				PlayDamageSound(damageType, Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Bul_Hit', 500.0, AI_HEAR_SCREAM);
			else
				PlayDamageSound(damageType, Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Bul_Hit', 500.0, AI_HEAR_SCREAM);
		}

		// resolve other damage types
		ResolveDamageType(instigatedBy, PillTag, momentum, DamageType);

		if (instigatedBy != Self && Controller != None && (Controller.GetStateName() != 's_alarmswitch'))
		{
			//plog("passing damage to controller.");
			Controller.damageAttitudeTo(instigatedBy, Damage, backUpdamageType, PillTag);
		}
	}
	else if (!bAlreadyDead)
	{


//		log("Pawn !bAlreadyDead...TAKING DAMAGE");
		if (Controller != None)
		{
			Controller.NextState = '';
			Controller.Enemy = instigatedBy;
		}
		if (instigatedBy != None)
			Killer = instigatedBy.Controller;

		DiedE(Killer, PillTag, momentum, (DamageType == DM_Crush) || (Damage > 200), DamageType); // dont choose death if explosion
	}

	if (Health <= 0 || DamageType == DM_Knock)
	{
		ApplyDamageImpulse(DamageType, PillTag, momentum, Hitlocation, Damage > 200);
	}

	//apply facial depending on source of damage
	pctloss = Health;
	pctloss = pctloss / backUpHealth;
	ApplyFacialDamageEmotion(pctloss, DamageType);

}

//------------------------------------------------------------------------
// Description
//		Resolves damage depending on damagetype and hitlocation
//------------------------------------------------------------------------
function ResolveDamage(Pawn instigatedBy, out int Damage, out int PillTag, out EDamageType DamageType)
{
	local bool bInjured, bAvoidHeadShot;
	bInjured = false;
	bAvoidHeadShot = false;

	//Log("Hit damage=" $ Damage $ " of type=" $ GetEnum(enum'edamagetype', DamageType) $ " on pill=" $ PillTag $ " health=" $ health $ " w/ modifier=" $ PillLookupTable[PillTag].DmgMod);
	if (DamageType == DM_None && !bIsPlayerPawn)
	{
		//Apply body armor protection if necessary
		if (bBodyArmor)
			Damage *= 0.70f;

		bAvoidHeadShot =  instigatedBy != None && instigatedBy.bIsNPCPawn && bIsNPCPawn;

		// Forcing headshots when player is the instigator
		if (PillTag == P_HEAD && !bAvoidHeadShot)
		{
			Damage = Max(Damage, InitialHealth);
		}

		Health -= Damage * PillLookupTable[PillTag].DmgMod / 100/*%*/;
		bInjured = true;
	}
	// Check to lose consciousness
	else if ((DamageType == DM_Knock && Health - Damage <= 0)							||	// Knocked and no more health
			 //(DamageType == DM_Stun && (Health-Damage <= 0 || PillTag == P_Head))	||	// Stunned and no more health OR directly on the head
			 ((DamageType == DM_Gas || DamageType == DM_GasStickyCam) && Health - Damage < 20))						// Smoke and mim health reached
	{
		if (bKnockKills)
		{
			Health = 0;
			DamageType = DM_None;
		}
		else
		{
			Damage		= 0;
			PillTag		= P_Head;
			DamageType	= DM_knock;
		}
	}
	else if (DamageType == DM_Electrostatic)
	{
		log("NO DAMAGE!!!");
		Damage = 0;
	}
	// If the NPC is flagged as taking damage from everything, make sure he dies
	//  except from flash grenade (bug 45245 and 45247)
	else if (bKnockKills && (DamageType != DM_Stun))
	{
		Health = 0;
		DamageType = DM_None;
	}
	else
	{
		Health -= Damage;
		bInjured = true;
	}

	// STATS
	// dont Injure when knocked or electrocuted
	if ((DamageType != DM_Knock) && (DamageType != DM_Stun) && (DamageType != DM_Electrocution) && (DamageType != DM_Gas) && (DamageType != DM_GasStickyCam) && bInjured && Health > 0 && !bIsPlayerPawn && instigatedBy != None && instigatedBy.bIsPlayerPawn
		&&  EAIPawn(self).AI != None && EAIPawn(self).AI.Pattern != None)
	{
		if (EAIPawn(self).AI.Pattern.bIsSoldier)
			EPlayerController(instigatedBy.Controller).MISSION.AddStats(STAT_EnemyInjured, self);
		else if (EAIPawn(self).AI.Pattern.bIsCivilian)
			EPlayerController(instigatedBy.Controller).MISSION.AddStats(STAT_CivilianInjured, self);
	}
}

//------------------------------------------------------------------------
// Description
//		Sends Pawn & controller in different state
//------------------------------------------------------------------------
function ResolveDamageType(Pawn InstigatedBy, int PillTag, vector Momentum, EDamageType DamageType)
{
	local int Speed;
//	Log("Global ResolveDamageType" @ PillTag @ Momentum @ DamageType);

	if (DamageType == DM_None)
		return;

	//Who knocked or killed us
	if (InstigatedBy != None)
	{
		KillerActor = InstigatedBy;
		if (bIsNPCPawn && Controller != None && (DamageType == DM_Gas || DamageType == DM_Fire || DamageType == DM_Stun))
		{
			EAIController(Controller).UpdateEnemyLocation(KillerActor, false, true);
		}
	}

	//log("Global ResolveDamageType - KillerActor: " $ KillerActor);

	Speed = VSize(Velocity);
	switch (DamageType)
	{
		case DM_Knock:
			Knocked(InstigatedBy, PillTag, Momentum);
			break;

		case DM_Electrocution:
			BodyFallType = BF_Medium;
			Electrocuted(InstigatedBy);
			break;

		case DM_Gas:
		case DM_GasStickyCam:
			BodyFallType = BF_Medium;
			if (Speed < 0.7f * GetMoveSpeed(MOVE_StandJog) || Health <= 50)
				Stunned(InstigatedBy, 'Gassed');
			break;

		case DM_Fire:
			if (Speed < 0.7f * GetMoveSpeed(MOVE_StandJog) || Health <= 70)
				Stunned(InstigatedBy, 'Burned');
			break;

		case DM_Stun:
			Stunned(InstigatedBy, 'Stunned');
			break;
	}
}

//------------------------------------------------------------------------
// Description
//		Play Damage depending on hit bone
//		Redefined in EAIPawn for special NPC handling.
//------------------------------------------------------------------------
function PlayHitE(int PillTag, Vector HitLocation, Vector Momentum)
{
	local Name		AnimName;
	local Vector	PawnXAxis, HitDir;
	local bool		bFront;

	if (bDontPlayDamageAnim || Velocity != vect(0, 0, 0) || Acceleration != vect(0, 0, 0))
		return;

	// we're in root motion -- don't play animation
	if (!bCollides)
	{
		//plog("PlayHitE returning -- bCollides is false");
		return;
	}


	//Log("hit on bone" @ PillTag);
	Switch (PillTag)
	{
		case P_Head:
			if (bFront)
			{
				//log("front head");
				AnimName = ADamageHeadShotForward;
			}
			else
			{
				//log("back head");
				AnimName = ADamageHeadShotForward;//ADamageHeadShotBack;
			}
			break;

		case P_LUpperArm:
		case P_LForeArm:
			//log("left arm");
			AnimName = ADamageArmLeft;
			break;

		case P_LHand:
			AnimName = AHurtHandLeft;
			break;

		case P_RUpperArm:
		case P_RForeArm:
			//log("right arm");
			AnimName = ADamageArmRight;
			break;

		case P_RHand:
			AnimName = AHurtHandRight;
			break;

		case P_LBody:
		case P_LChest:
			//log("left body");
			AnimName = ADamageChestLeft;
			break;

		case P_RBody:
		case P_RChest:
			//log("right body");
			AnimName = ADamageChestRight;
			break;

		case P_LThigh:
		case P_LCalf:
			//log("left leg");
			AnimName = ADamageLegLeft;
			break;

		case P_LFoot:
			AnimName = AHurtFootLeft;
			break;

		case P_RThigh:
		case P_RCalf:
			//log("right leg");
			AnimName = ADamageLegRight;
			break;

		case P_RFoot:
			AnimName = AHurtFootRight;
			break;
	}

	//Log(self $ " Playhit animation " $ AnimName);
	if (bInTransition)
		PlayAnimOnly(AnimName, , 0.30);
	else
		PlayAnimOnly(AnimName, , 0.10);
	//BlendAnimOverCurrent(AnimName, 0.7, UpperBodyBoneName, , 0.2);
}

function AddNeutralizeStat(Pawn InstigatedBy)
{
	if (InstigatedBy != None && InstigatedBy.bIsPlayerPawn)
	{
		if (EAIPawn(self).AI.Pattern.bIsSoldier)
		{
			EPlayerController(instigatedBy.Controller).MISSION.AddStats(STAT_EnemyKnocked, self);


		}
		else if (EAIPawn(self).AI.Pattern.bIsCivilian)
			EPlayerController(instigatedBy.Controller).MISSION.AddStats(STAT_CivilianKnocked, self);
	}
}

// Joshua - Release the interaction before the pawn leaves it, since PawnDied
// runs before s_Dead. Otherwise, EndState calls PostInteract, which can
// interrupt the GotoState that called EndState.
//
// Fixes a bug where a player knocked out while using a keypad could
// continue walking around as a ghost.
function ReleasePlayerInteraction()
{
	if (bIsPlayerPawn && Controller != None && Controller.Interaction != None)
	{
		Controller.Interaction.PostInteract(Controller);
		Controller.Interaction = None;
	}
}

//------------------------------------------------------------------------
// Description
//		Same as Died, but for unconscious
//------------------------------------------------------------------------
function Knocked(Pawn InstigatedBy, int PillTag, vector momentum)
{
	KnockedBy = InstigatedBy.Controller;

	StopAllSoundsActor(true);

	AddNeutralizeStat(InstigatedBy);

	if (GetStateName() != 's_Grabbed')
		InstigatedBy.MakeNoise(KnockedGaspRadius, AI_HEAR_WHISPER, Location, self);

	// Joshua - Leave the interaction first
	ReleasePlayerInteraction();

	if (Controller != None)
		Controller.GotoState('s_Unconscious');
	GotoState('s_Unconscious');
}

//------------------------------------------------------------------------
// Description
//		Same as Died, but for electrification
//------------------------------------------------------------------------
function Electrocuted(Pawn InstigatedBy)
{
	if (!Controller.bIsPlayer)
	{
		InstigatedBy.MakeNoise(ElectrocutedGaspRadius, AI_HEAR_WHISPER, Location, self);
	}

	if (Self.bIsPlayerPawn && !eGame.b_friendlyFire && instigatedBy != None && instigatedBy.bIsPlayerPawn && (instigatedBy != self))
	{
		log("Friendly fire OFF, disable Electrocution");
		return;
	}

	AddNeutralizeStat(InstigatedBy);

	bWantsElec = ((Controller != None) && !Controller.ShouldChooseDeathAnim(true)) || bIsPlayerPawn || bIsOtomo;

	// Joshua - Leave the interaction first
	ReleasePlayerInteraction();

	// Player getting electrocuted
	if (Controller != None && bIsPlayerPawn)
		EPlayerController(Controller).ProcessPawnLostIt();

	if (Controller != None)
		Controller.GotoState('s_Unconscious');
	GotoState('s_Electrocuted');
}

//------------------------------------------------------------------------
// Description
//		Same as Died, but for stunned
//------------------------------------------------------------------------
function Stunned(Pawn InstigatedBy, name Label)
{
	AddNeutralizeStat(InstigatedBy);
	//log(self @ "######################## EPawn Stunned function " @ Label);
	//If the NPC is sitting on a chair or laying down on a bed, stand up before going in stunned state
	if (bIsNPCPawn && Controller != None &&
		(Label == 'Stunned' && (EAIController(Controller).bChairMode || EAIController(Controller).bBedMode || EAIController(Controller).bOnLadder)) ||
		(Label == 'Gassed' && EAIController(Controller).bOnLadder))
	{
		log(" No Stunned because NPC in chair or bed or ladder (or Gassed and in ladder), need to stand up before!!! ");
		bIsStunned = true;
	}
	else
	{
		if (Label == 'Gassed')
			bCanUseGasAnim = Controller.CanPlayGasAnim();//Must make this call here before controller changes state.
		GotoState('s_Stunned', Label);
	}
}

//---------------------------------------[ Alain Turcotte @ 18 Jul 2001 ]-
// Prototype		Died
//
// Description		Shortcut to controller change state
//------------------------------------------------------------------------
function DiedE(Controller Killer, int PillTag, vector momentum, bool bDontChooseDeath, EDamageType DamageType)
{
	local bool bWantsDeathAnim;
	// used to check bDeleteMe flag, but we're not destroying pawns right now
	// used to make sure health was below 0
	// used to inform all other controllers of death
	// used to inform GameInfo of event
	// used to drop inventory

	// Change mesh for dude on fire before death anim
	//if (!Controller.bIsPlayer && IsBodyEffected())
	//	Do change SKINS

	//log(self @ "DiedE" @ Killer);

	/* big multiplayer hack */
	if (Controller(Owner).bIsPlayer && Level.bMultiplayerMap)
	{
		log("EPawn.DiedE() Player killed, multiplayer exception " $ bKeepNPCAlive);
		// don't collect any stats
		if (bKeepNPCAlive)
			GotoState('s_Unconscious');
		else
			GotoState('s_Dying');

		return;
	}

	StopAllSoundsActor(true);

	if (!Controller.bIsPlayer)
	{
		if (bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Dy_Lon', SLOT_SFX);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Dy_Lon', SLOT_SFX);
	}

	// send trigger event on death ..
	if (Killer != None)
	{
		KillerActor = Killer.Pawn;

		// add body to ChangedActorsList
		if (Killer.bIsPlayer)
		{
			if (!bIsPlayerPawn && EAIPawn(self).AI != None)
			{
				// STATS
				if (EAIPawn(self).AI.Pattern == None || EAIPawn(self).AI.Pattern.bIsSoldier)
					EPlayerController(Killer).MISSION.AddStats(STAT_EnemyKilled, self);
				else if (EAIPawn(self).AI.Pattern != None && EAIPawn(self).AI.Pattern.bIsCivilian)
				{

					EPlayerController(Killer).MISSION.AddStats(STAT_CivilianKilled, self);
				}
			}

			bKilledByPlayer = true;
			if (!bIsPlayerPawn && EAIPawn(self).AI.Pattern != None && EAIPawn(self).AI.Pattern.bIsDrone == false)
				KillerActor.MakeNoise(DyingGaspRadius, AI_HEAR_WHISPER, Location, self);
		}
		// If Npc killed the player
		else if (Controller.bIsPlayer)
			EAIController(Killer).NotifyKilledPlayer(self);

		TriggerEvent(Event, self, Killer.Pawn);
	}
	else
		TriggerEvent(Event, self, None);

	//bKeepNPCAlive = true;

	// Don't call this on Controller cause he already calls it on himself in PawnDied
	if (Controller != None && !Controller.bIsPlayer)
	{
		bWantsDeathAnim = Controller.ShouldChooseDeathAnim();
		//Log("EPawn Died -- Controller.GotoState('s_Dead');" @ self @ Controller);

		if (bKeepNPCAlive)
			Controller.GotoState('s_Unconscious');
		else
			Controller.GotoState('s_Dead');
	}

	if (AInertTrans == '' &&
		!bDontChooseDeath &&
		bWantsDeathAnim)
	{
		ChooseDeath(PillTag, momentum, DamageType); // will set AInertTrans and InertDest

		if ((WeaponHandedness == 0) && (!bIsPlayerPawn))
		{
			bPlayPreDeathAnim = true;
			PlayHitE(PillTag, vect(0, 0, 0), Momentum);
		}
	}

	if (bKeepNPCAlive)
		GotoState('s_Unconscious');
	else
		GotoState('s_Dying');
}

//************************************************************************
//************************************************************************
//*********														   *******
//********			        AI SPECIFIC ANIMS ?                     ******
//*********														   *******
//************************************************************************
//************************************************************************


//---------------------------------------[Frederic Blais - 20 Nov 2001]-----
//
// Description
//		Choose appropriate transition animation for an NPC throwing a grenade.
//
//------------------------------------------------------------------------

function PlayThrowGrenade(vector ThrowVelocity)
{
	// TODO : choose animation based on ThrowVelocity -- for now just using overhand toss

	// no tweening -- item selection has us ready to go..
	Transition_Standard(AThrowGrenade, 0.0f, true);

	GotoState('s_Transition');
}

//---------------------------------------[Frederic Blais - 24 Oct 2001]-----
//
// CoverPeek*
//
// Description
//		EAIController interface for managing NPC cover peek animations.
//
//------------------------------------------------------------------------

function CoverPeekLeft()
{
}
function CoverPeekRight()
{
}
function CoverPeekUp()
{
}
function CoverPeekEnd()
{
}



//----------------------------------------[Frederic Blais - 6 Mar 2002]-----
//
// Description
//		Called when shot narrowly misses Pawn (e.g. hat shot off of our head)
//		Forward event to EAIController in EAIPawn
//
//------------------------------------------------------------------------

function NotifyShotJustMissed(Pawn Instigator)
{
}


//************************************************************************
//************************************************************************
//*********														   *******
//********			        GE SPECIFIC ZONES                       ******
//*********														   *******
//************************************************************************
//************************************************************************

function ResetZones()
{
	if (bIsCrouched)
	{
		m_CurrentArmsZone = m_CrouchedArmsZone;
		m_CurrentArmsRadius = m_CrouchedArmsRadius;
		m_CurrentFeetZone = m_CrouchedFeetZone;
		m_CurrentFeetRadius = m_CrouchedFeetRadius;
	}
	else
	{
		m_CurrentArmsZone = m_NormalArmsZone;
		m_CurrentArmsRadius = m_NormalArmsRadius;
		m_CurrentFeetZone = m_NormalFeetZone;
		m_CurrentFeetRadius = m_NormalFeetRadius;
	}
}

function SetCrouchedZones()
{
	m_CurrentArmsZone = m_CrouchedArmsZone;
	m_CurrentArmsRadius = m_CrouchedArmsRadius;
	m_CurrentFeetZone = m_CrouchedFeetZone;
	m_CurrentFeetRadius = m_CrouchedFeetRadius;
}

function SetNormalZones()
{
	m_CurrentArmsZone = m_NormalArmsZone;
	m_CurrentArmsRadius = m_NormalArmsRadius;
	m_CurrentFeetZone = m_NormalFeetZone;
	m_CurrentFeetRadius = m_NormalFeetRadius;
}

function SetLedgeGrabZones()
{
	m_CurrentArmsZone = m_LedgeGrabArmsZone;
	m_CurrentArmsRadius = m_LedgeGrabArmsRadius;
}

function SetHandOverHandZones()
{
	m_CurrentArmsZone = m_HandOverHandArmsZone;
	m_CurrentArmsRadius = m_HandOverHandArmsRadius;
}

function SetNarrowLadderZones()
{
	m_CurrentArmsZone = m_NarrowLadderArmsZone;
	m_CurrentArmsRadius = m_NarrowLadderArmsRadius;
}

function SetPipeZones()
{
	m_CurrentArmsZone = m_PipeArmsZone;
	m_CurrentArmsRadius = m_PipeArmsRadius;
}

function SetZipLineZones()
{
	m_CurrentArmsZone = m_ZipLineArmsZone;
	m_CurrentArmsRadius = m_ZipLineArmsRadius;
}

function SetFenceZones()
{
	m_CurrentArmsZone = m_FenceArmsZone;
	m_CurrentArmsRadius = m_FenceArmsRadius;
}

event PlayCommBarks(int iType)
{
	if (!Level.bMultiplayerMap)
	{
		if (iType == 1)
			PlaySound(Sound'SCX_Barks_Sam.Play_random_Sam_Com_IntFight', SLOT_Barks);
		else if (iType == 2)
			PlaySound(Sound'SCX_Barks_Sam.Play_random_Sam_Com_IntSearch', SLOT_Barks);
		else if (iType == 3)
			AddSoundRequest(Sound'SCX_Barks_Sam.Play_random_Sam_Com_StartSearch', SLOT_Barks, 0.30f);
		else if (iType == 4)
			AddSoundRequest(Sound'SCX_Barks_Sam.Play_random_Sam_Com_StartFight', SLOT_Barks, 0.30f);
	}
}

//
//
// NPC WEAPON / ITEM SELECTION
// Note that weapon is always effectively "selected" for an EAIPawn.
// Also, the WeaponStance variable is used to tell us what type of weapon we have available --
// it does not necessarily correspond with our actual stance, as NPC's in default alertness
// will have their weapons at their sides when the game begins.
//
// This code allows the switching of weapons from their "away" and "equipped" locations.
// If an s_Transition's STransitionInfo specifies a WeaponAwayBone, AttachWeaponToHand will be called at the transition animation's Notify.
//
//


//---------------------------------------[Frederic Blais - 30 Apr 2002]-----
//
// Description
//		Wrapper for adding Transition that will select our current weapon.
//
//------------------------------------------------------------------------

event Transition_WeaponSelect()
{
	// set WeaponStance so any subsequent animations chosen are from the appropriate set ..
	WeaponStance = WeaponHandedness;

	if (WeaponStance > 0)
	{
		//AddTransition('s_Waiting', , , , 0.2f, , true, TRANN_WeaponSelect);
		plog("			Transition_WeaponSelect.");
	}
}

//---------------------------------------[Frederic Blais - 30 Apr 2002]-----
//
// Description
//		Wrapper for adding Transition that will de-select our current weapon.
//
//------------------------------------------------------------------------

event Transition_WeaponAway()
{
	// if a weapon is in our hands, add the corresponding transition
	if (WeaponStance > 0)
	{
		plog("			Transition_WeaponAway.");

		//be sure the loop sound is not playing
		if (HandItem != none && HandItem == CurrentWeapon)
		{
			//CurrentWeapon.StopLoopSound();
		}

		//AddTransition('s_Waiting', , , , 0.2f, , true, TRANN_WeaponAway);
	}
}


//----------------------------------------[Frederic Blais - 2 May 2002]-----
//
// Description
//		Item selection goes through same process as weapon selection,
//		except PendingItem is set so transition code knows to select item, not weapon.
//
//------------------------------------------------------------------------
event Transition_ItemSelect(EInventoryItem NewItem)
{
	PendingItem = NewItem;
	plog("			Transition_ItemSelect.");
	//AddTransition('s_Waiting', , , , 0.2f, , true, TRANN_ItemSelect);
}

//----------------------------------------[Frederic Blais - 2 May 2002]-----
//
// Description
//		Called when playing a transition with a NotifyType specified.
//		Attach / Detach weapon or item depending on NotifyType.
//
//------------------------------------------------------------------------

event AI_AttachNotify()
{
	/*if (TransitionQueue.Length == 0)
	{
		log("WARNING : AI_AttachNotify called outside s_Transition?");
		AttachWeaponToHand();
	}
	else
	{
		// if we're playing the animation backwards, call AttachWeaponAway
		switch (TransitionQueue[0].NotifyType)
		{
			case TRANN_WeaponSelect:
				AttachWeaponToHand();
				break;

			case TRANN_WeaponAway:
				AttachWeaponAway();
				break;

			case TRANN_ItemSelect:
				AttachItemToHand();
				break;
		}

		// reset transition notify type so s_Transition.EndState() will not call us agaiin.
		TransitionQueue[0].NotifyType = TRANN_None;
	}*/
}


//---------------------------------------[Frederic Blais - 30 Apr 2002]-----
//
// Description
//		Attachs weapon to "Away" bone location.
//
//		Re-define in sub-classes for special cases.
//
//------------------------------------------------------------------------

function AttachWeaponAway()
{
	// Equip whatever we have in hand -- we are only looking for weapons in this function
	if (CurrentWeapon != None)
	{
		plog("		Pre AttachWeaponAway -- CurrentWeapon  " $ CurrentWeapon $ "  HandItem  " $ HandItem $ "  PendingItem  " $ PendingItem $  "  WeaponStance " $ WeaponStance);

		if (WeaponHandedness == 1)
		{
			FullInventory.UnEquipItem(FullInventory.GetSelectedItem());
			AttachToBone(CurrentWeapon, 'OneHandAwayBone', -1, 0);
			CurrentWeapon.SetRelativeRotation(rot(0, 0, 0));
		}
		else if (WeaponHandedness == 2)
		{
			FullInventory.UnEquipItem(FullInventory.GetSelectedItem());
			AttachToBone(CurrentWeapon, 'TwoHandAwayBone', -1, 0);
			CurrentWeapon.SetRelativeRotation(rot(-2000, -1000, 0));
		}

		CurrentWeapon.bHidden = false;	// make sure unequipping item doesn't hide it
		WeaponStance = 0;

		plog("		Post AttachWeaponAway -- CurrentWeapon  " $ CurrentWeapon $ "  HandItem  " $ HandItem $ "  PendingItem  " $ PendingItem $  "  WeaponStance " $ WeaponStance);
	}
}

//---------------------------------------[Frederic Blais - 30 Apr 2002]-----
//
// Description
//		Equips weapon by attaching it to WeaponBone.
//
//------------------------------------------------------------------------

event AttachWeaponToHand(optional bool bAttachAwayBone)
{
	local name AttachBone;
	local EInventoryItem	Item;
	// Equip Current Weapon by placing it in hand
	if (CurrentWeapon != None)
	{
		//log("		AttachWeaponToHand -- CurrentWeapon  " $ CurrentWeapon $ "  HandItem  " $ HandItem $ "  PendingItem  " $ PendingItem $  "  WeaponStance " $ WeaponStance);

		if (!bAttachAwayBone)
		{
			HandItem = CurrentWeapon;
			FullInventory.SetSelectedItem(CurrentWeapon);

			//Fixed case where we pull out one hand gun out and 2 handed gun disappears.
			Item = FullInventory.GetItemByClass('ETwoHandedWeapon');
			if (Item != None)
				Item.bHidden = false;
		}

		WeaponStance = WeaponHandedness;

		if (WeaponStance == 1)
		{
			WeaponBone = 'OneHandWeaponBone';

			if (bAttachAwayBone)
				AttachBone = 'OneHandAwayBone';
			else
				AttachBone = WeaponBone;
		}
		else
		{
			WeaponBone = 'WeaponBone';
			AttachBone = WeaponBone;
		}

		AttachToBone(CurrentWeapon, AttachBone, -1, 0);
		CurrentWeapon.SetRelativeLocation(vect(0, 0, 0));
		CurrentWeapon.SetRelativeRotation(rot(0, 0, 0));
		if (!(bAttachAwayBone && !bHasHolster))
			CurrentWeapon.bHidden = false;

		// update animation set now that weapon handedness has changed
		SwitchAnims();

		//log("		Post AttachWeaponToHand -- CurrentWeapon  " $ CurrentWeapon $ "  HandItem  " $ HandItem $ "  PendingItem  " $ PendingItem $  "  WeaponStance " $ WeaponStance);
	}
}


//----------------------------------------[Frederic Blais - 2 May 2002]-----
//
// Description
//		Attach PendingItem to our hand and set as selected item.
//
//------------------------------------------------------------------------

function AttachItemToHand()
{
	// select item if PendingItem not null.
	if (PendingItem != none)
	{
		plog("		Pre AttachItemToHand -- CurrentWeapon  " $ CurrentWeapon $ "  HandItem  " $ HandItem $ "  PendingItem  " $ PendingItem $  "  WeaponStance " $ WeaponStance);

		FullInventory.SetSelectedItem(PendingItem);

		// Remove previous attachment and replace with GameplayObj
		HandItem = PendingItem;

		AttachToBone(PendingItem, 'WeaponBone', -1, 0);
		PendingItem.SetRelativeLocation(Vect(0, 0, 0));

		PendingItem = none;

		SwitchAnims();

		plog("		Post AttachItemToHand -- CurrentWeapon  " $ CurrentWeapon $ "  HandItem  " $ HandItem $ "  PendingItem  " $ PendingItem $  "  WeaponStance " $ WeaponStance);
	}
}

function DropAllItems(optional bool bAccessoriesOnly)
{
	local int i;
	local EGameplayObject go;

	for (i = 0; i < Accessories.Length; i++)
	{
		go = Accessories[i].AccGo;
		if (go == None)
			continue;
		go.TakeHit();
		Accessories[i].AccGo = None;
	}

	if (!bAccessoriesOnly)
	{
		if (HandItem != None)
		{
			DropItem(HandItem);
			FullInventory.RemoveItem(EInventoryItem(HandItem), , true);
			HandItem.GotoState('s_Dying');
			HandItem = None;
			CurrentWeapon = None;
		}

		DropDummyAttachItems();
		DropAttachedItems(true);
	}
}

//----------------------------------------[Frederic Blais - 1 May 2002]-----
//
// Description
//		Return the appropriate Weapon Selection animation for this NPC.
//
//------------------------------------------------------------------------

function name GetWeaponSelectAnim()
{
	return '';
}

//----------------------------------------[Frederic Blais - 2 May 2002]-----
//
// Description
//		Return current appropriate item selection animation.
//
//------------------------------------------------------------------------

function name GetItemSelectAnim();


//************************************************************************
//************************************************************************
//*********														   *******
//********			              STATES                            ******
//*********														   *******
//************************************************************************
//************************************************************************

// ----------------------------------------------------------------------
// state DefaultState
// ----------------------------------------------------------------------
auto state DefaultState
{
	/*function BeginState()
	{
		if (bIsNPCPawn)
			GotoState('s_UsingMachinery');
	}*/
}
/*
state s_UsingMachinery
{
	function NotifyAction()
	{
		//AttachToBone(Machine, 'LMG', -1, 0);
		//Machine.SetRelativeLocation(Vect(0, 0, 0));
		//Machine.SetRelativeRotation(Rot(0, 0, 0));
	}

begin:
	NotifyAction();
	PlayAnimOnly('LMGStAlBg0', , 0.1);
	FinishAnim();

	LoopAnim('LMGStAlNtMd0', , , BASEMOVEMENTCHANNEL);
	LoopAnim('LMGStAlNtMd0', , , TURNLEFTCHANNEL);
	LoopAnim('LMGStAlNtMd0', , , TURNRIGHTCHANNEL);
}
*/
// ----------------------------------------------------------------------
// state s_Falling -- NPC ONLY
// ----------------------------------------------------------------------

function Fall()
{
	//log("FALL -- goto s_Falling ---------------------------");
	GotoState('s_Falling');
}

function FindFallSpot()
{
	if (FastPointCheck(ToWorld(vect(0, 72, 0)), GetExtent(), ETT_AsNPC, true))
		Move(ToWorldDir(vect(0, 72, 0)));
	else if (FastPointCheck(ToWorld(vect(0, -72, 0)), GetExtent(), ETT_AsNPC, true))
		Move(ToWorldDir(vect(0, -72, 0)));
	else if (FastPointCheck(ToWorld(vect(-72, 0, 0)), GetExtent(), ETT_AsNPC, true))
		Move(ToWorldDir(vect(-72, 0, 0)));
	else if (FastPointCheck(ToWorld(vect(72, 0, 0)), GetExtent(), ETT_AsNPC, true))
		Move(ToWorldDir(vect(72, 0, 0)));
}

state s_Falling
{
	Ignores /*PlayBlend, */UpdateAnimationSet, PlayWaitingBlend;

	function BeginState()
	{
		PlayAnim(AFall, , 0.2);
		setPhysics(PHYS_Falling);
	}

	function Landed(vector HitNormal)
	{
		//log("S_FALLING ---- LANDED??");
		setPhysics(BasicPhysics);
		GotoState('DefaultState');
	}

}

//
//
//	s_Waiting -- we have come to a complete stop if we are in this state
//
//

state s_Waiting
{
	// this means it's time to exit ...
	/*function PlayBlend(SAnimBlend anims, Rotator lookDir, vector moveDir, float minForwardRatio, float TweenTim, optional bool noloop)
	{
		// play Wait to Move transition if it exists ..
		if (AWaitOut != '')
		{
			AddTransition('DefaultState', AWaitOut, , 0.45f, 0.3f, , true);
			GotoState('s_Transition');
		}
	    else
	    {
		    // tweening to wait anims
		    AddTransition('DefaultState', AWait, , 0.275f, 0.3f, , true);
            GotoState('s_Transition');
	    }

	}*/

	//---------------------------------------[Frederic Blais - 17 Dec 2001]-----
	//
	// Description
	//		s_Waiting version of PlayWaitingBlend assumes we have already come to a full stop.
	//
	// Input
	//		ForwardDirection : The direction our legs should be facing
	//		FocusDirection :   Direction we should be looking at right now (body/head).
	//		YawDiff : Any difference here indicates a turn might be necessary.
	//
	//------------------------------------------------------------------------

	event PlayWaitingBlend(vector ForwardDirection, vector FocusDirection, float YawDiff, float TweenTime)
	{

	}
}



// ----------------------------------------------------------------------
// state s_LadderClimbing
//		should only be initiated when pawn is already in exact place to start
// ----------------------------------------------------------------------

function ClimbLadder(bool bClimbingUp)
{
	if (bClimbingUp)
	{
		// set up root motion transition -- no rotation

		LockRootTrack(1);

		Transition_RootMotion('s_LadderClimbing', ANLInBottom, ANLWaitRight);

		GotoState('s_Transition');
	}
}

state s_LadderClimbing
{
	function BeginState()
	{
		m_currentHand = CHRIGHT;
		SetPhysics(PHYS_Linear);
	}

	function ClimbLadder(bool bClimbingUp)
	{
		if (bClimbingUp)
		{

		}

		PlayNarrowLadderWait(0.0f);
	}
}



// ----------------------------------------------------------------------
// state s_Transition
//		Plays ATransition and waits for it to finish before returning
//		to Default State.
//
//		Make sure you ignore any necessary incoming event calls!!!!!!
// ----------------------------------------------------------------------

function AddTransition(name TargetState, optional name TransitionAnim, optional name TargetAnimation, optional float Time, optional float TweenTime, optional bool bRootMotion, optional bool bAllowRotation, optional ETransitionNotifyType NotifyType, optional bool bBackwards)
{
	local int i;

	TransitionQueue.Length = TransitionQueue.Length + 1;

	TransitionQueue[TransitionQueue.Length - 1].TransitionState				= TargetState;
	TransitionQueue[TransitionQueue.Length - 1].ATransition					= TransitionAnim;
	TransitionQueue[TransitionQueue.Length - 1].ATransitionTarget				= TargetAnimation;
	TransitionQueue[TransitionQueue.Length - 1].TransitionTime				= Time;
	TransitionQueue[TransitionQueue.Length - 1].TransitionTween				= TweenTime;
	TransitionQueue[TransitionQueue.Length - 1].bRootMotionTransition			= bRootMotion;
	TransitionQueue[TransitionQueue.Length - 1].bTransitionWithRotation		= bAllowRotation;
	TransitionQueue[TransitionQueue.Length - 1].NotifyType					= NotifyType;
	TransitionQueue[TransitionQueue.Length - 1].bBackwards					= bBackwards;

/*
	for (i = 0; i < TransitionQueue.Length; i++)
		plog("TransitionQueue[ " $ i $ "] ==> "
			@ TransitionQueue[i].TransitionState
			@ TransitionQueue[i].ATransition
			@ TransitionQueue[i].ATransitionTarget
			@ TransitionQueue[i].TransitionTime
			@ TransitionQueue[i].TransitionTween
			@ TransitionQueue[i].bRootMotionTransition
			@ TransitionQueue[i].bTransitionWithRotation
			@ TransitionQueue[i].NotifyType
			@ TransitionQueue[i].bBackwards
			);
*/
}




//----------------------------------------[Frederic Blais - 1 May 2002]-----
//
// Description
//		Adds standard root motion type transition --
//		Root motion transitions must enable root motion, disable turning,
//		specify a target animation, and not tween.
//
//------------------------------------------------------------------------

function Transition_RootMotion(name TargetState, name TransitionAnim, name TargetAnim)
{
	plog("Transition RootMotion : " $ TargetState @ TransitionAnim @ TargetAnim);
	//AddTransition(TargetState, TransitionAnim, TargetAnim, , , true, false);
}


//----------------------------------------[Frederic Blais - 1 May 2002]-----
//
// Description
//		No Frills, "Standard" type transition used for most MoveFlag transitions.
//
//------------------------------------------------------------------------

function Transition_Standard(name TransitionAnim, float TweenTime, bool bAllowRotation, optional bool bBackwards)
{
	plog("Transition Standard : " $ TransitionAnim @ TweenTime @ bAllowRotation @ bBackwards);
	//AddTransition('s_Waiting', TransitionAnim, , , TweenTime, , bAllowRotation, , bBackwards);
}



state s_Transition
{
	Ignores PlayThrowGrenade, UpdateAnimationSet/*, PlayBlend*/,		// must ignore function calls that can cause another s_Transition
		CoverPeekLeft, CoverPeekRight, CoverPeekUp, CoverPeekEnd;

	function BeginState()
	{
		local float AnimTime;

		//TmpDamage = 0;

		if (TransitionQueue.Length == 0)
		{
			log("WARNING:  s_Transition : transition queue is empty.");
			GotoState('DefaultState');
			return;
		}

		// if TransitionNotify type specified, use that to get animation

		switch (TransitionQueue[0].NotifyType)
		{
			case TRANN_WeaponSelect:
			case TRANN_WeaponAway:
				TransitionQueue[0].ATransition = GetWeaponSelectAnim();
				break;

			case TRANN_ItemSelect:
				TransitionQueue[0].ATransition = GetItemSelectAnim();
				break;
		}

		// make sure selected animation is valid

		AnimTime = GetAnimTime(TransitionQueue[0].ATransition);

		if (TransitionQueue[0].ATransition == '' || AnimTime == 0.0f)
		{
			log("WARNING:  s_Transition : invalid transition anim specified.");
			GotoState(TransitionQueue[0].TransitionState);
			bInTransition = false;

			return;
		}

		// everything should be set here ..

		plog("-------- BEGIN STATE ATransition : " $ TransitionQueue[0].ATransition $ "   ATransitionTarget : " $ TransitionQueue[0].ATransitionTarget);

		if (TransitionQueue[0].TransitionTime > 0.0f)
			SetTimer(TransitionQueue[0].TransitionTime, false);
		else
		{
			//keep it safe
			if (AnimTime != 0.0f)
				SetTimer(AnimTime + 0.05f, false);
		}

		bInTransition = true;

		// root motion -- play anim before setting physics
		if (TransitionQueue[0].bRootMotionTransition)
		{
			// don't PlayAnimOnly as we might want to blend over the root motion
			bCollides = false;
			PlayAnim(TransitionQueue[0].ATransition, 1.0f, 0.0f, 0);
			SetPhysics(PHYS_RootMotion);
		}

		// phys_walking - no movement during transition
		else
		{
			// PlayAnimOnly because we must make sure to stop any active movement channels
			Acceleration = vect(0, 0, 0);

			// Weapon Away Transitions are weapon select animations played backwards
			if (TransitionQueue[0].NotifyType == TRANN_WeaponAway || TransitionQueue[0].bBackwards)
				PlayAnimOnly(TransitionQueue[0].ATransition, , TransitionQueue[0].TransitionTween, true);
			else
				PlayAnimOnly(TransitionQueue[0].ATransition, , TransitionQueue[0].TransitionTween);
		}
	}



	// TODO : We don't want to call everything in here if we EndState improperly (before transition finishes)
	// e.g., when shot, we don't want to call LoopAnimOnly(), but I'm not sure about the rest of the calls.
	// we might want to interrupt being shot with a transposition of the current animation in non-root motion form

	function EndState()
	{
		plog("-------- END STATE - ATransition : " $ TransitionQueue[0].ATransition);

		bInTransition = false;


		if (TransitionQueue.Length > 0)
		{
			// call AttachNotify if event has not completed the attachment
			if (TransitionQueue[0].NotifyType > TRANN_None)
			{
				plog("Forcing AttachNotify call...");
				AI_AttachNotify();
			}

			TransitionQueue.Remove(0, 1);		// pop this transition off the queue
		}
	}

	function TransitionEnd()
	{
		SetTimer(0, false);

		if (TransitionQueue[0].bRootMotionTransition)
		{
			// teleport based on difference between initial root offset and current root offset

			if (TransitionQueue[0].ATransitionTarget != '')
			{
				// get the offset between current anim and anim we're switching to
				ExitRootMotion(TransitionQueue[0].ATransitionTarget);
				bCollides = true;
			}
		}

		// inform controller
		Controller.TransitionEnd();

		/*if (Health - TmpDamage <= 0)
		{
			if (Controller != None)
			{
				Controller.NextState = '';
				DiedE(none, 1, vect(0, 0, 0));

			}

			return;
		}*/

		//check the stack
		if (TransitionQueue.Length > 1)
		{
			if (TransitionQueue.Length > 0)
			{
				// call AttachNotify if event has not completed the attachment
				if (TransitionQueue[0].NotifyType > TRANN_None)
				{
					plog("Forcing AttachNotify call...");
					AI_AttachNotify();
				}
			}

			TransitionQueue.Remove(0, 1);		// pop this transition off the queue
			BeginState();
		}
		else
		{
			GotoState(TransitionQueue[0].TransitionState);
		}
	}

	function bool PlayAnimNoMovement(name Sequence, optional float Rate, optional float TweenTime, optional bool bBackward)
	{
		return false;		// can not play another anim while in transition
	}

	// allow turning only in specified transitions
	event PlayWaitingBlend(vector ForwardDirection, vector FocusDirection, float YawDiff, float TweenTime)
	{
		if (TransitionQueue[0].bTransitionWithRotation /* was always 0 anyway!!! && Abs(YawDiff) > MinTurnThreshold*/)
		{
			if (Physics != PHYS_RootMotion)
				RotateTowardsRotator(Rotator(ForwardDirection), Controller.GetTurnSpeed());
		}
	}

	// s_Transition must end when Transition Anim finishes.  AIController must send us the AnimEnd event
	event AnimEnd(int Channel)
	{
		if (Channel == 0)
		{
			//log("ANIMEND -- comparing CurrentAnimSeq : " $ CurrentAnimSeq $ "   with ATransition : " $ ATransition);
			plog("ANIMEND called before TransitionEnd --------- Pawn: " $ Self);

			if (GetAnimName() == TransitionQueue[0].ATransition)
				TransitionEnd();
		}
	}

	// s_Transition can end when timer expires IFF TransitionTime is specified
	function Timer()
	{
		TransitionEnd();
	}

	// damage will make us abort the transition
	function TakeDamage(int Damage, Pawn InstigatedBy, vector HitLocation, vector HitNormal, vector momentum, EDamageType DamageType, OPTIONAL int pillTag)
	{
		// todo : is there a better way to abort a root motion transition??

		// don't play animations or go back to default state if in root motion animation
		if (TransitionQueue.Length > 0)
		{
			if (TransitionQueue[0].bRootMotionTransition)
			{
				DamageType = DM_None;
				if (VSize(Hitlocation) != 0)
				{
					if (bInexperienced)
						PlayDamageSound(DamageType, Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Bul_Hit', 0.0f, AI_HEAR_SCREAM);
					else
						PlayDamageSound(DamageType, Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Bul_Hit', 0.0f, AI_HEAR_SCREAM);
				}

				// Check to be sure there is a pill .. else, use body pill
				GetApproxPillFromHit(PillTag, DamageType, HitLocation);

				return;
			}
		}

		global.TakeDamage(Damage, InstigatedBy, HitLocation, HitNormal, momentum, DamageType, pillTag);

		// only change states if we're still alive and the TakeDamage call did not change states for us.
		if (Health > 0 && GetStateName() == 's_Transition')
			GotoState('DefaultState');
	}

}


// ----------------------------------------------------------------------
// state s_Stunned - not unconscious, but incapacitated
// ----------------------------------------------------------------------
state s_Stunned
{
	Ignores Trigger, Bump, HitWall, PhysicsVolumeChange, Falling, PlayHitE, UpdateAnimationSet, Stunned;

	function BeginState()
	{
		bFacialAnimation = false;
		bEyeAnimation = false;
		bInTransition = true;
		BodyFallType = BF_Loud;
		DropAttachedItems(true);

		// Make sure Timer is 0
		SetTimer(0, false);

		// Make sure movement is none
		GroundSpeed = 0;
		Velocity = vect(0, 0, 0);

		m_pDummy.ClearLocation();

		if (Controller != None)
			Controller.GotoState('s_Stunned');
	}

	function EndState()
	{
		bFacialAnimation = true;
		bEyeAnimation = true;
		AStunBegin	= '';
		AStunned	= '';
		AStunEnd	= '';
		SetTimer(0, false);

		bInTransition = false;
		bIsStunned = false;
	}

	function Timer()
	{
		// if timer expires, return to regular consciousness
		GotoState(, 'End');
	}

	function PlayLeftHand()
	{
		// Anim try to shut off fire
		AttenuateEffect(0, 1);
	}

	// Prevent the fire from respawning on _wanna stop fire fire Npc_.
	/*function CatchOnFire()
	{
		if (!IsOnFire())
			Global.CatchOnFire();
	}*/

	function bool IsOnFire()
	{
		return AStunned == 'FireStAlNt0';
	}

	function ResolveDamageType(Pawn instigatedBy, int PillTag, vector Momentum, EDamageType DamageType)
	{
//		log("Resolve damage " $ instigatedBy $ " " $ PillTag $ " " $ Momentum $ " " $ DamageType);
		if (DamageType == DM_None)
			return;

		switch (DamageType)
		{
			case DM_Knock:			Knocked(InstigatedBy, PillTag, Momentum); break;
			case DM_Electrocution:	Electrocuted(InstigatedBy); break;

			case DM_Fire:
				// Stay until all flames are gone. Anim time.
			/*if (bInTransition)
				SetTimer(3, false);
			else
				GotoState(, 'Burned');*/
				break;

			case DM_Stun:
				if (bIsNPCPawn)
					return;
				if (bInTransition)
				{
					SetTimer(3, false);
				}
				else
					GotoState(, 'Stunned');
				break;
		}
	}

	function bool HasGasAnim()
	{
		local float r;

		if (!bCanUseGasAnim)
			return false;

		r = FRand();
		if (r > 0.3f)
		{
			if (r < 0.66f)
				PlayAnimOnly(ACough0, , 0.3);
			else
				PlayAnimOnly(ACough1, , 0.3);
			return true;
		}
		return false;
	}

Gassed:
	bInTransition = true;
	bPreUnconscious = true;

	if (bInexperienced)
		PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Gaz_Cou', SLOT_SFX);
	else
		PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Gaz_Cou', SLOT_SFX);

	if (HasGasAnim())
		FinishAnim();
	bInTransition = false;
	Knocked(None, P_HEAD, Vect(0, 0, 0));
	Stop;

Burned:
	//log("label Burned" @ AStunned);
	bInTransition = true;

	if (bInexperienced)
		PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Fir', SLOT_Barks);
	else
		PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Fir', SLOT_Barks);

	if (IsOnFire())
		Goto('RefreshTimer');
	AStunned	= 'FireStAlNt0';
	Goto('Begin');

Stunned:
	//log("label Stunned" @ AStunned);
	bInTransition = true;
	if (AStunned == 'StunStGDNt2') //StunStGDNt1
		Goto('RefreshTimer');

	AStunBegin	= '';

	if (!bIsCrouched)
	{
		AStunned	= 'StunStGDNt2'; //StunStGDNt1
		AStunEnd	= 'StunStGDEd2'; //StunStGDEd1
	}
	else
	{
		AStunned	= 'StunCrGDNt2'; //StunCrGDNt1
		AStunEnd	= 'StunCrGDEd2'; //StunCrGDEd1
	}

	//In case gun is not in hand
	if (HandItem == None)
	{
		AttachWeaponToHand(false);
	}

	Goto('Begin');

Begin:
	//log("label Begin" @ AStunned);
	Acceleration = vect(0, 0, 0);

	// If the NPC is prone, make him stand up before playing the stun anims.
	if (EAIController(Controller).Pattern.bProne)
	{
		PlayAnimOnly(ADivePrGDEF, , 0.1);
		FinishAnim();
		EAIController(Controller).Pattern.bProne = false;
	}

	// Play begin
	if (AStunBegin != '')
	{
		PlayAnimOnly(AStunBegin, , 0.1, AStunEnd == AStunBegin);
		FinishAnim();
	}

	// Look cycle
	LoopAnimOnly(AStunned, , 0.05f);

RefreshTimer:
	//Log("***************************************** RefreshTimer **********************");
	SetTimer(fStunnedTime, false);
	bInTransition = false;
	Stop;

End:
	//log("label End" @ AStunEnd);
	// Finish current cycle
	FinishAnim();
	// Play End if not dying
	if (AStunEnd != '')
	{
		PlayAnimOnly(AStunEnd, , 0.1);
		FinishAnim();
	}

	// Get out normally
	if (Controller != none)
		Controller.GotoState('s_default');

	GotoState('DefaultState');
}

function ResetAllAnimChannels()
{
	local int i;
	for (i = 0; i <= OBJECT_OVERRIDE_CHANNEL; i++)
	{
		AnimBlendToAlpha(i, 0.0, 0.1);
	}
	m_bOverlayAnimActive = false;
}

function bool IsAnyChannelAnimating()
{
	local int i;
	for (i = 0; i <= OBJECT_OVERRIDE_CHANNEL; i++)
	{
		if (IsAnimating(i))
			return true;
	}
	return false;
}

function DropFlashlight()
{
	if (Flashlight != None && Flashlight.bHidden == false)
	{
		DetachFromBone(Flashlight);
		Flashlight.TakeHit();
		Flashlight = None;
	}
}

// ----------------------------------------------------------------------
// state s_Inert
// ----------------------------------------------------------------------
state s_Inert
{
	Ignores PlayReload, Trigger, Bump, HitWall, PhysicsVolumeChange, Falling,
		PlayHitE, ResolveDamageType;

	event SpecialTick(float DeltaTime)
	{
		global.SpecialTick(DeltaTime);

		if (m_UseInertRot)
			RotateTowardsRotator(InertRot, 10000);
	}

	function BeginState()
	{
		//Drop AI related object
		DropAttachedItems(true);

		if (bIsInert) // already inert
			return;

		if (!bIsPlayerPawn)
		{
			bIsInert = true;
			fInertTime = Level.TimeSeconds;
		}

		m_pDummy.ClearLocation();

		if (Physics == PHYS_HavokRagdoll)
			return;

		numPulledOff = 0;

		ResetAllAnimChannels();

		DestroyHavokShape();
		bFacialAnimation = false;
		bEyeAnimation = false;
		ColFlagNPCVision = ECF_None;
		ColFlagPlayer = ECF_None;
		ColFlagNPC = ECF_None;
		bCollideSB = false;
		bCollides = true;
		SetCollision(true);
		bWantsToCrouch = false;

		bNPCGrabbedHandled = false;

		// turn off the NPCZone interaction temporarily (can not grab while falling)
		//plog("EPawn Interaction : " $ Interaction);
		if (Interaction != None && IsAnimating())
			Interaction.GotoState('s_Disabled');
		else if (Interaction != None) // Not animating, don't wait for AnimEnd to change state
			ENpcZoneInteraction(Interaction).ResetInert();

	}

	function EndState()
	{
		if (!bIsPlayerPawn)
			bIsInert = false;
		InertSleep = 0.0;
		if (Health > 0)
		{
			CreateHavokShape();
			bFacialAnimation = true;
			bEyeAnimation = true;
			ColFlagPlayer = ECF_Block;
			ColFlagNPC = ECF_Block;
			bCollideSB = true;

			if (Interaction != None)
				ENpcZoneInteraction(Interaction).Release();
		}
		m_UseInertRot = false;
	}

	function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, vector HitNormal, Vector momentum, EDamageType DamageType, optional int PillTag)
	{
		local bool wasDead, isEnnemy, isCivilian;
		wasDead =  Health <= 0;

//		log("TakeDamage unconscious");
		//ignore damage if in the way of dying, Bug 42308
		if (IsAnimating(0))
		{
			log("TakeDamage unconscious animated, ignores");
			return;
		}

		if (bIsNPCPawn && (Controller != None))
		{
			isEnnemy = EAIPawn(self).AI.Pattern.bIsSoldier;
			isCivilian = EAIPawn(self).AI.Pattern.bIsCivilian;
		}

		Global.TakeDamage(Damage, instigatedBy, Hitlocation, HitNormal, momentum, DamageType, PillTag);
		ApplyDamageImpulse(DamageType, PillTag, momentum, Hitlocation, Damage > 200);

		// if died while unconscious
		if (!wasDead && Health <= 0)
		{
			ApplyHavokSpasm(300.0);
			if (KnockedBy != None && KnockedBy.bIsPlayer)
			{
				if (isEnnemy)
					EPlayerController(KnockedBy).MISSION.AddStats(STAT_EnemyKilled, self);
				else if (isCivilian)
				{
					EPlayerController(KnockedBy).MISSION.AddStats(STAT_CivilianKilled, self);
				}
			}
		}
		if ((DamageType == DM_Electrocution) && !bIsPlayerPawn)
		{
			bWantsElec = true;
			GotoState(, 'Spasm');
		}
	}

	function NotifyAction()
	{
		DropAllItems();
	}

Begin:
	// check if already in ragdoll or if ragdoll was deleted
	if (Physics == PHYS_HavokRagdoll || (Physics == PHYS_None && !IsAnyChannelAnimating()))
		Stop;

	if (bPlayPreDeathAnim)
	{
		// Finish hurt civilian anim
		bPlayPreDeathAnim = false;
		FinishAnim();
	}

	if (AInertTrans != '')
	{
		RemoveDamageImpulse();
		if (VSize(InertDest) > 0)
		{
			GroundSpeed = VSize(InertDest - Location) / GetAnimTime(AInertTrans);
			Velocity.X = 0;
			Velocity.Y = 0;
			Velocity.Z = 0;
			Acceleration = Normal(InertDest - Location) * 5000.0;
		}

		ForceFrame(0, 0.0);
		ForceBackward(0, false);
		PlayAnimOnly(AInertTrans, , INERTTWEEN, , true); // dont change this tween value, it is linked to Sam's value

		if (InertSleep != 0.0)
			Sleep(GetAnimTime(AInertTrans) * InertSleep);
		else
			FinishAnim();
		RemoveDamageImpulse(); // Remove possible impulse during AInertTrans (for sadistic players)
		AInertTrans = '';
		InertSleep = 0.0;
	}
	if (InertSleep != 0.0)
	{
		Sleep(InertSleep);
		InertSleep = 0.0;
	}

	DropAllItems();
	StopAnimating();
	AddExtraLinkTest();
	SetPhysics(PHYS_HavokRagdoll);
Spasm:
	if (bWantsElec) // multi spasm fun!
	{
		bWantsElec = false;
		StartSpasm = Level.TimeSeconds;

ShakeIt:
		ApplyHavokSpasm(100.0);
		Sleep(0.1);
		if ((Level.TimeSeconds - StartSpasm) < 2.0)
			Goto('ShakeIt');
	}

	if (Interaction != None)
		ENpcZoneInteraction(Interaction).ResetInert();  // should be when ragdoll is near stable
	Stop;
	//PlayAnimOnly('tripstalfd2', , 0.2);
}

// ----------------------------------------------------------------------
// state s_Unconscious
// ----------------------------------------------------------------------
state s_Unconscious extends s_Inert
{
	function BeginState()
	{
		Super.BeginState();

		log("EPawn, s_Unconscious");
		plog("* BEGIN STATE **************************** Health: " $ Health);

		// add body to ChangedActorsList
		Disable('Tick');

		Level.AddChange(self, AI_CHANGED_UNCONSCIOUS);

		if (!bKnockedByPlayer)
		{
			// Reset var to default
			bKnockedByPlayer = default.bKnockedByPlayer;
		}
		if (Emotions != None)
			ValidateFacial(Emotions.EMT_Unconscious, 0.0f);

		bCloseEyes = true;
		bPreUnconscious = false;
	}
	function EndState()
	{
		// remove body from ChangedActorsList
		if (ChangeType == AI_CHANGED_UNCONSCIOUS)
			RemoveChangedActor();

		plog("s_Unconscious: EndState -> Collision are put back...");

		if (Health > 0)
		{
			// Reset collision upon reviving
			SetCollision(default.bUseCollision);

			//be sure to set back the physic
			SetPhysics(BasicPhysics);
		}

		Super.EndState();
		if (Emotions != None)
			UnValidateFacial(Emotions.EMT_Unconscious);
	}
}

// ----------------------------------------------------------------------
// state s_InitiallyUnconscious
// ----------------------------------------------------------------------
state s_InitiallyUnconscious extends s_Unconscious
{
	function BeginState()
	{
		Super.BeginState();
	}
}

// ----------------------------------------------------------------------
// state s_Dying
// ----------------------------------------------------------------------
state s_Dying extends s_Inert
{
	function BeginState()
	{
		Super.BeginState();

		//log(self @ "s_Dying bKilledByPlayer" @ bKilledByPlayer);
		bFacialAnimation = false;
		bEyeAnimation = false;

		// Only for sam being the killer?
		if (bKilledByPlayer ||
			InitialState == 's_InitiallyUnconscious' ||
			InitialState == 's_InitiallyDead') // nhoang : (When testing & we have a dead body at beginning of game, we want the change actor
		{
			Level.AddChange(self, AI_CHANGED_DEAD);
		}
		//bKilledByPlayer = false;

		// get him out of zone
		if (EVolume(PhysicsVolume) != None)
			SetVolumeZone(false, EVolume(PhysicsVolume));

		// Attenuate fire
		SetTimer(10.f + 10 * Frand(), true);

		if (Controller == None)
			return;

		if (Controller.bIsPlayer)
			Controller.PawnDied();
		else
		{
			// Destroy controller
			Controller.Destroy();
			// owner and controller will equal none
			UnPossessed();
		}
	}

	function EndState()
	{
		SetTimer(0.f, false);
		Super.EndState();
	}

	function Timer()
	{
		if (!eGame.Level.bMultiplayerMap)
			AttenuateEffect(FRand());
	}
}

// ----------------------------------------------------------------------
// state s_InitiallyDead
// ----------------------------------------------------------------------
state s_InitiallyDead extends s_Dying
{
	function BeginState()
	{
		Health = 0;

		Super.BeginState();
	}
}

// ----------------------------------------------------------------------
// state s_Grabbed
// ----------------------------------------------------------------------
function FinishGrabbing(EPawn p)
{
	SetPhysics(PHYS_Trailer);
	SetLocation(p.Location);
	SetBase(p);
	PlayAnimOnly(AGrabWait);
	SetCollision(true);
	bCollides = true;
	if (Interaction != None)
		ENpcZoneInteraction(Interaction).NpcGrabbed();
}

state s_Grabbed
{
	function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, vector HitNormal, Vector momentum, EDamageType DamageType, optional int PillTag)
	{
		local Controller Killer;
		local EPlayerController EPC;
		local bool bAlreadyDead;
		local int backUpHealth;
		local float pctloss;

		//log("EPawn state s_Grabbed function TakeDamage()");

		backUpHealth = Health;
		bAlreadyDead	= (Health <= 0);

		GetApproxPillFromHit(PillTag, DamageType, HitLocation);

		// Gives real damage depending on the hit zone
		ResolveDamage(instigatedBy, damage, PillTag, DamageType);

		//Play HitSound depending on the pill
		if (DamageType == DM_None)
		{
			if (VSize(Hitlocation) != 0)
			{
				/*if (PillTag == 1) //head
				else //rest of body*/
			}
		}
		// If knocked but not on head
		else if (DamageType == DM_Knock && PillTag != P_Head)
			DamageType = DM_None;

		ManageEffect(momentum, DamageType);

		if (Controller == None)
			return;

		// play damage animations
		if (Health > 0)
		{
			//log(self @ "DamageType=" @ DamageType);

			if (DamageType == DM_None)
			{
				if (bInexperienced)
					PlayDamageSound(damageType, Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Bul_Hit', 500.0, AI_HEAR_SCREAM);
				else
					PlayDamageSound(damageType, Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Bul_Hit', 500.0, AI_HEAR_SCREAM);
			}

			// other damage types
			if (DamageType != DM_None && (DamageType == DM_Knock || DamageType == DM_Gas || DamageType == DM_GasStickyCam))
				Knocked(instigatedBy, PillTag, momentum);
		}
		else if (!bAlreadyDead)
		{
			if (instigatedBy != None)
				Killer = instigatedBy.Controller;

			log(self @ GetStateName() @ "TakeDamage Killer" @ Killer);
			DiedE(Killer, PillTag, momentum, true, DamageType);
		}
		if (Health <= 0 || DamageType == DM_Knock)
			ApplyDamageImpulse(DamageType, PillTag, momentum, Hitlocation);
		//apply facial depending on source of damage
		pctloss = Health;
		pctloss = pctloss / backUpHealth;
		ApplyFacialDamageEmotion(pctloss, DamageType);
	}

	function BeginState()
	{
		bNPCOnPlayer = true;
		BaseMoveFlags = MOVE_StandWalk;
		SwitchAnims();

		ColFlagNPCShot = ECF_None;
		ColFlagNPCVision = ECF_None;
		ColFlagNPC = ECF_None;
		ColFlagPlayer = ECF_None;

		bCollides = false;
		SetCollision(false);
		bTrailerSameRotation = true;
		bTrailerPrePivot = true;
		SetTimer(0.5f, false);
		SetPhysics(PHYS_None);
		Velocity = vect(0, 0, 0);
		Acceleration = vect(0, 0, 0);
		iNoiseMotion = BitOp(iNoiseMotion, NOISEMOTION_BREATH, BITOP_CLEAR);

		StopAllVoicesActor(true);
	}

	function EndState()
	{
		bNPCOnPlayer = false;
		SetCollision(true);
		ColFlagNPCShot = ECF_Block;
		ColFlagNPCVision = ECF_Block;
		ColFlagNPC = ECF_Block;
		ColFlagPlayer = ECF_Block;
		bCollides = true;

	}

	function Timer()
	{
		if (bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Gra_Thr', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Gra_Thr', SLOT_Barks);
	}

	function AnimEnd(int Channel)
	{
		if (Channel == ACTIONCHANNEL && (GetAnimName(Channel) == AGrabSqeeze))
			AnimBlendToAlpha(ACTIONCHANNEL, 0, 0.2);
	}
}

event PreCarrySetup(bool reverse)
{
	if (reverse)
		PlayAnimOnly('CaryCrAlUp0_Turn', 0.001, 0.3);
	else
		PlayAnimOnly('CaryCrAlUp0', 0.001, 0.3);
}

function SetupNPCCarry(EPawn p, name SeqName, optional float tweenTime)
{
	bWantsToCrouch = false;
	SetCollisionSize(StandRadius, StandHeight);
	PrePivot = vect(0, 0, 0);

	if (SeqName != '')
		PlayAnimOnly(SeqName, , tweenTime);

	SetPhysics(PHYS_None);
	SetBase(p);
}

state s_Carried
{
	Ignores ResolveDamageType, PlayHitE;

	function BeginState()
	{
		bNPCOnPlayer = true;
		//clear a bunch of flags !
		iNoiseMotion = BitOp(iNoiseMotion, NOISEMOTION_BREATH, BITOP_CLEAR);
		iNoiseMotion = BitOp(iNoiseMotion, NOISEMOTION_BREATH_NOARMS, BITOP_CLEAR);
		iNoiseMotion = BitOp(iNoiseMotion, NOISEMOTION_HEADNOISE, BITOP_CLEAR);
		StopMouthMotion();

		bFacialAnimation = false;
		bEyeAnimation = false;
		bInterpolating = true;
		if (Health <= 0)
			ColFlagNPCShot = ECF_None;
		else
			ColFlagNPCShot = ECF_Block;
		ColFlagNPCVision = ECF_None;
		ColFlagPlayer = ECF_None;
		ColFlagNPC = ECF_None;
		bCollideSB = false;
		bCollides = false;
		SetCollision(false);
	}

	function EndState()
	{
		bNPCOnPlayer = false;
		bInterpolating = false;
		ColFlagNPCShot = ECF_None;
		ColFlagNPCVision = ECF_None;
		SetPhysics(PHYS_Falling);
		bCollideSB = true;
		bCollides = true;
		SetCollision(true);

		if (bDisableAI)
		{
			Level.AddChange(self, AI_CHANGED_DEAD);
		}


		if (Interaction != none)
			ENpcZoneInteraction(Interaction).ResetInert();
	}

	function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, vector HitNormal, Vector momentum, EDamageType DamageType, optional int PillTag)
	{
		local Controller Killer;
		local bool bAlreadyDead;

		bAlreadyDead	= (Health <= 0);

		// Check to be sure there is a pill .. else, use body pill
		GetApproxPillFromHit(PillTag, DamageType, HitLocation);

		// Gives real damage depending on the hit zone
		ResolveDamage(instigatedBy, damage, PillTag, DamageType);

		//Play HitSound depending on the pill
		if (DamageType == DM_None)
		{
			if (VSize(Hitlocation) != 0)
			{
				/*if (PillTag == 1) //head
				else //rest of body*/
			}
		}

		// Spawn flames on burned actor if fire comes from another source
		ManageEffect(momentum, DamageType);

		if (Controller == None)
			return;

		if (Health <= 0 && !bAlreadyDead)
		{
			// Other NPC wont try to shoot tru this guy anymore
			ColFlagNPCShot = ECF_Block;

			if (Controller != None)
			{
				Controller.NextState = '';
				Controller.Enemy = instigatedBy;
			}
			if (instigatedBy != None)
				Killer = instigatedBy.Controller;

			//log(self @ GetStateName() @ "TakeDamage Killer" @ Killer);
			DiedE(Killer, PillTag, momentum, true, DamageType);
		}
	}

	function DiedE(Controller Killer, int PillTag, vector momentum, bool bDontChooseDeath, EDamageType DamageType)
	{
		StopAllSoundsActor(true);

		if (Killer != None)
		{
			if (Killer.bIsPlayer)
				bKilledByPlayer = true;
			TriggerEvent(Event, self, Killer.Pawn);
		}
		else
			TriggerEvent(Event, self, None);

		if (Controller != None && !Controller.bIsPlayer)
			Controller.GotoState('s_Dead');
	}
}

// ----------------------------------------------------------------------
// state s_Electrocuted
// ----------------------------------------------------------------------
state s_Electrocuted extends s_Inert
{
	Ignores Electrocuted;

	event AnimEnd(int Channel)
	{
		if (Channel != 0)
			return;

		if (Interaction != None)
			ENpcZoneInteraction(Interaction).ResetInert();
	}

	function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, vector HitNormal, Vector momentum, EDamageType DamageType, optional int PillTag)
	{
		if (DamageType == DM_Electrocution)
			return;

		Global.TakeDamage(Damage, instigatedBy, Hitlocation, HitNormal, momentum, DamageType, PillTag);
	}

	function BeginState()
	{
		//Placed before the Super call because the bInert will be set to true and will refrain the bark from launching.
		StopAllSoundsActor(true);

		if (bInexperienced)
			PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Ele_Sho', SLOT_Barks);
		else
			PlaySound(Sound'SCX_Barks_OrganicExperience.Play_random_EXU_Org_Ele_Sho', SLOT_Barks);

		Super.BeginState();

		bFacialAnimation = false;
		bEyeAnimation = false;
		bPreUnconscious = true;

		//If rootmotion, speed of bones will be whack and NPC will look like extra impulse when sticky shocked.
		if (Physics == PHYS_RootMotion)
		{
			PlayAnimOnly(AElectrocution, , 100);
		}
		SetPhysics(PHYS_None);
		SetTimer(0.5f, false);
	}

	function EndState()
	{
		SetTimer(0.f, false);
		Super.EndState();
	}

	function Timer()
	{
	}

Begin:
	if (!bIsPlayerPawn && !bWantsElec)
	{
		LoopAnimOnly(AElectrocution, , 0.1);
		Sleep(1.0f);
	}

	// reset interaction now
	if (Interaction != None)
		ENpcZoneInteraction(Interaction).ResetInert();

	GotoState('s_Unconscious');
}

defaultproperties
{
    BasicPhysics=PHYS_Walking
    StressInfos(0)=(HFieldOfView=55.000000,VFieldOfView=60.000000,MaxVisionDistance=3000.000000,UpgradeFactor=1.000000)
    StressInfos(1)=(HFieldOfView=65.000000,VFieldOfView=70.000000,MaxVisionDistance=3800.000000,UpgradeFactor=1.500000)
    bHasHolster=True
    bFacialAnimation=True
    bEyeAnimation=True
    bKnockedByPlayer=True
    BMaxBreath=600.000000
    ToRelaxTimeSt=2.000000
    ToRelaxTimeCr=3.000000
    m_fDelayBetweenSeeEnemyMessages=0.500000
    fStunnedTime=3.000000
    fFragPercentageReaction=1.000000
    fVisibilityDecreaseFactor=1.000000
    fBulletDamage=125.000000
    SearchAccuracy=1.000000
    m_HoistOffset=(X=60.000000,Z=206.500000)
    m_HoistCrOffset=(X=57.000000,Z=179.000000)
    m_HoistFeetOffset=(X=57.000000,Z=40.000000)
    m_HoistFeetCrOffset=(X=57.000000,Z=12.500000)
    m_HoistWaistOffset=(X=57.000000,Z=109.500000)
    m_HoistWaistCrOffset=(X=57.000000,Z=82.000000)
    m_NLOutTopAnimOffset=(X=78.000000,Z=164.000000)
    m_POutTopAnimOffset=(X=85.000000,Y=45.799999,Z=192.100006)
    EyeBoneIndex=-1
    TimeOfDeath=-1.000000
    GunAccuracy=0.500000
    MinGunAccuracy=0.100000
    MaxGunAccuracy=0.800000
    m_VisibilityConeAngle=60.000000
    m_VisibilityMaxDistance=3000.000000
    m_VisibilityAngleVertical=35.000000
    GearSoundFall=Sound'SCX_Special.Play_Sam_BodyFall'
    Sounds_Move=Sound'SCX_Special.Play_Npc_Move'
    YawTurnSpeed=52000
    TurnSpeed_Default=16384
    MaxAimAngle_Default=50.000000
    MaxLookAtAngle_Default=70.000000
    AFacialNeutral="Fac00Neutral"
    AFacialAnger="Fac01Anger"
    AFacialSurprise="Fac02Surprise"
    AFacialSmile="Fac03Smile"
    AFacialHate="Fac04Hate"
    AFacialFear="Fac05Fear"
    AFacialLaugh="Fac06Laugh"
    AFacialScream="Fac07Scream"
    AFacialTired="Fac08Tired"
    AFacialStunned="Fac09Stunned"
    AFacialPain="Fac10Pain"
    AFacialDead="Fac11Dead"
    AFacialSuffer="Fac12Suffer"
    AFacialIntrigued="Fac13Intrigued"
    TwoHandAwayBone="TwoHandAwayBone"
    FlareBlendBone="B L Clavicle"
    PillLookupTable(1)=(DmgMod=100,Bone="B Head")
    PillLookupTable(2)=(DmgMod=50,Bone="B Spine2")
    PillLookupTable(3)=(DmgMod=10,Bone="B L UpperArm")
    PillLookupTable(4)=(DmgMod=10,Bone="B L Forearm")
    PillLookupTable(5)=(DmgMod=5,Bone="B L Hand")
    PillLookupTable(6)=(DmgMod=20,Bone="B L Thigh")
    PillLookupTable(7)=(DmgMod=20,Bone="B L Calf")
    PillLookupTable(8)=(DmgMod=10,Bone="B L Foot")
    PillLookupTable(9)=(DmgMod=35,Bone="B Spine1")
    PillLookupTable(10)=(DmgMod=10,Bone="B R UpperArm")
    PillLookupTable(11)=(DmgMod=10,Bone="B R Forearm")
    PillLookupTable(12)=(DmgMod=5,Bone="B R Hand")
    PillLookupTable(13)=(DmgMod=20,Bone="B R Thigh")
    PillLookupTable(14)=(DmgMod=20,Bone="B R Calf")
    PillLookupTable(15)=(DmgMod=10,Bone="B R Foot")
    PillLookupTable(16)=(DmgMod=50,Bone="B Spine2")
    PillLookupTable(17)=(DmgMod=50,Bone="B Spine2")
    RollSpeed=12000.000000
    bCanCrouch=True
    ControllerClass=Class'Echelon.EAIController'
    bCanClimbLadders=True
    bCanOpenDoors=True
    HearingThreshold=15000.000000
    m_NormalArmsZone=(Z=35.000000)
    m_NormalArmsRadius=110.000000
    m_CrouchedArmsZone=(Z=32.000000)
    m_CrouchedArmsRadius=60.000000
    m_LedgeGrabArmsZone=(X=37.000000,Z=117.000000)
    m_LedgeGrabArmsRadius=38.000000
    m_HandOverHandArmsZone=(Z=128.000000)
    m_HandOverHandArmsRadius=16.000000
    m_NarrowLadderArmsZone=(X=37.000000,Z=102.500000)
    m_NarrowLadderArmsRadius=15.000000
    m_PipeArmsZone=(X=37.000000,Z=90.000000)
    m_PipeArmsRadius=22.000000
    m_ZipLineArmsZone=(Z=110.000000)
    m_ZipLineArmsRadius=20.000000
    m_FenceArmsZone=(X=36.000000,Z=86.000000)
    m_FenceArmsRadius=30.000000
    m_NormalFeetZone=(Z=-85.000000)
    m_NormalFeetRadius=60.000000
    m_CrouchedFeetZone=(Z=-50.000000)
    m_CrouchedFeetRadius=60.000000
    bDynamicAvoidance=True
    StopSoundsWhenKilled=True
    bAffectedByRain=True
    SoundRadiusSaturation=400.000000
    SoundRadiusInaudible=1000.000000
    SoundRadiusTransitLinear=800.000000
    CollisionRadius=35.000000
    CollisionHeight=87.500000
}
