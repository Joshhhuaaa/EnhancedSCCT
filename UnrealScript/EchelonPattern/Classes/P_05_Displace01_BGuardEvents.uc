//=============================================================================
// P_05_Displace01_BGuardEvents
//=============================================================================
class P_05_Displace01_BGuardEvents extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Machine.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_GRABBED:
            if (TriggerActor == Members[1])
                EventJump('GuardGrabbed');
            break;
        case AI_STRESSLEVEL_CHANGED:
            EventJump('GuardStressed');
            break;
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;


    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier0')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EProjectorScreen1')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern manages any events taking place in the bodyguard training rooms.");
BGuardWorkout:
    Log("The locker room bguard gets up and goes to the treadmill");
    SendUnrealEvent('LockerGuardWorkoutTrigger', 'Deactivate');
    SendUnrealEvent('LockerAltTrigger', 'Deactivate');
    CheckVariables(V05_Displace01(Level.VarObject).LockerConvo, PEDOT_Equal, 1, 'BGuardConvo');
GoRun:
    CheckVariables(V05_Displace01(Level.VarObject).KOd, PEDOT_Equal, 1, 'GuardStressed');
    CheckNPCState(1, 'GuardStressed', NPCState_Stressed);
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-5993.500000, -5059.174316, -984.000000), , 'TreadmillInteractionPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Anim, 'StartRun', 8, , , , , 'LC05_StNmXX0_Cardio', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    SendUnrealEvent('Treadmill', 'Toggle');
	SoundActors[0].PlaySound(Sound'SCX_Machine.Play_Sfx_RunMachine_On_1', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(4);
	SoundActors[0].PlaySound(Sound'SCX_Machine.Play_Sfx_RunMachine_Idle_1', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'LC05_StNmXX0_Cardio02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Running:
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-4560.593262, -2824.411133, -984.000000), , 'TreadmillInteractionPoint', , 'LC05_StNmXX0_Cardio02', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    ChangeVariableValue(V05_Displace01(Level.VarObject).Running, 1, PEDVMT_SetTo);
    End();
BGuardConvo:
    Log("The locker room bguard has a convo while he gets up and goes to the treadmill");
    SendPatternEvent('BGuardConvo', 'BGuardConvo');
    End();
TreadmillMalfunction:
    Log("The treadmill malfunctions and guard is KO'd");
    SendUnrealEvent('Treadmill', 'Deactivate');
	SoundActors[0].PlaySound(Sound'SCX_Machine.Play_Sfx_RunMachine_Off_1', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    ChangeVariableValue(V05_Displace01(Level.VarObject).Treadmill, 1, PEDVMT_SetTo);
    End();
RunningGuardPreSearch:
    Log("The treadmill guard investigates");
	SoundActors[0].PlaySound(Sound'SCX_Machine.Play_Sfx_RunMachine_Off_1', SLOT_SFX);
    SendUnrealEvent('Treadmill', 'Deactivate');
    ResetGoals(1, '');
    ChangeVariableValue(V05_Displace01(Level.VarObject).Running, 0, PEDVMT_SetTo);
    End();
GuardStressed:
    Log("The treadmill guard has been stressed and goes to sit down in locker");
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-4086.828613, -3099.222656, -959.000000), , 'BGuardChairNate', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
GuardGrabbed:
    Log("The treadmill guard has been grabbed");
    SendUnrealEvent('Treadmill', 'Deactivate');
    CheckVariables(V05_Displace01(Level.VarObject).Running, PEDOT_Equal, 0, 'NotRunningGrab');
	SoundActors[0].PlaySound(Sound'SCX_Machine.Play_Sfx_RunMachine_Off_1', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
NotRunningGrab:
    ChangeVariableValue(V05_Displace01(Level.VarObject).Running, 0, PEDVMT_SetTo);
    ChangeVariableValue(V05_Displace01(Level.VarObject).KOd, 1, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-4086.828613, -3099.222656, -959.000000), , 'BGuardChairNate', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

