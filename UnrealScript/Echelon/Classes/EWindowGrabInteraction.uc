class EWindowGrabInteraction extends EInteractObject placeable;

var EPawn currentNPC;

function PostBeginPlay()
{
	SetCollisionSize(35, 87.5);
}

function bool IsAvailable()
{
	local EAIPawn target;
	local vector flatoffset;
	local float verticalOffset;

	currentNPC = None;
	if ((VSize(Location - InteractionPlayerController.Pawn.Location) < 20.0))
	{
		foreach CollidingActors(class'EAIPawn', target, 300.0)
		{
			flatoffset = target.Location - InteractionPlayerController.Pawn.Location;
			flatoffset.Z = 0;
			verticalOffset = target.Location.Z - InteractionPlayerController.Pawn.Location.Z;
			if (target.bIsCrouched)
				verticalOffset += target.StandHeight - target.CrouchHeight;

			if (((Normal(flatoffset) dot Vector(InteractionPlayerController.Pawn.Rotation)) > 0.8) &&
				(verticalOffset > 200.0) &&
				(verticalOffset < 215.0) &&
				(VSize(flatoffset) < 100.0))
			{
				currentNPC = target;
				return true;
			}
		}
	}
	return false;
}

function string	GetDescription()
{
	return Localize("Interaction", "NpcZone1", "Localization\\HUD");
}

function SetInteractLocation(Pawn InteractPawn)
{
	InteractPawn.m_locationStart = InteractPawn.Location;
	InteractPawn.m_orientationStart = InteractPawn.Rotation;
	InteractPawn.m_locationEnd = Location;
	InteractPawn.m_orientationEnd = Rotation;
}

function InitInteract(Controller Instigator)
{
	Super.InitInteract(Instigator);

	if (currentNPC != None)
	{
		Instigator.Interaction = self;
		Instigator.GotoState(, 'HollyWow01');
		EPlayerController(InteractionPlayerController).bInTransition = true;
		EPlayerController(InteractionPlayerController).m_AttackTarget = currentNPC;

		if ((Vector(InteractionPlayerController.Pawn.Rotation) dot Vector(currentNPC.Rotation)) < 0.0)
			currentNPC.AInertTrans = 'GrabStAlRail';
		else
			currentNPC.AInertTrans = 'GrabStAlRail2';

		currentNPC.BodyFallType = BF_Speed;
		currentNPC.InertSleep = 0.95;
		currentNPC.TakeDamage(2000, Instigator.Pawn, currentNPC.Location, vect(0, 0, 0), vect(0, 0, 0), DM_Knock);
	}
}

defaultproperties
{
    iPriority=1000
    bExclusive=False
    bDirectional=True
    CollisionRadius=35.0000000
    CollisionHeight=87.5000000
}