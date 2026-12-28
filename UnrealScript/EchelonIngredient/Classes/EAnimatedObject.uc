class EAnimatedObject extends EGameplayObject
	native;

var()			name	NeutralPoseAnim;		// Specified for first neutral anim before any trigger. After, will use NeutralAnims[CurrentAnimIndex]
var()			bool	bLoopNeutral;			// Should loop neutral anim
var()			bool	bCycleAnims;
var()			bool	bNoRootMotionFirstAnim;
var()			bool	bShowAfterFirstTrigger;
var()(SCXMode)	bool	bLoopAnims;				// Loop anim in the list
var()(SCXMode)	bool	bFirstAnimOnlyOnce;		// Play first anim once, then remove it from list
var()(SCXMode)  bool	bHideAfterAnimations;	// After all animation, will hide the object
var() array<Name>		NeutralAnims;			// All neutral animations for each trigger
var() array<Name>		TriggeredAnimations;	// All playing animation for each trigger

struct native sAttachedActorInfo
{
	var() Actor		AttachedActor;
	var() Name		AttachBone;
	var() vector	AttachRelativeLocation;
	var() rotator	AttachRelativeRotation;
};
var() array<sAttachedActorInfo>	AttachList;	// All attachment

var int		CurrentAnimIndex;				// Current animation index looping
var int		TriggerBuffer;					// Buffer of eventTrigger while animation is looping

// Hack to hide the chopper when the animation is done.
function NotifyHide()
{
	log("NotifyHide Object on " $ self);
	bHidden = true;
}


function DoNext()
{
	SetPhysics(PHYS_None);
	if (TriggeredAnimations.Length <= 0)
		return;
	PlayAnim(TriggeredAnimations[CurrentAnimIndex]);

	if (!bNoRootMotionFirstAnim || CurrentAnimIndex > 0)
	{
		LockRootTrack(1);
		SetPhysics(PHYS_RootMotion);
	}

	if (NeutralAnims.Length > CurrentAnimIndex)
	{
		if (NeutralAnims[CurrentAnimIndex] != '')
			NeutralPoseAnim = NeutralAnims[CurrentAnimIndex];
	}

	CurrentAnimIndex++;
}

auto state s_Idle
{
	function BeginState()
	{
		SetPhysics(PHYS_None);
		if (NeutralPoseAnim == '')
			return;
		// this should effectively exit the root motion
		if (bLoopNeutral)
			LoopAnim(NeutralPoseAnim);
		else
			PlayAnim(NeutralPoseAnim);

	}

	function Trigger(Actor other, Pawn EventInstigator, optional Name EventID)
	{
		if (bShowAfterFirstTrigger)
			bHidden = false;

		DoNext();
		GotoState('s_Animating');
	}
}


state s_Animating
{
	event AnimEnd(int Channel)
	{
		if (CurrentAnimIndex == TriggeredAnimations.Length)
		{
			if (bCycleAnims)
			{
				CurrentAnimIndex = 0;
				GotoState('s_Idle');
			}
			else
				GotoState('s_Finished');
		}
		else if (TriggerBuffer > 0)
		{
			TriggerBuffer--;
			DoNext();
		}
		else
			GotoState('s_Idle');
	}

	function Trigger(Actor other, Pawn EventInstigator, optional Name EventID)
	{
		TriggerBuffer++;
	}

}

state s_Finished
{
	function BeginState()
	{
		SetPhysics(PHYS_None);

		if (NeutralPoseAnim == '')
		{
			//bHidden = true;
			return;
		}
		// this should effectively exit the root motion
		if (bLoopNeutral)
			LoopAnim(NeutralPoseAnim);
		else
			PlayAnim(NeutralPoseAnim);
	}
}

state() s_SCXMode
{
	function Trigger(Actor other, Pawn EventInstigator, optional Name EventID)
	{
		//log("Trigger");
		if (bShowAfterFirstTrigger)
			bHidden = false;

		StartNextAnimation();
	}

	function StartNextAnimation()
	{
		//log("StartNextAnimation" @ CurrentAnimIndex @ bLoopAnims);
		// Check if we're past last animation
		if (CurrentAnimIndex >= TriggeredAnimations.Length)
		{
			// If we want to loop anims, reset index
			if (bLoopAnims)
				CurrentAnimIndex = 0;
			else
			{
				bHidden = bHideAfterAnimations;
				return;
			}
		}

		// Play next anim
		//Log("PlayAnim" @ TriggeredAnimations[CurrentAnimIndex]);
		PlayAnim(TriggeredAnimations[CurrentAnimIndex]);
	}

	function AnimEnd(int channel)
	{
		//Log("AnimEnd()");
		if (bFirstAnimOnlyOnce && CurrentAnimIndex == 0)
		{
			bFirstAnimOnlyOnce = false;
			TriggeredAnimations.Remove(0, 1);
		}
		else
			CurrentAnimIndex++;

		StartNextAnimation();
	}
}

cpptext
{
	virtual void PostBeginPlay();
	virtual void PostPropEditChange(FName ChangedProp);
	virtual void CheckForErrors();
	virtual UBOOL Tick( FLOAT DeltaTime, enum ELevelTick TickType );
}

defaultproperties
{
    bDamageable=False
    DrawType=DT_Mesh
    StaticMesh=None
}
