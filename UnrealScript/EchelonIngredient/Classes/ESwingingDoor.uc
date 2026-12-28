class ESwingingDoor extends EBaseDoor
	NoAutoLoad // picklock system spawn on Init interact of DoorInteraction!
	native;

enum eHandleType
{
	SWHT_Normal,
	SWHT_NormalFixed,
	SWHT_PushBar,
	SWHT_None,
};

var(Door)(Handle)	StaticMesh		HandleMesh;
var(Door)(Handle)	eHandleType		HandleType;
var(Door)(Swinging)	Rotator			FrontRotation;
var(Door)(Swinging)	Rotator			BackRotation;
var(Door)(Swinging)	bool			NoOpticCable,
									NoStealthOpening;

var(Door)(LockPick)	stPickLockInfo		PickLockSetting;
var(Door)(LockPick) eDoorSide			LockPickRestriction;	// Default eSide_None = No restriction

var					EGameplayObject		PrimDockStation,
										SecDockStation;

var	EKnob		Handle;
var StaticMesh	PrimDockMesh,
				SecDockMesh;
var bool		ToggledByNpc;

// Unlocks a door .. done from pick lock
native(1095) final function bool IsLinked();
native(1096) final function bool CheckEncroachedObject(Actor Other);

event HavokBump(actor other, vector hitVelocity, vector hitLocation)
{
	local vector pStart, pEnd, moveDir, hitDir;
	local EPawn p;

	if (other != None && other.bIsPawn && bInterpolating)
	{
		pStart = Location + (vect(30.0, 0, 0) >> OldRot);
		pEnd = Location + (vect(30.0, 0, 0) >> Rotation);
		moveDir = pEnd - pStart;
		hitDir = hitLocation - pEnd;

		if ((moveDir dot hitDir) > 0.0)
		{
			if (beeingBashed)
				NumBump = MAXNUMBUMP; // will force to turn off ragdolls collision
			else
				Super.HavokBump(other, hitVelocity, hitLocation);

			p = EPawn(other);
			moveDir = Normal(moveDir) * 4000.0;
			// need to push the ragdoll away from the door
			p.ApplyHavokImpulse(0, moveDir);
			p.ApplyHavokImpulse(1, moveDir);
			p.ApplyHavokImpulse(2, moveDir);
			p.ApplyHavokImpulse(3, moveDir);
		}
	}
}

function bool EncroachingOn(actor Other)
{
	local bool bIgnoreOther;
	// Check for kick door opening
	bIgnoreOther = CheckEncroachedObject(Other);

	//log("Other: " $ Other $ " bIgnoreOther: " $ bIgnoreOther $ " eStatus: " $ eStatus $ " Physics: " $ Physics $ " bInterpolating: " $ bInterpolating);

	if (bIgnoreOther)
		return false;
	// Stealth mode
	if (eStatus == DST_Opening && Physics == PHYS_Trailer && !bInterpolating)
		return true;

	if (eStatus == DST_Opening)
	{
		if (Other.bIsNPCPawn)
			EAIPawn(Other).BumpedByDoor(self);
		return Super.EncroachingOn(Other);
	}
	else if (bInterpolating)
	{
		Leader.MakeGroupStop();
	}

	return true;
}

//------------------------------------------------------------------------
// Description
//		Movement abortion need to inform Controller
//------------------------------------------------------------------------
function MakeGroupReturn(Actor Other)
{
	if (EDoorInteraction(Handle.Interaction).MyOpener != None)
		EDoorInteraction(Handle.Interaction).MyOpener.EndEvent();
	Super.MakeGroupReturn(Other);
}

// This prevents a door being stealth opened to change Instigator while someone else shoots on it.
// This should be changed by a Pawn* stealthOpener in the door set in InitInteract Stealth and removed in PostInteract.
// Should be changed in ::physTrailer and ::checkEncroachedObject to compare other to stealthOpener
function TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector HitNormal, vector Momentum, EDamageType DamageType, optional int PillTag)
{
	local Pawn oldInstigator;
	oldInstigator = Instigator;
	Super.TakeDamage(Damage, EventInstigator, Hitlocation, HitNormal, momentum, DamageType, PillTag);
	Instigator = oldInstigator;
}

event SetDefaults()
{
	Super.SetDefaults();

	if (PrimDockMesh == None)
		PrimDockMesh = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_Dock_Prm", class'StaticMesh'));

	if (SecDockMesh == None)
		SecDockMesh = StaticMesh(DynamicLoadObject("Ingredients_Obj.KeyPad.SCX_KeyPad_Dock_Sec", class'StaticMesh'));

	if (HandleMesh == None)
		HandleMesh = StaticMesh(DynamicLoadObject("Ingredients_Obj.Door.TestDoorHandle", class'StaticMesh'));
}

cpptext
{
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	virtual void physTrailer(FLOAT DeltaTime);
	virtual void CheckForErrors();
#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif

	UBOOL IsLinked();
	FLOAT GetOpeningFactor(UBOOL DontCheckOther = false);
	void UpdateOpeners();
	void UpdateDock( AEGameplayObject **dock, UStaticMesh *mesh, UBOOL bPrimary );
	FLOAT GetRelativeZ();

	void SetOpeningDirection( AActor *other );
	virtual void Unlock();
	virtual void TurnHandle( AEPawn *pawn, UBOOL bOpen );
	virtual void OpenerChanged( UBOOL bFrontOpener );
	virtual void ForceStatus( const eDoorStatus &status, const eDoorSide &side = eSide_None );
	virtual FRotator GetOpenedRotation( const eDoorSide &side );
	virtual void DoOpen();
	virtual void DoClose();
	virtual void FinishedClosing();
	virtual AEInteractObject* GetInteraction( APawn *pawn );
	virtual void GetActions( APawn *pawn, stDoorAction &op, stDoorAction &st, stDoorAction &ba, stDoorAction &br, stDoorAction &cl, stDoorAction &pi, stDoorAction &opt );
	virtual void Toggle( UBOOL b );
	virtual void OpenerTrigger( AEDoorOpener *other, APawn *instigator );
	virtual UBOOL CanGetInteraction( APawn *pawn );
    virtual UBOOL CollectStaticMeshes(TArray<UStaticMesh*> &, const FZoneBits *_zonebits);
}

defaultproperties
{
    FrontRotation=(Pitch=0,Yaw=-16384,Roll=0)
    BackRotation=(Pitch=0,Yaw=16384,Roll=0)
    PickLockSetting=(Combinaison[0]=PL_UpLeft,Combinaison[1]=PL_UpLeft,Combinaison[2]=PL_UpLeft,Combinaison[3]=PL_UpLeft,Combinaison[4]=PL_UpLeft,Combinaison[5]=PL_UpLeft,TimePerQuadrant=1.000000,TiltPerQuadrant=2,MoveThreshold=0.300000)
    DoorType=DTY_Swinging
    bDynamicAvoidance=True
}
