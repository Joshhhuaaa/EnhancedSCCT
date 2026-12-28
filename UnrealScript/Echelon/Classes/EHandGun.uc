class EHandGun extends EOneHandedWeapon
	notplaceable
	abstract
	native;

var EWeaponAttachment			Slider;
var StaticMesh					SliderMesh;

// OCP & Jammer light
var EWeaponAttachment			LightGlow;
var StaticMesh					LightGlowMesh;
var Material					LightGlowGreen;

var() bool						bOCPMode;
var() float						fBatteryLife;			// [0..1] for both OCP & Jammer

// OCP mode
var()(OCP) float				fOCPChargeTime,			// OCP charge time
								fOCPDistance;			// OCP max distance
// Jammer mode
var()(Jam) EWeaponAttachment	Jammer;
var()(Jam) StaticMesh			JammerMesh;
var()(Jam) EGameplayObject		JammerTarget;
var()(Jam) float				fJamChargeTime,			// Jammer charge time
								fJamDistance,			// Jammer max distance
								fJamUseTime;			// How long it takes to empty battery
var()(Jam) bool					bJamming;				// use this to know if already started

function Select(EInventory Inv)
{
	Super.Select(Inv);
	EPlayerController(Controller).ePawn.PlaySound(Sound'Interface.Play_FisherEquipPistol', SLOT_Interface);
}

function bool CanAddThisItem(EInventoryItem ItemToAdd)
{
	return ItemToAdd == self;
}

function PostBeginPlay()
{
	Super.PostBeginPlay();

	if (Controller != None && Controller.bRemote)
		FireSingleShotSound = Sound'FisherEquipement.Play_FisherPistolSingleShot_mn';
}

function AddedToInventory()
{
	EPlayerController(Controller).HandGun = self;
	Super.AddedToInventory();
}

function bool NotifyPickup(Controller Instigator)
{
	local EPlayerController EPC;

	Super.NotifyPickup(Instigator);

	// Set as Player HandGun
	EPC = EPlayerController(Controller);
	EPC.ePawn.FullInventory.SetSelectedItem(self);
	EPC.DoSheath();

	return false;
}

// For proto, will change bullet type
function bool SwitchROF()
{
	switch (eROFMode)
	{
		case ROF_Single: eROFMode = ROF_Single; return false;
	}
}
function bool IsROFModeAvailable(eRateOfFireMode rof)
{
	// for proto bullet type hack
	return true;
	// end hack
	switch (rof)
	{
		case ROF_Single:
			return true;
		default:
			return false;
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

state s_Firing
{
	function BeginState()
	{
		Super.BeginState();

		// move slider
		Slider.SetRelativeLocation(Slider.AttachOffset - vect(5, 0, 0));
	}

	function EndState()
	{
		Super.EndState();

		if (AmmoPool.ClipAmmo > 0)
			Slider.SetRelativeLocation(Slider.AttachOffset);
	}
}

state s_Reloading
{
	function EndState()
	{
		Super.EndState();

		if (Slider.RelativeLocation != Slider.AttachOffset)
			Slider.SetRelativeLocation(Slider.AttachOffset);
	}
}

cpptext
{
	PROTECTABLE_FUNCTION virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
	virtual void AltFireWeapon();
	void ProcessTarget( UBOOL bTraceTarget, UBOOL bJustPressed=false );
	virtual void TransitionCallback( const ePawnTransition &eTransition, const UBOOL &bStart );
}

defaultproperties
{
    SliderMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN57_SAM_Slide'
    LightGlowMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN57_SAM_Glow'
    LightGlowGreen=SCX_glow_material'Ingredients_Tex.Weapons_SAM.FN57_SAM_Glow_ONGreen'
    fBatteryLife=1.000000
    fOCPChargeTime=8.000000
    fOCPDistance=10000.000000
    JammerMesh=StaticMesh'Ingredients_obj.Weapons_SAM.FN57_SAM_OCPMK2'
    fJamChargeTime=15.000000
    fJamDistance=10000.000000
    fJamUseTime=10.000000
    BulletInfos(0)=(Damage=100,Impulse=50)
    BulletInfos(1)=(Damage=2000,Impulse=1000)
    BulletInfos(2)=(Damage=75,Impulse=50)
    BulletInfos(3)=(DType=DM_Electrocution)
    AttachTag="tagF57"
    AttachTagSwitch="tagF57Switch"
    AttachAwayTag="tagF57Away"
    MagazineTag="tagF57Mag"
    MagazineTagSwitch="tagF57MagSwitch"
    Category=CAT_GADGETS
    bPickable=True
}
