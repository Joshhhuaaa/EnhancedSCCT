//=============================================================================
// P_05_Displace01_BGuardPre
//=============================================================================
class P_05_Displace01_BGuardPre extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Machine.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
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
    Log("Manages the locker guard pre search");
RunningGuardPreSearch:
    Log("The treadmill guard investigates");
    CheckVariables(V05_Displace01(Level.VarObject).Running, PEDOT_Equal, 1, 'Running');
    SendUnrealEvent('Treadmill', 'Deactivate');
    ResetGoals(1, '');
    ChangeVariableValue(V05_Displace01(Level.VarObject).Running, 0, PEDVMT_SetTo);
    End();
Running:
    CheckVariables(V05_Displace01(Level.VarObject).Treadmill, PEDOT_NotEqual, 1, 'NotRunning');
    Goal_Set(1, GOAL_Anim, 'IDTransition', 9, , , , , 'LC05_StNmXX0_Cardio03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(0.5);
    WaitForGoal(GOAL_Anim, 1, , 'IDTransition');
Override:
    ResetGoals(1, '');
    SendUnrealEvent('EPawnBodyguardsSoldierLockerJeff', 'Knock');
    SendUnrealEvent('Treadmill', 'Deactivate');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-4086.828613, -3099.222656, -959.000000), , 'BGuardChairNate', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    ChangeVariableValue(V05_Displace01(Level.VarObject).KOd, 1, PEDVMT_SetTo);
NotRunning:
    ChangeVariableValue(V05_Displace01(Level.VarObject).Running, 0, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_Machine.Play_Sfx_RunMachine_Off_1', SLOT_SFX);
    SendUnrealEvent('Treadmill', 'Deactivate');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-4086.828613, -3099.222656, -959.000000), , 'BGuardChairNate', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

