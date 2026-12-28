class EAmmo extends EGameplayObject;

var(Ammo) int			Ammo;
var(Ammo) eBulletType	Type;

function EWeapon GetAmmoWeapon(EPlayerController EPC);

function BeginPlay()
{
	Super.BeginPlay();

	// These should not exist in Silent (Elite) mode
	if (Level.m_eMissionMode == EMISSIONMODE_SILENT || Level.m_eMissionDifficulty == EMISSIONDIFFICULTY_ELITE) // Joshua - Solo Elite
		Destroy();
}

function bool NotifyPickup(Controller Instigator)
{
	local EPlayerController EPC;
	EPC = EPlayerController(Instigator);
	if (EPC == None || GetAmmoWeapon(EPC) == None)
	{
		Throw(Instigator, Vect(0, 0, 0));
		return false;
	}

	//Log("Was" @ Ammo @ GetAmmoWeapon(EPC).Ammo);
	GetAmmoWeapon(EPC).AddAmmo(Type, 0, Ammo);
	Ammo = 0;

	//Log("Is" @ Ammo @ GetAmmoWeapon(EPC).Ammo);
	EPC.SendTransmissionMessage(Localize("GameplayObject", string(ObjectName), "Localization\\HUD") $ Localize("Transmission", "PickUp", "Localization\\HUD"), TR_NONE);

	if (Ammo <= 0)
		Destroy();
	else
		Throw(Instigator, Vect(0, 0, 0));

	return true; // no go in hand
}

function ProcessUseItem();

defaultproperties
{
    bPickable=True
    bDamageable=False
}