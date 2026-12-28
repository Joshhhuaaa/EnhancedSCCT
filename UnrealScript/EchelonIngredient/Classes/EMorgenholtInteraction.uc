class EMorgenholtInteraction extends EInteractObject;

var() name	MorgenholtPatternID, MorgenholtShootLabel, MorgenholtDigLabel;

function Trigger(Actor Other, Pawn EventInstigator, optional name EventID)
{
	Super.Trigger(Other, EventInstigator, EventID);
	//log("TRIGGER" @ MorgenholtShootLabel @ MorgenholtPatternID @ MorgenholtShootLabel);
	if (EventID == 'EVENT_MorgenholtDamage')
		EchelonLevelInfo(Level).SendPatternEvent(MorgenholtPatternID, MorgenholtShootLabel);
}

function bool IsAvailable()
{
	local vector PawnDir, OwnerDir;
	local float fDot;
	PawnDir		= InteractionPlayerController.Pawn.Location;
	PawnDir.Z	= Owner.Location.Z;
	PawnDir		= Normal(PawnDir - Owner.Location);
	OwnerDir	= vector(Owner.Rotation);
	fDot		= OwnerDir dot PawnDir;
	if (fDot < 0.7f)
		return false;

	return Super.IsAvailable();
}

function string GetDescription()
{
	return Localize("Interaction", "Morgenhault", "Localization\\HUD");
}

function InitInteract(Controller Instigator)
{


	// Hardcoded
	EchelonLevelInfo(Level).SendPatternEvent(MorgenholtPatternID, MorgenholtDigLabel);

	Instigator.Interaction = self;
	Instigator.GotoState('s_SaveMorgenholt');
	//Log("s_SaveMorgenholt");

}

function PostInteract(Controller Instigator)
{
	Destroy();
}

function SetInteractLocation(Pawn InteractPawn)
{
	local vector MovePos, X, Y, Z;
	local EPawn InteractEPawn;
	InteractEPawn = EPawn(InteractPawn);

	MovePos = Owner.ToWorld(vect(73, -4, 0));
	GetAxes(Owner.Rotation, X, Y, Z);
	AdjustPawnPosition(InteractPawn, MovePos);
	InteractEPawn.m_orientationEnd	= Rotator(-X);
}

defaultproperties
{
    MorgenholtPatternID="Communications"
    MorgenholtShootLabel="MorgenholtShoot"
    MorgenholtDigLabel="MorgenholtInteraction"
}