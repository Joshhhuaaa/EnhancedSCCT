//=============================================================================
// P_05_Displace01_ExecPolAlarm
//=============================================================================
class P_05_Displace01_ExecPolAlarm extends EPattern;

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

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceExecutive0')
            Members[1] = P.controller;
        if (P.name == 'EPolitician0')
            Members[2] = P.controller;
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
    Log("ALARM BEHAVIOUR");
OfficeExecPolAlarm:
    Log("An alarm has been triggered in the zone that the executive and politician were in. They run towards to conference room.");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 99, PEDVMT_SetTo);
    ResetGoals(1, '');
    AttachObjectToBone(1, 'EExecLaptop', '', true);
    FollowerLeader(true, 2, 1);
    SendUnrealEvent('GrimmLaptopCommTrig', 'Deactivate');
    SendUnrealEvent('ExecPol2ndPauseTrig', 'Deactivate');
    SendUnrealEvent('OfficeMeetingPrimaryExit', 'Deactivate');
    SendUnrealEvent('ExecFinalPauseTrig', 'Deactivate');
    SendUnrealEvent('TriggerExecPolToMezz', 'Deactivate');
    SendUnrealEvent('TriggerMe', 'Deactivate');
    SendUnrealEvent('TriggerExecPolToMezz', 'Deactivate');
    SendUnrealEvent('LobbyExecPolMezzPauseTrig', 'Deactivate');
    SendUnrealEvent('LobbyGFConvoTrig', 'Deactivate');
    SendUnrealEvent('ExecPolOpsPause', 'Deactivate');
    ChangeNavigationMesh(1, 'NavMeshMeetOp', 'ConfAlarm', 'OfficeLoungeRetreat');
    FollowerLeader(false, 2,);
    ResetGoals(2, '');
    ChangeNavigationMesh(2, 'NavMeshMeetOp', 'ConfAlarm', 'OpsPolRetreat');
    CheckNPCState(1, 'PolAloneAlarm', NPCState_Unconscious);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-900.717285, -4649.586426, -1517.000000), , 'OpsPolRetreat', , 'WaitCrAlNt0', , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-837.000000, -4663.000000, -1512.000000), , 'ExecAlarmPoint', , 'WaitCrGDFd1', , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('OfficeEvents', 'OfficeExecPolPostSearch');
    End();
PolAloneAlarm:
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , 'OpsPolRetreat', , 'WaitCrAlNt0', , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

