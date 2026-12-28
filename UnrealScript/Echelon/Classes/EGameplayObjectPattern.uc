class EGameplayObjectPattern extends EGameplayObject;

var() bool	bCanTakeDamage;

function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
{
	// call normal Trigger
	Super.Trigger(Other, EventInstigator, EventID);
	// call Super.TakeDamage since the current one is disabled
	Super.TakeDamage(100, EventInstigator, vect(0, 0, 0), vect(0, 0, 0), vect(0, 0, 0), DM_None);
}

function TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector HitNormal, vector Momentum,
					 EDamageType DamageType, optional int PillTag)
{
	if (bCanTakeDamage)
		Super.TakeDamage(Damage, EventInstigator, HitLocation, HitNormal, Momentum, DamageType, PillTag);
}

defaultproperties
{
    ChangeListWhenDamaged=False
}