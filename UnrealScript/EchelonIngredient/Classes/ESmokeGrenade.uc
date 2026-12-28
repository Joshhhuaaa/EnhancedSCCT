class ESmokeGrenade extends EInventoryItem
	native;

var	XSmokeCloud		Smoke;
var bool			bUsedUp;
var EVolumeTrigger	DetectionVolume;
var float			fRatio;
var float			fSmokeRadius;

const smokeEmitterIdx = 1;

function Destroyed()
{
	Super.Destroyed();
	if (DetectionVolume != None)
		DetectionVolume.Destroy();
}

state s_Flying
{
	function BeginState()
	{
		Super.BeginState();
		// May go flying if it takes damage from an explosion
		// In this case, remove interaction
		ResetInteraction();
		// No pickup once thrown
		bPickable = false;
		SetTimer(3, false);
	}

	function Timer()
	{
		local EGameplayObject S;

		if (!bUsedUp)
		{
			bUsedUp = true;

			PlaySound(Sound'FisherEquipement.Play_GasGrenadeExplosion', SLOT_SFX);
			AddSoundRequest(Sound'FisherEquipement.Stop_GasGrenadeExplosion', SLOT_SFX, 4.0f);

			// Setup smoke
			Smoke = spawn(class'XSmokeCloud', self, , Location + (vect(2, 0, 0) >> Rotation));
			Smoke.SetBase(self);

			// Activate detection zone
			DetectionVolume = spawn(class'EVolumeTrigger', self);
			DetectionVolume.ColFlagNPCVision = ECF_Block;
			DetectionVolume.RepeatTriggerTime = 0.f;

			Level.AddChange(self, AI_SEE_SMOKE);
			SetTimer(0.2f, true);
			return;
		}

		if (Smoke.Emitters.Length == 0 || Smoke.Emitters[smokeEmitterIdx].MaxParticles == 0)
			return;

		fRatio = float(Smoke.Emitters[smokeEmitterIdx].LivingParticles) / Smoke.Emitters[smokeEmitterIdx].MaxParticles;
		fRatio = fclamp(fRatio * 5.f, 0.f, 1.f);

		//log("smoke ratio" @ fRatio @ Smoke.Emitters[smokeEmitterIdx].LivingParticles @ Smoke.Emitters[smokeEmitterIdx].MaxParticles);
		//log("DetectionVolume Radius: " $ (fRatio * fSmokeRadius));

		DetectionVolume.SetCollisionSize(fRatio * fSmokeRadius, fRatio * fSmokeRadius);
		ForEach VisibleCollidingActors(class'EGameplayObject', S, fRatio * fSmokeRadius)
		{
			if (S.IsA('ESprinkler'))
			{
				//log("Hitting s" @ S);
				S.TakeDamage(2, Controller.Pawn, S.Location, Vect(0, 0, 0), Vect(0, 0, 0), DM_Gas);
			}
		}
	}
}

function LostChild(Actor Other)
{
	Super.LostChild(Other);
	if (Other == Smoke)
	{
		RemoveChangedActor();
		DetectionVolume.Destroy();
		DetectionVolume = None;
		GotoState('s_Dying');
	}
}

function Select(EInventory Inv)
{
	Super.Select(Inv);
	EPlayerController(Controller).ePawn.PlaySound(Sound'Interface.Play_FisherEquipFragGrenade', SLOT_Interface);
}

cpptext
{
	virtual EValidToActorReturn ValidToActor(AActor* actor, INT currentStep=0, UBOOL bCheckLuminosity=true, INT* NextStep=NULL );
	UBOOL CheckProjectionPoint( AActor* actor, FVector& end, FVector& start );
}

defaultproperties
{
    fSmokeRadius=300.0000000
    ItemName="SmokeGrenade"
    PackQuantity=2
    bShareable=True
    BounceNoiseAttenuation=0.6000000
    BounceSound=Sound'SCX_ThrowObject.Play_random_Sfx_GazGrenade_Imp'
    HitNoiseRadius=750.0000000
    bIsProjectile=True
    StaticMesh=StaticMesh'Ingredients_obj.Equipment_SAM.GrenadeSmoke_SAM'
    CollisionRadius=4.0000000
    CollisionHeight=3.0000000
    Mass=25.0000000
}