class ESlidingDoor extends EBaseDoor
	native;

var(Door)(Sliding) vector	SlideOffset;
var(Door)(Sliding) bool		bForceStand;
var Actor					ZoneBackup;

event HavokBump(actor other, vector hitVelocity, vector hitLocation)
{
	local vector moveDir, hitDir;

	if (other != None && other.bIsPawn && bInterpolating && (eStatus == DST_Closing))
	{
		moveDir = Location - OldPos;
		hitDir = hitLocation - Location;

		if ((moveDir dot hitDir) > 0.0)
			Super.HavokBump(other, hitVelocity, hitLocation);
	}
}

function PostBeginPlay()
{
	Super.PostBeginPlay();
	ZoneBackup = Region.Zone;
}

// Used for BumpOpenTimed doors linked (kal1) and Elevator doors.
function MakeGroupReturn(Actor Other)
{
	Super.MakeGroupReturn(Other);

	//Log(name $ " MakeGroupReturn" @ bSlave @ LinkedDoor @ LinkedDoor.bSlave);

	if (LinkedDoor != None && Other != LinkedDoor && !LinkedDoor.bSlave)
	{
		// Prevents recursion
		LinkedDoor.bSlave = true;
		LinkedDoor.MakeGroupReturn(self);
		LinkedDoor.bSlave = false;
	}
}

function StayOpen()
{
	GotoState(, 'Sleep');
}

cpptext
{
	virtual void PostBeginPlay();
#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif

	virtual void DoOpen();
	virtual void FinishedClosing();
	virtual AEInteractObject* GetInteraction( APawn *pawn );
	virtual void GetActions( APawn *pawn, stDoorAction &op, stDoorAction &st, stDoorAction &ba, stDoorAction &br, stDoorAction &cl, stDoorAction &pi, stDoorAction &opt );
	virtual void OpenerTrigger( AEDoorOpener *other, APawn *instigator );
	virtual UBOOL CanDoTrigger( AActor *other, APawn *instigator );
	FLOAT GetOpeningFactor(UBOOL DontCheckOther = false);
	AActor* GetZone();
}

defaultproperties
{
    SlideOffset=(X=-128.000000,Y=0.000000,Z=0.000000)
    StayOpenTime=4.000000
    DoorType=DTY_Sliding
}
