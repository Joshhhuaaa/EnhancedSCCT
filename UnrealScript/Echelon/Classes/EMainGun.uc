class EMainGun extends ETwoHandedWeapon
	notplaceable
	abstract
	native;

#exec OBJ LOAD FILE=..\Sounds\Interface.uax

enum eMode
{
	MODE_Standard,
	MODE_Launcher,
	MODE_Sniper,
	MODE_Shotgun,
	MODE_None,
};

struct native sModeInfo
{
	var StaticMesh		ScopeMesh;
	var StaticMesh		GripMesh;
};

var array<sModeInfo>	ModeInfos;				// All modes available for the F2000 (see defaultproperties)

var eMode				ActiveMode,				// Current mode
						SecondaryMode;			// Mode we can switch to (defined in loadout)
var EPlayerController.eSwitchAttachPart	SwitchingPart;	// When switching, this is the current part

// Display representation of current active mode parts
var EWeaponAttachment	Scope,					// Scope attach (spec varies depending on mode)
						Grip,					// Grip attach  (spec varies depending on mode)
						Stock;					// Stock for sniper

var EWeaponAttachment	ActiveAttach;			// Used attachment
var EWeaponAttachment	SecondaryAttach;		// Secondary chosen in InputState

var EReflexSightAttach	DefaultScope;			// Default zoom

// Possible choices in InputState
var EForegripAttach		ForeGrip;
var ELauncherAttach		Launcher;
var ESniperAttach		Sniper;
var EShotgunAttach		ShotGun;

native(1060) final function SwitchAttachment();
native(1061) final function bool SwitchPart(EPlayerController.eSwitchAttachPart part);
native(1062) final function StepSwitch(int step);
native(1063) final function SetAccuracy();

function PostBeginPlay()
{
	Super.PostBeginPlay();

	Scope = spawn(class'EMainGunScope', self);
	Grip = spawn(class'EMainGunGrip', self);
	Stock = spawn(class'EMainGunStock', self);

	bAffectedByRain = true;
	Scope.bAffectedByRain = true;
	Grip.bAffectedByRain = true;
	Stock.bAffectedByRain = true;

	if (Controller != None && Controller.bRemote)
	{
		FireSingleShotSound = Sound'FisherEquipement.Play_FN2000SingleShot_mn';
		FireAutomaticSound = Sound'FisherEquipement.Play_FN2000InfiniteShot_mn';
		FireAutomaticEndSound = Sound'FisherEquipement.StopGo_FN2000ShotEnd_mn';
	}
}

// ----------------------------------------------------------------------
// Help function
// ----------------------------------------------------------------------
function bool CanSwitchAttach()
{
	return ActiveAttach != None &&
		   SecondaryAttach != None &&
		   ActiveAttach != SecondaryAttach;
}

function bool IsSniperActive()
{
	return ActiveAttach != None && ActiveAttach == Sniper;
}

event EScopeAttachment GetScope()
{
	if (ActiveAttach != None && ActiveAttach == Sniper)
		return Sniper;
	else
		return DefaultScope;

}

function bool Zoom()
{
	return GetScope().Zoom(false);
}

function bool ZoomIn()
{
	return GetScope().ZoomIn();
}

function bool ZoomOut()
{
	return GetScope().ZoomOut();
}

event float GetZoom()
{
	return GetScope().GetZoom();
}

event float GetCurrentZoomLevel()
{
	return GetScope().GetZoomLevel();
}

function SetSniperMode(bool bIsSniping)
{
	local EPlayerController Epc;
	local EScopeAttachment Scope;
	Scope = GetScope();

	Epc = EPlayerController(Controller);

	//log("set sniper mode " @ bIsSniping);
	Scope.ToggleScope(bIsSniping);
	SetAccuracy();

	// if in sniper mode, allow only single fire
	if (bIsSniping)
	{
		if (Controller(owner).pawn.IsPlaying(FireAutomaticSound))
			Controller(owner).pawn.PlaySound(FireAutomaticEndSound, SLOT_SFXNoOcc);
		else if (IsPlaying(FireAutomaticSound))
			PlaySound(FireAutomaticEndSound, SLOT_SFXNoOcc);

		GotoState('s_Selected');
		eROFMode = ROF_Single;

		// Remove fire effect
		FireEffect = None;

		// Reset zoom on enter sniping
		Scope.Zoom(true);
	}
	else
	{
		// Restore fire effect
		FireEffect = default.FireEffect;

		Epc.SetCameraFOV(Epc, Epc.DesiredFOV);
	}

}
event bool IsInScopeMode(out rotator ViewRotation)
{
	return GetScope().GetViewDir(ViewRotation) != eUseViewDir_None;
}

// ----------------------------------------------------------------------
// Launcher specific
// ----------------------------------------------------------------------
function Link(ESecondaryAmmo Ammo)
{
	//log("Linking to:" @ Launcher @ "OldAmmo:" @ Launcher.SecondaryAmmo @ "NewAmmo:" @ Ammo);
	if (Launcher == None)
		log("EMainGun::Link ERROR, can't assign a secondary ammo if launcher is not active");

	if (Launcher.SecondaryAmmo == Ammo)
		return;

	// Will need a reload if new Ammo != old one. If new is None, won't reload in MayReload()
	if (EPlayerController(Controller).m_useTarget && Ammo != None && Launcher.SecondaryAmmo.class != Ammo.class)
		Launcher.bReady = false;
	Launcher.SecondaryAmmo = Ammo;

	if (Ammo == None)
		return;
	Ammo.OwnerGun = self;
	ReloadAttach();
}

// ----------------------------------------------------------------------
// Rate of fire
// ----------------------------------------------------------------------
function bool SwitchROF()
{
	// switch ROF
	//if (IsSniperActive())
	//	return false;

	switch (eROFMode)
	{
		case ROF_Single: eROFMode = ROF_Auto; break;
		case ROF_Auto:	eROFMode = ROF_Single; break;
	}

	return true;
}
function bool IsROFModeAvailable(eRateOfFireMode rof)
{
	switch (rof)
	{
		case ROF_Single:
		case ROF_Auto:
			return true;
		default:
			return false;
	}
}

// ----------------------------------------------------------------------
// Inventory specific
// ----------------------------------------------------------------------
function Select(EInventory Inv)
{
	Super.Select(Inv);

	EPlayerController(Controller).ePawn.PlaySound(Sound'Interface.Play_FisherEquipAutoRifle', SLOT_Interface);

	// Get secondary Ammo
	// if there's already one selected
	if (Inv.BackPackSecSelectedItem != None)
		Link(ESecondaryAmmo(Inv.BackPackSecSelectedItem));
}

function AddedToInventory()
{
	EPlayerController(Controller).MainGun = self;

	Super.AddedToInventory();
}

function bool NotifyPickup(Controller Instigator)
{
	local EPlayerController EPC;

	Super.NotifyPickup(Instigator);

	// Set as Player HandGun
	EPC = EPlayerController(Controller);
	EPC.ePawn.FullInventory.SetSelectedItem(self);
	EPC.SheathWeapon();

	return false;
}

function bool CanAddThisItem(EInventoryItem ItemToAdd)
{
	return ItemToAdd == self;
}

function bool Reload()
{
	local bool SuperReload;
	// Try to reload gun first, if no need to reload or can't reload, try to reload attachment
	SuperReload = Super.Reload();

	if (!SuperReload)
		return ReloadAttach();
}

function bool ReloadAttach()
{
	//log("Reload Attach" @ Controller @ Controller.MayReload() @ ActiveAttach @ ActiveAttach.MayReload());
	if (Controller != None && Controller.MayReload() &&
		ActiveAttach != None && ActiveAttach.MayReload())
	{
		GotoState('s_ReloadingSecondary');
		return true;
	}
}

state s_Firing
{
	function EndState()
	{
		Super.EndState();
		eROFMode = ROF_Single;
	}

	function FireOneBullet(bool bFirstBullet)
	{
		Super.FireOneBullet(bFirstBullet);
		// Recoil
		GetScope().Recoil();
	}
}

state s_Selected
{
	// With sniper active + in zoom mode, Fire calls sniper firing
	function Fire()
	{
		// In Scope mode, Fire becomes AltFire
		if (IsSniperActive() && Sniper.bScopeMode)
			Super.AltFire();
		else
			Super.Fire();
	}
	// If sniper is active, disable AltFire.  Will be called from Fire ONLY in zoom mode
	function AltFire()
	{
		// No AltFire with sniper mode
		if (!GetScope().bScopeMode)
			Super.AltFire();
	}
}

state s_Reloading
{
	function EndState()
	{
		Super.EndState();
		// If Reload animation just finished, check to continue into
		// Attach reloading too
		if (EPlayerController(Controller).bInteraction > 0)
			ReloadAttach();
	}
}

state s_ReloadingSecondary
{
	Ignores Fire, AltFire, Reload;

	function BeginState()
	{
		// Play attachment reload animation
		//log("Reload start");
		ActiveAttach.StepReload(RS_Init);
	}
	function StepReload(int step)
	{
		//log("MainGun StepReload" @ Step);
		if (step == 1)
			ActiveAttach.StepReload(RS_Ammo);
	}
	function AnimEnd(int Channel)
	{
		//Log("MainGun AnimEnd");
		if (Channel == 69)
			ActiveAttach.StepReload(RS_End);
	}
}

state s_Inventory
{
	function BeginState()
	{
		Super.BeginState();
		// Must keep this gun always Visible
		bHidden	= false;
		if (Magazine != None)
			Magazine.bHidden = bHidden;
	}
}

cpptext
{
	// AActor
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();

	virtual FVector GetFireEnd();
	virtual FVector GetFireDirection( const FVector &shotDir );

	virtual void AltFireWeapon();
	virtual void AltFireRecoil();
	virtual void AddAmmo( eBulletType bulletType, INT nbClip=0, INT nbAmmo=0 );
    virtual void RemoveAmmo( eBulletType bulletType, INT nbClip=0, INT nbAmmo=0 );
    virtual void DefaultAmmo( eBulletType bulletType );
	virtual void TransitionCallback( const ePawnTransition &eTransition, const UBOOL &bStart );
	void SetAccuracy();
	void ApplyAttach();
	AEWeaponAttachment* GiveAttach( UClass* c );
	void CreateAttachment( UBOOL bForegrip, UBOOL bLauncher, UBOOL bSniper, UBOOL bShotgun );
    void DestroyAttachment( UBOOL bForegrip, UBOOL bLauncher, UBOOL bSniper, UBOOL bShotgun );
	void SwitchAttachment();
	UBOOL SwitchPart( eSwitchAttachPart part );
	void SetStock( UBOOL bExtract );

	virtual bool GetSecondaryAmmo(int& iCurrentPackAmmo, int& iTotalAmmo);
    bool CanSwitchAttach();
}

defaultproperties
{
    ModeInfos(0)=(ScopeMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN2000_SAM_ReflexSight',GripMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN2000_SAM_Grip')
    ModeInfos(1)=(ScopeMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN2000_SAM_ReflexSight',GripMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN2000_SAM_Launcher')
    ModeInfos(2)=(ScopeMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN2000_SAM_Scope_MK2',GripMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN2000_SAM_Sniper')
    ModeInfos(3)=(ScopeMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN2000_SAM_ReflexSight',GripMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN2000_SAM_Shotgun')
    BulletInfos(0)=(Damage=100,Impulse=50)
    BulletInfos(1)=(Damage=2000,Impulse=1000)
    BulletInfos(2)=(Damage=75,Impulse=50)
    BulletInfos(3)=(DType=DM_Electrocution)
    AttachTag="tagF2000"
    AttachTagSwitch="tagF2000Switch"
    AttachAwayTag="tagF2000Away"
    AttachDATag="tagF2000Draw"
    MagazineTag="tagF2000Mag"
    MagazineTagSwitch="tagF2000MagSwitch"
    AttachTransitionRelPos=(X=-16.000000)
    Category=CAT_MAINGUN
    bPickable=True
}
