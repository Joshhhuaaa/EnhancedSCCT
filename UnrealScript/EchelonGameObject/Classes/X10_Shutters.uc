class X10_Shutters extends EGameplayObject;

var() name animname;

auto state() s_Opened
{
	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
		if (EventID == 'Toggle' || EventID == 'Deactivate')
			GotoState('s_Closed');
	}
begin:
	PlayAnim(animname, 0.3, 0.01, , true, true); // backward and continue at frame
}

state() s_Closed
{
	function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
	{
		Super.Trigger(Other, EventInstigator, EventID);
		if (EventID == 'Toggle' || EventID == 'Activate')
			GotoState('s_Opened');
	}
begin:
	PlayAnim(animname, 0.3, 0.01, , , true); // continue at frame
}

defaultproperties
{
    AnimName="CeilingBlinds_OpenAnim_BH"
    DrawType=DT_Mesh
    Mesh=SkeletalMesh'Ingredients_skel.LC10_CeillingBlinds'
}
