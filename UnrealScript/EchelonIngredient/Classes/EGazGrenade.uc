class EGazGrenade extends ESecondaryAmmo
	native;

var	XGazParticle	Gaz;
var bool bUsedUp;
var EDetect DetectionZone;

const gazRadius = 400;
const gazEmitterIdx = 0;


state s_Flying
{
	function BeginState()
	{
		Super.BeginState();
		Level.AddTotals(GST_numFireGazGrenade, 1);

		//detection volume
		DetectionZone = Spawn(class'EDetect', self);

		// May go flying if it takes damage from an explosion
		// In this case, remove interaction
		ResetInteraction();
		// No pickup once thrown
		bPickable = false;

		if (!bUsedUp)
			SetTimer(3, false);
	}

	function EndState()
	{
		DetectionZone.Destroy();
	}

	function Timer()
	{
		local float ratio;
		local Pawn damageInstigator;
		local Epawn P;
		local int damage;
		if (Gaz == None)
		{
			bUsedUp = true;

			PlaySound(Sound'FisherEquipement.Play_StickyCamGas', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f);
			AddSoundRequest(Sound'FisherEquipement.Stop_StickyCamGas', SLOT_SFX, 2.5f);
			MakeNoise(GetSoundRad(60.0f), AI_HEAR_GAZ, Location, Owner);

			Gaz = spawn(class'XGazParticle', self, , Location + vect(2, 0, 0));
			Gaz.SetBase(self);

			SetTimer(0.2f, true);
			return;
		}

		if (Gaz.Emitters.Length == 0 || Gaz.Emitters[gazEmitterIdx].MaxParticles == 0)
			return;

		if (Controller != None)
			damageInstigator = Controller.Pawn;

		ratio = float(Gaz.Emitters[gazEmitterIdx].LivingParticles) / Gaz.Emitters[gazEmitterIdx].MaxParticles;
		ratio = fclamp(ratio * 3.f, 0.f, 1.f);
		//log("gaz ratio" @ ratio @ Gaz.Emitters[gazEmitterIdx].LivingParticles @ Gaz.Emitters[gazEmitterIdx].MaxParticles);
		ForEach VisibleCollidingActors(class'EPawn', P, ratio * gazRadius)
		{
			//log("Hitting p" @ p);
			if (P.bIsPlayerPawn)
				damage = 3;
			else
				damage = 0;
			P.TakeDamage(damage, damageInstigator, P.Location, Vect(0, 0, 0), Vect(0, 0, 0), DM_Gas);
		}
	}
}

function LostChild(Actor Other)
{
	if (Other == Gaz)
		GotoState('s_Dying');
}

function Select(EInventory Inv)
{
	Super.Select(Inv);
	EPlayerController(Controller).ePawn.PlaySound(Sound'Interface.Play_FisherEquipSpMunition', SLOT_Interface);
}

defaultproperties
{
    eAmmoType=ESECT_LowVelocity
    ItemName="GazGrenade"
    bShareable=True
    Restitution=0.100000
    bIsProjectile=True
    StaticMesh=StaticMesh'Ingredients_obj.Equipment_SAM.20mmCS_SAM'
    SoundRadiusSaturation=1000.000000
}
