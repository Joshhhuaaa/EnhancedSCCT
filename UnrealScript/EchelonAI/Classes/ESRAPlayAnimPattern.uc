///////////////////////////////////////////////////////////////////////////////////////
//ESRAPlayAnimPattern.uc
class ESRAPlayAnimPattern extends EPattern;

var ESRA SRARef;
var bool bRunning;


auto state Pattern
{
	function Tick(float fDeltaTime)
	{
		if ((bRunning) && (SRARef != None))
		{
			UpdateGoal('SRAPlayAnim_MoveTo', , SRARef.GetActionLocation(AI), SRARef.GetFocus().Location);
		}
	}

SRABegin:
	bRunning = true;
	if (SRARef == None)
	{
		SRARef = ESRA(Owner);
	}

	AI = EAIController(Members[1]);
	SetOwner(AI);

	GOAL_MoveTo('SRAPlayAnim_MoveTo', 1, SRARef.GetActionLocation(AI), MOVE_NotSpecified, SRARef.GetFocus().Location);
	WaitForGoal(GOAL_MoveTo, 1, 'SRAEnd', 'SRAPlayAnim_MoveTo');

	GOAL_Anim('SRAPlayAnim_AnimA', , 2, SRARef.Anim_AnimName, MOVE_NotSpecified, , SRARef.GetFocus().Location, , , , , , , , SRARef.Anim_RootMotion);
	Talk(SRARef.Anim_Sound, 4, , false, 0);
	WaitForGoal(GOAL_Anim, 1, 'SRAEnd', 'SRAPlayAnim_AnimA');

	/*GOAL_Anim('SRAPlayAnim_AnimB', 3, SRARef.AnimB_AnimName, MOVE_NotSpecified, , SRARef.GetFocus().Location);
	Talk(SRARef.AnimB_Sound, 4, , false, 0);
	WaitForGoal(GOAL_Anim, 1, 'SRAEnd', 'SRAPlayAnim_AnimB');*/

SRAEnd:
	bRunning = false;
	SRARef.ReleaseOwnerLock();
	End();
}
