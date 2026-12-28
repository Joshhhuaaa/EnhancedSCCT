///////////////////////////////////////////////////////////////////////////////////////
//BaseUAV.uc
class BaseUAV extends BasePattern
	native;

#exec OBJ LOAD FILE=..\Sounds\SCX_Drone.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Dysfunction.uax


var Float	TimeSinceLost;
var int		LookAroundNb;
var vector	vEnemyLocationInGoalShoot;
var bool	m_bSeeingSam;
var Sound   BackSound;

native(3050) final function DroneFindAttackPoint(out vector EnemyLocation);
native(3058) final function AlertNPCsOfAnAttack(actor EnemyPawn);

//Main Pattern callback
event EventCallBack(EAIEvent Event, Actor TriggerActor)
{

	NewEvent = Event;
	plog("BaseUAV.uc EventCallBack Event.EventType = " $ GetAIEventString(Event.EventType));

	switch (Event.EventType)
	{
		case AI_TAKE_DAMAGE:				EventJump('TAKE_DAMAGE');			Break;
		case AI_LOST_ENEMY:					EventJump('LOST_ENEMY');			Break;
		case AI_SHOT_BLOCKED:				EventJump('SHOT_BLOCKED');			Break;
		case AI_PATH_BLOCKED:				EventJump('PATH_BLOCKED');			Break;
		case AI_ENEMY_DEAD:					EventJump('ENEMY_DEAD');			Break;

		case AI_SEE_ENEMY_BARELY:			EventJump('SEE_ENEMY_BARELY');			Break;
		case AI_SEE_ENEMY_PARTIALLY:		EventJump('SEE_ENEMY_PARTIALLY');		Break;
		case AI_SEE_ENEMY_MOSTLY:			EventJump('SEE_ENEMY_MOSTLY');			Break;

		case AI_SEE_ENEMY_ALERT:			EventJump('SEE_ENEMY_ALERT');			Break;
		case AI_SEE_ENEMY_SURPRISED:		EventJump('SEE_ENEMY_SURPRISED');		Break;
	}
}

auto state s_Default
{
	function BeginState()
	{
		ResetGoals(1);
		bInSearch = false;
		bInattack = false;
	}


TAKE_DAMAGE:
	CleanUpAndGoToNextBehavior('s_Scanning', 'begin', NewEvent);

SEE_ENEMY_BARELY:
SEE_ENEMY_PARTIALLY:
SEE_ENEMY_MOSTLY:
SEE_ENEMY_ALERT:
SEE_ENEMY_SURPRISED:
	CleanUpAndGoToNextBehavior('s_TargetLock', 'begin', NewEvent);

Begin:
SwitchWait:
	Stop;
}


state s_DroneMalfunction
{
begin:
	ResetGoals(1);

	//Stop the ambient sound
	AI.EPawn.PlaySound(AI.EPawn.AmbientStopSound, SLOT_SFX);
	BackSound = AI.EPawn.AmbientPlaySound;
	AI.EPawn.AmbientPlaySound = None;
	AI.EPawn.bInAmbientRange = false;

	//Play Disfunction sound
	AI.EPawn.PlaySound(Sound'SCX_Dysfunction.Play_Sfx_Dys_Drone', SLOT_SFX);

	AI.EPawn.Trigger(AI.EPawn, AI.EPawn, 'TURN_OFF_SPOT');
	m_bSeeingSam = false;
	Goal_Anim('BeginStun', , 30, 'StunStBgFr0');
	Goal_Wait('Stunned', 25, , , 25.0f, 'StunStNmFr0');
	Goal_Anim('EndStun', , 20, 'StunStEdFr0');
	WaitForGoal(GOAL_Anim, , , 'EndStun');

	//Stop disfunction sound
	AI.EPawn.PlaySound(Sound'SCX_Dysfunction.Stop_Sfx_Dys_Drone', SLOT_SFX);

	//Relaunch the ambient sound
	AI.EPawn.AmbientPlaySound = BackSound;

	Jump('end');

end:
	CleanUpAndGoToNextBehavior('s_Scanning', 'NoFixLook', NewEvent);
}


state s_Scanning extends s_Default
{
	function BeginState()
	{
		bInSearch = true;
		bInattack = false;
	}

	function EndState()
	{
		EAIPawn(AI.EPawn).fCurrentAngle = -1;
		AI.EPawn.RefVect = vect(0, 0, 0);

	}
	function Tick(Float Delta)
	{
		m_bSeeingSam = false;
		if (CurrentStep == 1)
		{
			EAIPawn(AI.EPawn).fCurrentAngle += (Delta * 90.0f);

			if (EAIPawn(AI.EPawn).fCurrentAngle >= 360)
			{
				LookAroundNb++;

				if (LookAroundNb >= 2)
				{
					EAIPawn(AI.EPawn).fCurrentAngle = -1;
					AI.EPawn.RefVect = vect(0, 0, 0);
					EventJump('FinishScan');
					return;
				}
				else
				{
					EAIPawn(AI.EPawn).fCurrentAngle = 0;
				}
			}
		}
	}
	function OtherTick(Float DeltaSeconds)
	{
		Tick(DeltaSeconds);
	}


TAKE_DAMAGE:
	StateEvent = NewEvent;

begin:
	ResetGoals(1);
	CurrentStep = 0;
	EAIPawn(AI.EPawn).fCurrentAngle = -1;
	AI.EPawn.RefVect = vect(0, 0, 0);
	AI.EPawn.Trigger(AI.EPawn, AI.EPawn, 'TURN_LIGHT_WHITE');
	Goal_Wait('IDFixLook', 15, , StateEvent.EventLocation, 5.0f);
	Jump('waitFix');

waitFix:
	WaitForGoal(GOAL_Wait, , , 'IDFixLook');
	Jump('StartScan');

NoFixLook:
	ResetGoals(1);
	CurrentStep = 0;
	EAIPawn(AI.EPawn).fCurrentAngle = -1;
	AI.EPawn.RefVect = vect(0, 0, 0);
	AI.EPawn.Trigger(AI.EPawn, AI.EPawn, 'TURN_LIGHT_WHITE');
	Jump('StartScan');

StartScan:
	CurrentStep = 1;
	LookAroundNb = 0;
	ResetGoals(1);
	Goal_Wait('IDScan', 15, , StateEvent.EventLocation);

	//Do a 360 degree look around (with the gun)
	AI.EPawn.RefVect = Normal(StateEvent.EventLocation - AI.EPawn.Location);
	EAIPawn(AI.EPawn).fCurrentAngle = 0;
	Jump('waitScan');

waitScan:
	WaitForGoal(GOAL_Wait, , , 'IDScan');
	Jump('FinishScan');

FinishScan:
	ResetGoals(1);

	//turn light Red
	AI.EPawn.Trigger(AI.EPawn, AI.EPawn, 'TURN_LIGHT_RED');

	//go back to default
	GoToNextBehavior();

}



state s_TargetLock
{
	function BeginState()
	{
		bInSearch = false;
		bInAttack = true;
		//AI.EPawn.CurrentEAIZone.StartAlarm(AI.EPawn, AI.EPawn.Location);
		AI.bFocusWithGun = true;
	}

	function Tick(Float Delta)
	{
		local Vector LocToFocus;

		LocToFocus = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;

		if (AI.EnemyInfo[AI.iEnemy].LastEnemyVisualEvent == AI_SEE_ENEMY_INVISIBLE)
		{
			TimeSinceLost += Delta;

			//reached 5 seconds delay?
			if (TimeSinceLost > 5.0f)
			{
				EventJump('DoScan');
				return;
			}
			else if (TimeSinceLost > 0.5f)
			{
				m_bSeeingSam = false;
			}
		}
		else
		{
			if (CurrentStep == 4)
			{
				if (VSize2D(vEnemyLocationInGoalShoot - LocToFocus) > 300.0)
					Jump('StartMove');

				UpdateGoal('IDShoot', , LocToFocus, LocToFocus, false, AI.Enemy);
			}
			else if (CurrentStep == 7)
			{
				UpdateGoal('WaitForDroneDetectSound', , , LocToFocus);
			}
			else
			{
				UpdateGoal('IDMoveAndShoot', , LocToFocus, LocToFocus, false, AI.Enemy);
			}

			TimeSinceLost = 0.0f;
		}
	}


SEE_ENEMY_BARELY:
SEE_ENEMY_PARTIALLY:
SEE_ENEMY_MOSTLY:
SEE_ENEMY_ALERT:
SEE_ENEMY_SURPRISED:
	AI.UpdateEnemyLocation(NewEvent.EventTarget, false, true);
	AlertNPCsOfAnAttack(NewEvent.EventTarget);
	if (!m_bSeeingSam && CurrentStep != 7)
	{
		Jump('PlayDroneDetectSound');
	}
	else
	{
		Jump('SwitchWait');
	}

begin:
	//sound the alarm
	CurrentStep = 0;
	TimeSinceLost = 0;
	AI.EPawn.Trigger(AI.EPawn, AI.EPawn, 'TURN_LIGHT_WHITE');
	AlertNPCsOfAnAttack(NewEvent.EventTarget);
	Jump('PlayDroneDetectSound');

PlayDroneDetectSound:
	m_bSeeingSam = true;
	ResetGoals(1);
	AI.EPawn.PlaySound(Sound'SCX_Drone.Play_Sfx_Drone_Detect_1', SLOT_SFXNoOcc);
	GOAL_Wait('WaitForDroneDetectSound', 30, , StateEvent.EventLocation, 2);
	Jump('WaitForDroneDetectSound');

WaitForDroneDetectSound:
	CurrentStep = 7;
	WaitForGoal(GOAL_Wait, , 'WaitForDroneDetectSound');
	Jump('StartMove');

StartMove:
	CurrentStep = 1;
	ResetGoals(1);
	DroneFindAttackPoint(StateEvent.EventLocation);
	GOAL_MoveTo('IDMoveAndShoot', 20, StateEvent.EventLocation, MOVE_StandWalk, StateEvent.EventLocation, /*bForcedPath*/, /*bBackward*/, /*bUseCoverPath*/, true);
	Jump('waitMoveAndShoot');

waitMoveAndShoot:
	CurrentStep = 2;
	WaitForGoal(GOAL_MoveTo, , 'IDMoveAndShoot');
	if (m_bSeeingSam)
		Jump('Shoot');
	else
		Jump('DoScan');

Shoot:
	CurrentStep = 3;
	ResetGoals(1);
	DroneFindAttackPoint(vEnemyLocationInGoalShoot);
	GOAL_Shoot('IDShoot', 20, StateEvent.EventTarget, , false, AI.EPawn.AWaitGD, 80.0f, AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation, , , , true);
	Jump('waitShoot');

waitShoot:
	CurrentStep = 4;
	WaitForGoal(GOAL_Shoot, , 'IDShoot');
	Jump('Shoot');

DoScan:
	CurrentStep = 5;
	StateEvent.EventLocation = AI.EnemyInfo[AI.iEnemy].LastKnownEnemyLocation;
	CleanUpAndGoToNextBehavior('s_Scanning', 'StartScan', StateEvent);

SwitchWait:
	Switch (CurrentStep)
	{
		case 0:
			Jump('PlayDroneDetectSound');
			break;
		case 2:
			Jump('waitMoveAndShoot');
			break;
		case 4:
			Jump('waitShoot');
			break;
		case 7:
			Jump('WaitForDroneDetectSound');
			break;
	}
}

cpptext
{
	private:
		void DroneFindAttackPoint( AEPawn* EPawn, const FVector& vEnemyLocation, FVector* out_pvDestination );
}

defaultproperties
{
    bIsDrone=True
    bDefault=True
}