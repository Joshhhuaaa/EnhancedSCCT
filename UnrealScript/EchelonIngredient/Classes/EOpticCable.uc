class EOpticCable extends EInventoryItem
	notplaceable;

var()   float		    Damping;
var	    rotator		    camera_rotation;
var		rotator			start_rotation;
var		vector			start_location;

var		Actor			SneakedObject;
var     EBaseDoor		Door;
var		ETrapMover		Trap;
var		bool			bAboveTrap;
var		bool			bExitCable;

const valid_range		= 13000;

// same as Normalize for a rotator but for an int only
function int CenterToZero(int v)
{
	v = v & 65535;
	if (v >= 32769)
		v -= 65536;
	return v;
}
function bool CanAddThisItem(EInventoryItem ItemToAdd)
{
	return ItemToAdd == self;
}
function bool IsInRange(int iStart, int iRange, int iCur)
{
	local int iDelta;
	iDelta = CenterToZero(iCur - iStart);
	return Abs(iDelta) < iRange;
}

function GetOpticStart()
{
	local vector X, Y, Z, min, max, BBox;
	SneakedObject.GetBoundingBox(min, max, false);
	BBox = max - min;

	GetAxes(SneakedObject.Rotation, X, Y, Z);

	if (Door != None)
	{
		// switch Y angle
		if (Door.GetLocationSide(Controller.Pawn.Location) != eSide_Front)
			Y = -Y;

		// SneakedObject center point
		start_location = SneakedObject.Location + (min >> SneakedObject.Rotation) + ((BBox / 2.f) >> SneakedObject.Rotation);
		// X @ half way in center of SneakedObject.
		// Y @ on the side
		start_location += Y * (BBox.y / 2.f) * 1.5f;	// 2 to prevent being in SneakedObject.
		// Z @ at the bottom of the SneakedObject
		start_location -= Z * ((BBox.z / 2.f) - 5.f); // -5 prevents being in floor

		camera_rotation = Rotator(Y);
		camera_rotation.Pitch += 4500;
		start_rotation.yaw	= CenterToZero(camera_rotation.yaw);
	}
	else if (Trap != None)
	{
		bAboveTrap = (Controller.Pawn.Location.Z > Trap.Location.Z);

		// Trap center point
		start_location = Trap.Location + (min >> Trap.Rotation) + ((BBox / 2.f) >> Trap.Rotation);

		if (bAboveTrap)
		{
			start_location.z -= 10.f;
			camera_rotation = Rotator(-Z);
			// Camera rotation
			camera_rotation.roll += 65535 / 2;
			camera_rotation.Pitch -= 65535 / 24;
		}
		else
		{
			if (Controller.GetStateName() == 's_NarrowLadder')
				start_location.z += 65.f;
			camera_rotation = Rotator(Z);
			// Camera rotation
			camera_rotation.roll -= 65535 / 2;
			camera_rotation.Pitch += 65535 / 24;
		}

		start_rotation.pitch	= CenterToZero(camera_rotation.pitch);
		start_rotation.yaw		= CenterToZero(camera_rotation.yaw);
	}
	else
		log("PROBLEM IN OPTICCABLE");
}

function DoExit()
{
	bExitCable = true;
}

state s_Sneaking
{
	function BeginState()
	{
		local EPlayerController EPC;
		EPC = EPlayerController(Controller);

		bExitCable = false;

		//log("[OpticCable::BeginState] s_Sneaking");

		// Get current interacted with object
		if (EPC.Interaction.Owner.bIsTrapMover)
		{
			SneakedObject = EPC.Interaction.Owner;
			Trap = ETrapMover(SneakedObject);
		}
		else
		{
			SneakedObject = EPC.Interaction.Owner.Owner;
			if (SneakedObject.IsA('ESwingingDoor'))
				Door = EBaseDoor(SneakedObject);
			else
				Door = None;
		}

		// Setup player controller
		EPC.ChangeView(ePlayerView_OpticCable);
		EPC.backupRotation	= EPC.Rotation;
		EPC.m_camera.GoToState('s_Fixed');

		// Get Start_location & rotation
		GetOpticStart();
		// Camera location
		EPC.SetLocation(start_location);
		// Camera rotation
		EPC.SetRotation(camera_rotation);
		EPC.eFishEyeState = eFishEyeType_Optic;

		PlaySound(Sound'FisherEquipement.Play_CamEspionRun', SLOT_SFX);
		EPC.EnableViewSharingInteraction();
	}

	function EndState()
	{
		local EPlayerController EPC;
		EPC = EPlayerController(Controller);

		//log("[OpticCable::EndState] s_Sneaking");

		// Setup player controller
		EPC.Goggle.SynchGoggleStatus();
		EPC.RestoreView(ePlayerView_OpticCable);
		EPC.SetRotation(EPC.backupRotation);
		EPC.m_camera.GoToState('s_Following');

		EPC.eFishEyeState = eFishEyeType_None;
		SneakedObject = None;
		Door = None;
		Trap = None;
	}

	function Tick(float deltaTime)
	{
		local Rotator			previous_rotation, delta, noised_rotation;
		local float				delta_damping;
		local int				clamped_yaw, clamped_pitch;
		local bool				bTemp;
		local EPlayerController EPC;
		EPC = EPlayerController(Controller);

		// Prevent setting controller rotation when EndState has been called
		if (SneakedObject == None)
			return;

		// keep this for rumble
		previous_rotation = camera_rotation;

		if (Door != None)
		{
			// give rotationnary cable movement
			delta_damping	= EPC.aTurn * Damping;
			clamped_yaw		= camera_rotation.yaw;
			clamped_yaw	   += delta_damping;
			clamped_yaw		= CenterToZero(clamped_yaw);

			//Log("start[" $ start_rotation.yaw $ "] range[" $ 65535 / 4 $ "] clamped_yaw[" $ clamped_yaw $ "] IsInRange" @ IsInRange(start_rotation.yaw, 65535 / 4, clamped_yaw));
			if (IsInRange(start_rotation.yaw, valid_range, clamped_yaw))
			{
				camera_rotation.yaw	   =  clamped_yaw;
				camera_rotation.Roll   += delta_damping;

				noised_rotation			= camera_Rotation;
				noised_rotation.Roll   += (FRand() - 0.5) * delta_damping / 2;
				noised_rotation.Yaw    += (FRand() - 0.5) * delta_damping / 2;
			}
			else
				noised_rotation			= camera_rotation;
		}
		else if (Trap != None)
		{
			delta_damping		= Epc.aLookUp * Damping * 1.5;	//1.5 adjust the speed faster

			clamped_pitch		= camera_rotation.pitch;
			clamped_pitch	   += delta_damping;
			clamped_pitch		= CenterToZero(clamped_pitch);

			clamped_yaw		    = camera_rotation.yaw;
			clamped_yaw	       += Epc.aTurn * Damping * 2;		//2 adjust the speed faster
			clamped_yaw	 	    = CenterToZero(clamped_yaw);

			//Log("start[" $ start_pitch $ "] range[" $ valid_range $ "] clamped_pitch[" $ clamped_pitch $ "] IsInRange" @ IsInRange(start_pitch, valid_range, clamped_pitch));
			//Log("delta_damping[" $ delta_damping $ "] lookup[" $ Epc.aLookUp $ "] Damping[" $ Damping $ "]");
			bTemp = false;
			if (bAboveTrap)
			{
				if (((delta_damping < 0) && IsInRange(start_rotation.pitch, valid_range, clamped_pitch))
					|| ((delta_damping > 0) && (start_rotation.pitch - clamped_pitch >= 65535 / 24)))
					bTemp = true;
			}
			else
			{
				if (((delta_damping > 0) && IsInRange(start_rotation.pitch, valid_range, clamped_pitch))
					|| ((delta_damping < 0) && (clamped_pitch - start_rotation.pitch >= 65535 / 24)))
					bTemp = true;
			}
			if (bTemp)
			{
				camera_rotation.pitch   =  clamped_pitch;
				camera_rotation.yaw     =  clamped_yaw;

				noised_rotation			= camera_Rotation;
				noised_rotation.Pitch  += (FRand() - 0.5) * 100;
				noised_rotation.Yaw    += (FRand() - 0.5) * 100;
			}
			else if (Epc.aTurn != 0)
			{
				camera_rotation.yaw     =  clamped_yaw;

				noised_rotation			= camera_Rotation;
				noised_rotation.Pitch  += (FRand() - 0.5) * 100;
				noised_rotation.Yaw    += (FRand() - 0.5) * 100;
			}
			else
				noised_rotation			= camera_rotation;
		}

		// Motor rumble
		delta = previous_rotation - camera_rotation;
		if (delta != Rot(0, 0, 0))
		{
			//log("rumble " $ delta.pitch $ " " $ delta.yaw $ " " $ damping $ " " $ (FMax(Abs(delta.pitch), Abs(delta.yaw)) / Damping) * 0.25 + 0.1);
			EPC.RumbleVibrate(0.07f, FClamp((FMax(Abs(delta.pitch), Abs(delta.yaw)) / Damping) * 0.25 + 0.1, 0.0f, 0.25f), 0.0);
		}

		// Exit condition
		if (EPC.bDuck != 0 || bExitCable || EPC.aFire != 0)
		{
			bExitCable = false;
			EPC.bDuckHold = 0;

			// Setup occlusion
			if (Door != None)
			{
				EDoorInteraction(EPC.Interaction).TargetParam = 1.0f;
				EDoorInteraction(EPC.Interaction).OccFading = true;
			}

			GotoState('');
			EPC.Interaction.PostInteract(EPC);
			return;
		}
		if (EPC.ePawn.Health <= 0)
		{
			GotoState('');
			return;
		}

		// control Camera
		EPC.SetRotation(noised_rotation);
	}
}

defaultproperties
{
    Damping=1000.000000
    camera_rotation=(Pitch=0,Yaw=0,Roll=0)
    start_rotation=(Pitch=0,Yaw=0,Roll=0)
    start_location=(X=0.000000,Y=0.000000,Z=0.000000)
    ItemName="OpticCable"
    Category=CAT_PERMANENT
    StaticMesh=None
}
