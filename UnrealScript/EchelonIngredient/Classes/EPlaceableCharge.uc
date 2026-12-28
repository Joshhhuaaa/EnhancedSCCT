class EPlaceableCharge extends EGameplayObject
	notplaceable
	abstract
	native;

var EPlayerController epc;

native(2091) final function CalculatePosition();

state s_PawnPlacement
{
	function Timer()
	{
		//log("Timer" @ Interaction @ epc);
		if (epc != None)
			Interaction.PostInteract(epc);
		//EGameplayObject(Base).DestroyObject();
		DestroyObject();
	}

QuickCheck:
	// Should never fail if CheckWallInFront was valid
	Stop;

PlaceOnWall:
	// Find real spot for actual placement
	CalculatePosition();
	// Remove controller here
	epc = None;
	// Add to changed actor list from player only
	Level.AddChange(self, AI_CHANGED_WALLMINE);
	// Start activation timer
	if (ExplosionComponent.ExplodeTimer > 0)
	{
		SetTimer(ExplosionComponent.ExplodeTimer, false);
	}
}

cpptext
{
	virtual void PostBeginPlay();
	void CalculatePosition();
}

defaultproperties
{
    bUseCollision=False
}