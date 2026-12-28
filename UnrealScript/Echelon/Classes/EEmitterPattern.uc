class EEmitterPattern extends Emitter
	 NoUniqueName;

var() PhysicsVolume	LinkedVolume;
var() float			TurnedOffTime;

function Trigger(Actor Other, Pawn EventInstigator, optional Name EventID)
{
	Log("EEmitterPattern Triggered" @ Other);
	//Super.Trigger(Other, EventInstigator, EventID);

	Kill();

	if (TurnedOffTime > 0 && LinkedVolume != None)
		SetTimer(TurnedOffTime, false);
}

function Timer()
{
	Log("EEmitterPattern Timer" @ TurnedOffTime);
	if (LinkedVolume != None)
		LinkedVolume.SetCollision(false);
}

