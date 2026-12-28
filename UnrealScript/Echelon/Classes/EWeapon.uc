//=============================================================================
// EWeapon
//
// Base Weapon class - defines state management and common weapon properties
//=============================================================================
class EWeapon extends EInventoryItem
	native
	abstract;

#exec OBJ LOAD FILE=..\Sounds\SCX_Special.uax
#exec OBJ LOAD FILE=..\Sounds\Coop_FeedBack.uax

struct native sBulletInfo
{
	var eDamageType	DType;
	var int			Damage;
	var int			Impulse;
};

var array<sBulletInfo>		BulletInfos;			// Default bullet info information
var stAmmoPool				AmmoPool;

var	const float				RateOfFire;				// how frequently we are allowed to fire (seconds)
var	const int				FireNoiseLevel;		// noise radius of this weapon
var vector					LastHitLocation;


var sound					FireSingleShotSound,	// sound the weapon makes immediately after firing
							FireAutomaticSound,
							FireAutomaticEndSound,
							ReloadSound,			// sound the weapon makes while reloading
							EmptySound,				// sound the weapon makes when no more ammo in the weapon
							WhistleSound,
							AltFireSound,
							ClickSound,
							BackupSound;

var material				BulletMaterial;

var	eRateOfFireMode			eROFMode;
var	int						BulletsToFire;			// When firing, this number of bullets will be shot depending on the ROF

var	const int				ShootingRange;			// Distance at which the weapon's bullets can reach

var	EMuzzleFlash			MuzzleFlash;			// Muzzle class effect
var	Vector					MuzzleOffset;			// Offset of the end of the muzzle (for flash, particle, etc ...)
var StaticMesh				MuzzleMesh;
var class<Emitter>			FireEffect;
var Emitter					FireEffectInstance;

var EWeaponAttachment		Magazine;
var const StaticMesh		MagazineMesh;
var const vector			MagazineOffset;

// ATTACH
var bool					InTargetingMode;
var bool					bUseAttachHandIK;
var	const name				AttachTag, AttachTagSwitch, AttachAwayTag, AttachDATag,
							MagazineTag, MagazineTagSwitch;
var const Vector			AttachTransitionRelPos;	//when a weapon is sheated or drawn, it may have a second attachpoint location
var const Rotator			AttachTransitionRelRot;	//when a weapon is sheated or drawn, it may have a second attachpoint rotation
var const Vector			AttachHandIKRelPos;	//use with hand IK to snap other hand (on a 2 hand weapon) on the root of the gun + this pos
var const Rotator			AttachHandIKRelRot;	//use with hand IK to snap other hand (on a 2 hand weapon) on the root of the gun + this rot

// RECOIL
var const float				RecoilStrength;
var const float				RecoilAngle;
var const float				RecoilStartAlpha;
var const float				RecoilFadeIn;
var const float				RecoilFadeOut;

// ACCURACY
var(Accuracy) bool			UseAccuracy;
var(Accuracy) float			AccuracyMovementModifier;	// Desired accuracy when moving
var(Accuracy) float			AccuracyReturnModifier;		// Speed at which it comes back to desired
var(Accuracy) float			AccuracyBase;				// Base accuracy, will never be lower
var(Accuracy) float			AccuracyDesired;			// Where we want the accuracy to be
var(Accuracy) float			Accuracy;					// Current/Actual weapon accuracy at a certain time
var(Accuracy) float			RealAccuracy;
var bool					bJustFired;
var bool					bOnlyAuto;
var bool					bOnlySingle;

var bool					PlayEmptySound;
var bool					PlayClickSound;

native(1050) final function FireWeapon();
native(1051) final function AltFireWeapon();
native(1052) final function AddAmmo(eBulletType BulletType, optional int nbClip, optional int nbAmmo);
native(1053) final function ReloadAmmo();
native(1054) final function TransitionCallback(EPlayerController.ePawnTransition eTransition, bool bStart);
native(1055) final function RefreshMuzzleFlash();
native(1056) final function bool FireEffectsNecessary();

event AnimEnd(int Channel)
{
}
function ForceReload()
{
}
//------------------------------------------------------------------------
// Description
//		Kill old Controller variable -- if it was in the old Controller's
//		inventory, remove the item from that inventory.
//------------------------------------------------------------------------
function ResetController()
{
}

//Percentage of ammo in the pool
function float GetAmmoRatio()
{
	local float A, B, ratio;
	A = FLOAT(AmmoPool.ClipAmmo);
	B = FLOAT(AmmoPool.ClipCapacity);
	ratio = A / B;
	return ratio;
}


function bool NotifyPickup(Controller Instigator)
{
	Super.NotifyPickup(Instigator);

	return false;
}

event ResetAttachment(EWeaponAttachment Attachment, vector AttachmentOffset)
{
	//Log("ResetAttachment" @ Attachment @ AttachmentOffset);
	if (Attachment == None)
		return;

	Attachment.SetBase(self);
	//if (AttachmentOffset == Vect(0, 0, 0))
	//	Log(self $ " WARNING: ResetAttachment called with invalid offset");
	Attachment.SetRelativeLocation(AttachmentOffset);
	Attachment.SetRelativeRotation(rot(0, 0, 0));
	Attachment.bHidden = false;
}

//------------------------------------------------------------------------
// Description
//		Shouldn't add any weapon except for AIController
//------------------------------------------------------------------------
function bool CanAddThisItem(EInventoryItem ItemToAdd)
{
	return Owner != None && !Controller(Owner).bIsPlayer;
}

//------------------------------------------------------------------------
// Description
//		Pulling the trigger
//------------------------------------------------------------------------
event Fire()
{
	if (AmmoPool.ClipAmmo == 0)
	{
		if (eROFMode == ROF_Single)
		{
			if (AmmoPool.TotalAmmo > AmmoPool.ClipAmmo)
			{
				PlaySound(ClickSound, SLOT_SFX);
				Reload();
			}
			else
			{
				if (Controller(Owner).bIsPlayer)
				{
					if (PlayClickSound)
					{
						PlaySound(ClickSound, SLOT_SFX);
						PlayClickSound = false;
					}
					PlaySound(EmptySound, SLOT_SFX);
				}
				OutOfAmmo();
			}
		}
		else if (Controller(Owner).bIsPlayer && PlayEmptySound)
		{
			PlayEmptySound = false;
			PlaySound(EmptySound, SLOT_SFX);
			if (PlayClickSound)
			{
				PlaySound(ClickSound, SLOT_SFX);
				PlayClickSound = false;
			}
		}
	}
	else
		GotoState('s_Firing');
}

function AltFire();
event bool ReloadAttach();

function bool Reload()
{
	//Log("Reload" @ Controller @ Controller.MayReload() @ AmmoPool.ClipAmmo @ AmmoPool.ClipCapacity @ AmmoPool.TotalAmmo > AmmoPool.ClipAmmo);
	if (Controller != None &&
		Controller.MayReload() &&						// Can actually reload
		AmmoPool.ClipAmmo < AmmoPool.ClipCapacity &&	// Clip not full
		AmmoPool.TotalAmmo > AmmoPool.ClipAmmo)		// There's bullet left
	{
		GotoState('s_Reloading');
		return true;
	}
}

function StepReload(int Step);
function StepSwitchAttach(int Step);

function OutOfAmmo()
{
	//if (Controller != none)
	//	Controller.NotifyOutOfAmmo();
}

/////////////////////////////////////////////////////////////////////////
// Rate of fire functions
/////////////////////////////////////////////////////////////////////////
function bool SwitchROF()
{
	switch (eROFMode)
	{
		case ROF_Single: eROFMode = ROF_Burst; return true;
		case ROF_Burst: eROFMode = ROF_Auto; return true;
		case ROF_Auto:	eROFMode = ROF_Single; return true;
	}
}

event bool IsROFModeAvailable(eRateOfFireMode rof)
{
	return true;
}

function int GetNbBulletsFromROF()
{
	switch (eROFMode)
	{
		case ROF_Single:
			return 1;
		case ROF_Burst:
			return Min(3, AmmoPool.ClipAmmo);
		case ROF_Auto:
			return AmmoPool.ClipAmmo;
	}
}

// ----------------------------------------------------------------------
// state s_Pickup - Weapon is thrown on ground from pawn.
// ----------------------------------------------------------------------
state s_Flying
{
	Ignores HitWall;

	function BeginState()
	{
		Super.BeginState();

		bBounce				= false;
		//bFixedRotationDir	= false;
		//bRotateToDesired	= true;
		//RotationRate		= Rot(65535, 65535, 65535);
		//DesiredRotation		= Rot(0, 0, 16383); // Should be floor normal
	}

	function Landed(vector HitNormal)
	{
		StoppedMoving();
	}
}

// ----------------------------------------------------------------------
// state s_Pickup - Weapon is on the ground and available and may be picked up
// ----------------------------------------------------------------------
state s_Pickup
{
	function BeginState()
	{
		SetCollision(true);
	}
}

// ----------------------------------------------------------------------
// state s_Inventory
// ----------------------------------------------------------------------
state s_Inventory
{
	Ignores Fire, AltFire, Reload;

	function BeginState()
	{
		Super.BeginState();
		if (Magazine != None)
			Magazine.bHidden = bHidden;
	}
	function EndState()
	{
		Super.EndState();
		if (Magazine != None)
			Magazine.bHidden = bHidden;
	}
}

// ----------------------------------------------------------------------
// state s_Selected
// ----------------------------------------------------------------------
state s_Selected
{
	function BeginState()
	{
		Super.BeginState();
		PlayEmptySound = true;
		PlayClickSound = true;

		// if holding trigger and in more-than-one-bullet mode, continue firing
		if (AmmoPool.ClipAmmo == 0 && eROFMode != ROF_Single && Controller.Pawn.PressingFire())
			Fire();
	}

	function ForceReload()
	{
		ReloadAmmo();
	}

	event AnimEnd(int Channel)
	{
		if (!Controller.bIsPlayer)
		{
			// Change clip
			if (Channel == 69)
				ReloadAmmo();
		}
	}

	// Never allow change in Firing mode when pulling trigger. No override of this in sub-class
	function bool SwitchROF()
	{
		if (Controller.Pawn.PressingFire())
			return false;

		return Global.SwitchROF();
	}

	// Overrides EGameplayObject Use()
	function Use()
	{
		Fire();
	}
	function AltFire()
	{
		AltFireWeapon();
	}

	// I hate to do this . but need to know when trigger is released
	function Tick(float DeltaTime)
	{
		Super.Tick(DeltaTime);

		if (Controller == None)
			return;

		if (eROFMode != ROF_Single || !Controller.bIsPlayer)
		{
			if (BulletsToFire == 0 && AmmoPool.ClipAmmo == 0 && AmmoPool.TotalAmmo > 0 &&
				!Controller.Pawn.PressingFire())
			{
				if (PlayClickSound && Controller.MayReload())
				{
					PlaySound(ClickSound, SLOT_SFX);
					PlayClickSound = false;
				}
				Reload();
			}
		}

		if (!Controller.Pawn.PressingFire())
			PlayEmptySound = true;
	}
}

// ----------------------------------------------------------------------
// state s_Reloading
// ----------------------------------------------------------------------
state s_Reloading
{
	Ignores Fire, AltFire, Reload;

	function BeginState()
	{
		// Check if Controller can go into states to play animation
		Controller.NotifyReloading();

		if (Controller(owner).pawn.IsPlaying(FireAutomaticSound))
			Controller(owner).pawn.PlaySound(FireAutomaticEndSound, SLOT_SFXNoOcc);
		else if (IsPlaying(FireAutomaticSound))
			PlaySound(FireAutomaticEndSound, SLOT_SFXNoOcc);

		if (!Controller.bIsPlayer)
			PlaySound(ReloadSound, SLOT_SFXNoOcc);
	}

	function Sheathed()
	{
		StepReload(4);
		GotoState('s_Selected');
	}

	function ForceReload()
	{
		// Change clip
		ReloadAmmo();
		Sheathed();
	}

	event AnimEnd(int Channel)
	{
		// Change clip
		if (Channel == 69)
			ReloadAmmo();
		Sheathed();
	}

	function StepReload(int Step)
	{
		if (Magazine == None)
			return;
		switch (Step)
		{
			case 1:
				EPawn(Controller.Pawn).AttachToBone(Magazine, MagazineTag);
				Magazine.SetRelativeLocation(vect(0, 0, 0));
				Magazine.SetRelativeRotation(rot(0, 0, 0));
				break;
			case 2:
				Magazine.bHidden = true;
				break;
			case 3:
				Magazine.bHidden = false;
				break;
			case 4:
				EPawn(Controller.Pawn).DetachFromBone(Magazine);
				ResetAttachment(Magazine, Magazine.AttachOffset);
				break;
		}
	}
}

// ----------------------------------------------------------------------
// state s_Firing
// ----------------------------------------------------------------------
state s_Firing
{
	Ignores Fire, AltFire, Reload, SwitchROF; // Never allow change in Firing mode. No override of this in sub-class

	function BeginState()
	{
		BulletsToFire = GetNbBulletsFromROF();

		PlayEmptySound = false;

		switch (eROFMode)
		{
			case ROF_Single:
				if (Controller.bIsPlayer)
					Controller(owner).pawn.PlaySound(FireSingleShotSound, SLOT_SFXNoOcc, 0.0f, FADE_LINEAR, FireNoiseLevel);
				else
					PlaySound(FireSingleShotSound, SLOT_SFXNoOcc);
				break;
			case ROF_Burst:
				break;
			case ROF_Auto:
				if (Controller.bIsPlayer)
					Controller(owner).pawn.PlaySound(FireAutomaticSound, SLOT_SFXNoOcc, 0.0f, FADE_LINEAR, FireNoiseLevel);
				else
					PlaySound(FireAutomaticSound, SLOT_SFXNoOcc);
				break;
		}

		FireOneBullet(true);
	}

	function EndState()
	{
		SetTimer(0.f, false);

		if (Controller(owner).pawn.IsPlaying(FireAutomaticSound))
			Controller(owner).pawn.PlaySound(FireAutomaticEndSound, SLOT_SFXNoOcc);
		else if (IsPlaying(FireAutomaticSound))
			PlaySound(FireAutomaticEndSound, SLOT_SFXNoOcc);
	}

	function Timer()
	{
		// if no more bullets OR mode auto and released trigger
		if (BulletsToFire == 0 || ((eROFMode == ROF_Auto || !Controller.bIsPlayer) && !Controller.Pawn.PressingFire()))
		{
			GotoState('s_Selected');
		}
		else
		{
			FireOneBullet(false);
		}
	}

	function FireOneBullet(bool bFirstBullet)
	{
		local vector muzzlePos;
		//local int idxEmitter;
		muzzlePos = toworld(MuzzleOffset);

		// Shoot a bullet now
		FireWeapon();

		MakeNoise(GetSoundRad(FireNoiseLevel), AI_HEAR_GUNFIRE, Location, Controller.Pawn);

		if (FireEffectsNecessary())
		{
			// Muzzle flash effect
			if (MuzzleFlash != None)
			{
				if (!Controller.bIsPlayer && eROFMode == ROF_Single)
					MuzzleFlash.Flash(0.05);
				else
					MuzzleFlash.Flash();
			}

			// fire effect necessary?
			if (FireEffect != None && Controller.bIsPlayer)
			{
				// spawn fire effect if necessary
				if (FireEffectInstance == None)
				{
					FireEffectInstance = spawn(FireEffect, self, , muzzlePos);
					FireEffectInstance.AutoDestroy = false;
					//for (idxEmitter = 0; idxEmitter < FireEffectInstance.Emitters.Length; ++idxEmitter)
					//	FireEffectInstance.Emitters[idxEmitter].AutoDestroy = false;
				}

				// move the fire effect, reset
				if (eROFMode == ROF_Single || FRand() > 0.5)
				{
					FireEffectInstance.SetLocation(muzzlePos, true);
					FireEffectInstance.SetRotation(Rotation);
					FireEffectInstance.Reset();
				}
			}
		}

		// Set timer to come back or for next bullet
		SetTimer(RateOfFire, false);
	}
}

state s_Dying
{
	function BeginState()
	{
		if (owner != None && Controller(owner).pawn.IsPlaying(FireAutomaticSound))
			Controller(owner).pawn.PlaySound(FireAutomaticEndSound, SLOT_SFXNoOcc);
		else if (IsPlaying(FireAutomaticSound))
			PlaySound(FireAutomaticEndSound, SLOT_SFXNoOcc);

		Super.BeginState();
	}
}

cpptext
{
	// AActor
	UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif

	virtual FVector GetFireStart();
	virtual FVector GetFireEnd();
	virtual FVector GetFireDirection( const FVector &shotDir );

	virtual void AltFireWeapon();
	virtual void AltFireRecoil(){};
	void RefreshMuzzleFlash();
	void SpawnWallHit( const AActor *hitActor, const FVector &hitLocation, const FVector &hitNormal,
					   const FVector &hitDir, UMaterial *material, UBOOL bSlient = false );
	void TraceOneShot( APawn *instigator, FVector endTrace, FVector startTrace, FsBulletInfo bulletInfo, INT recursionLevel );
	virtual void AddAmmo( eBulletType bulletType, INT nbClip=0, INT nbAmmo=0 );
    virtual void RemoveAmmo( eBulletType bulletType, INT nbClip=0, INT nbAmmo=0 );
    virtual void DefaultAmmo( eBulletType bulletType );
	virtual void TransitionCallback( const ePawnTransition &eTransition, const UBOOL &bStart );

	virtual bool GetPrimaryAmmo(int& iCurrentClipAmmo, int& iTotalAmmo);
	virtual bool GetSecondaryAmmo(int& iCurrentPackAmmo, int& iTotalAmmo){return false;}
}

defaultproperties
{
    BulletInfos(0)=(Damage=100,Impulse=50)
    BulletInfos(1)=(Damage=2000,Impulse=1000)
    BulletInfos(2)=(Damage=75,Impulse=50)
    BulletInfos(3)=(DType=DM_Electrocution)
    WhistleSound=Sound'SCx_GunCommon.Play_random_Sfx_Bul_Whistle'
    ClickSound=Sound'FisherEquipement.Play_FNPistolEmpty'
    ShootingRange=15000
    bPickable=False
    CollisionRadius=5.000000
    CollisionHeight=3.000000
}
