// Havok Hinge constraint. This enforces a postional constraint
// about the pivot and reduces the freedom of the object further
// by only allowing rotation about the given primary axis.

class EHkHingeConstraint extends EHkConstraint
	native;

#exec Texture Import File=Textures\Echelon\S_HkHingeConstraint.pcx Name=S_HkHingeConstraint Mips=Off MASKED=1 NOCONSOLE
#exec Texture Import File=Textures\Echelon\S_HkLimitedHingeConstraint.pcx Name=S_HkLimitedHingeConstraint Mips=Off MASKED=1 NOCONSOLE

cpptext
{
#ifdef UNREAL_HAVOK
	virtual bool HavokInitActor(UBOOL forceEditor = false);
	virtual void UpdateConstraintDetails();
	void UpdateMotor();
#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif
#endif
}

var(HavokConstraint) enum EHavokHingeType
{
	HKH_Normal,
	HKH_Motorized,  // keep the desired Vel
	HKH_Controlled  // acieve the desired angle (A or B depending on the hkUseDesiredAngleB flag
} hkHingeType;

var(HavokConstraint)(Motor) enum EHavokHingeMotorType
{
	HKHM_SpringDamper,  // simple motor
	HKHM_Blending // implicit spring damper.
} hkHingeMotorType;

// Motorized hinge
var(HavokConstraint)(Motor) bool hkMotorActive;
var(HavokConstraint)(Motor) float hkDesiredAngVel; // 65535 = 1 full rotation per second
var(HavokConstraint)(Motor) float hkMaxForce; // 0 == no max
var(HavokConstraint)(Motor) float hkMotorDamping; // 0 == no max

// Limited hinge
var(HavokConstraint)(Limited) int	hkMinAngle;
var(HavokConstraint)(Limited) int	hkMaxAngle;
var(HavokConstraint)(Limited) float	hkMaxFrictionTorque;

// Controlled Motor to achieve a certain angle
// Uses hkDesiredAngVel and hkMaxTorque from above.
var(HavokConstraint)(Motor) float hkDesiredAngleA; // 65535 = 360 degrees
var(HavokConstraint)(Motor) float hkDesiredAngleB; // 65535 = 360 degrees
var(HavokConstraint)(Motor) bool  hkUseDesiredAngleB;

// output - current angular position of joint // 65535 = 360 degrees
var const float hkCurrentAngle;


// In this state nothing will happen if this hinge is triggered or untriggered.
auto state Default
{
//ignores Trigger, Untrigger;
}

// In this state, Trigger will cause the hinge type to change to HT_Motor.
// Another trigger will toggle it to HT_Controlled, and it will try and maintain its current angle.
state() ToggleMotor
{
	ignores Untrigger;
	function Trigger(actor Other, pawn EventInstigator, optional name EventID)
	{
		//Log("ToggleMotor - Trigger");
		if (hkHingeType == HKH_Motorized)
		{
			hkDesiredAngleA = hkCurrentAngle;
			hkUseDesiredAngleB = false;
			hkHingeType = HKH_Controlled;
		}
		else
			hkHingeType = HKH_Motorized;

		UpdateConstraintDetails(); // will wake actors
		Super.Trigger(Other, EventInstigator, EventID);
	}

Begin:
	hkHingeType = HKH_Controlled;
	hkUseDesiredAngleB = false;
	UpdateConstraintDetails();
}

// In this state, Trigger will turn motor on.
// Untrigger will turn toggle it to HKH_Controlled, and it will try and maintain its current angle.
state() ControlMotor
{
	function Trigger(actor Other, pawn EventInstigator, optional name EventID)
	{
		//Log("ControlMotor - Trigger");
		if (hkHingeType != HKH_Motorized)
		{
			hkHingeType = HKH_Motorized;
			UpdateConstraintDetails();
		}
		Super.Trigger(Other, EventInstigator, EventID);
	}

	function Untrigger(actor Other, pawn EventInstigator)
	{
		//Log("ControlMotor - Untrigger");
		if (hkHingeType == HKH_Motorized)
		{
			hkDesiredAngleA = hkCurrentAngle;
			hkUseDesiredAngleB = false;
			hkHingeType = HKH_Controlled;
			UpdateConstraintDetails();
		}
	}

Begin:
	hkHingeType = HKH_Controlled;
	hkUseDesiredAngleB = false;
	UpdateConstraintDetails();
}

// In this state a trigger will toggle the hinge between using KDesiredAngle and KAltDesiredAngle.
// It will use whatever the current KHingeType is to achieve this, so this is only useful with HT_Controlled and HT_Springy.
state() ToggleDesired
{
	ignores Untrigger;

	function Trigger(actor Other, pawn EventInstigator, optional name EventID)
	{
		//Log("ToggleDesired - Trigger");
		if (hkUseDesiredAngleB)
			hkUseDesiredAngleB = false;
		else
			hkUseDesiredAngleB = true;
		//Log("UseAlt" $ hkUseDesiredAngleB);
		UpdateConstraintDetails();
		Super.Trigger(Other, EventInstigator, EventID);
	}
}

// In this state, trigger will cause the hinge to use KAltDesiredAngle, untrigger will caus it to use KAltDesiredAngle
state() ControlDesired
{
	function Trigger(actor Other, pawn EventInstigator, optional name EventID)
	{
		//Log("ControlDesired - Trigger");
		hkUseDesiredAngleB = true;
		//Log("UseAlt" $ hkUseDesiredAngleB);
		UpdateConstraintDetails();
		Super.Trigger(Other, EventInstigator, EventID);
	}

	function Untrigger(actor Other, pawn EventInstigator)
	{
		//Log("ControlDesired - Untrigger");
		hkUseDesiredAngleB = false;
		//Log("UseAlt" $ hkUseDesiredAngleB);
		UpdateConstraintDetails();
	}
}

defaultproperties
{
    hkMotorActive=True
    hkMaxForce=10000.0000000
    hkMotorDamping=7500.0000000
    bDirectional=True
    Texture=Texture'Engine.S_HkHingeConstraint'
}