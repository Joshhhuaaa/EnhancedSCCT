/*************************************************************

Revive another player

**************************************************************/

class ECoopRevive extends ECoopInteractObject
	native;

var bool bReviveTimerRunning;

// Just to be sure nothing gets called.
function Touch(actor Other);
function UnTouch(actor Other);
function Tick(float DeltaTime);

function SetInteractLocation(Pawn InteractPawn)
{
	local vector peerPelvis, peerSpine, X, Y, Z, PelvisToSpine;
	local EPawn lPawn;

	lPawn = EPawn(InteractPawn);
	lPawn.m_orientationStart	= lPawn.Rotation;
	lPawn.m_locationStart		= lPawn.Location;

	/* get the nearest bone (pelvis or spine) */
//	EPlayerController(PeerPC).EPawn.GetPelvinSpineOrigin(peerPelvis, peerSpine);

//	PelvisToSpine = peerSpine - peerPelvis;
//	GetAxes(rotator(PelvisToSpine), X, Y, Z);
//	lPawn.m_orientationEnd		= rotator(PelvisToSpine);
//	lPawn.m_locationEnd			= peerPelvis - X * lPawn.CollisionRadius - Y * lPawn.CollisionRadius;
	lPawn.m_orientationEnd = Rotator(PeerPC.Pawn.Location - InteractPawn.Location);
	lPawn.m_locationEnd = lPawn.m_locationStart;

}

cpptext
{
	virtual void PostBeginPlay();
	virtual UBOOL IsAvailable();
	virtual void GetDescription( TArray<FstInteractionInfo>& actions, APlayerController *epc = NULL );
	virtual void InitInteract( AController *instigator, BYTE actionIdx );
	virtual void Interact( AController *instigator );
	virtual void PostInteract( AController *instigator );
	virtual UBOOL IsValidCoopInteraction();
}

defaultproperties
{
    IsMaster=True
    JumpState="s_coopRevive"
    MasterAnimation(0)="CoopHealStNmBg0"
    MasterAnimation(1)="CoopHealStNmBg0_Alt"
    iPriority=5000
    bUseCollision=False
}