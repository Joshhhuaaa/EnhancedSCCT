//=============================================================================
// P_10_Bathhouse_ServantSteamPipes
//=============================================================================
class P_10_Bathhouse_ServantSteamPipes extends EPattern;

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
        if (P.name == 'EJapaneseServant3')
            Members[1] = P.controller;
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
StartPublicBathsServantSteamPipes:
    Log("");
    SendUnrealEvent('PublicBaths_MainBath_Civilian01', 'EVENT_DropItems');
CheckNPCActivation:
    Log("");
    CheckNPCState(1, 'StopPublicBathsServantSteamPipes', NPCState_Dead);
    CheckNPCState(1, 'StopPublicBathsServantSteamPipes', NPCState_Unconscious);
    CheckNPCState(1, 'StopPublicBathsServantSteamPipes', NPCState_Grabbed);
    Goal_Default(1, GOAL_Wait, 'ServantWait', 1, Vect(1092.000000, 7288.000000, -411.000000), , 'EChair_PublicBaths_SteamServant', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
SitAndWait:
    Goal_Default(1, GOAL_Wait, 'Servant01_Wait01', 9, Vect(1092.000000, 7288.000000, -411.000000), , 'EChair_PublicBaths_SteamServant', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'Servant01_Wait01');
    Sleep(15 + FRand() * (25 - 15));
    ResetGoals(1, '');
Valve01:
    Goal_Set(1, GOAL_Wait, 'Servant01_Wait02', 9, Vect(1176.403320, 6618.729004, -428.000000), , 'EInfoPoint_PublicBaths_SteamControl01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Servant01_Wait02');
    Goal_Set(1, GOAL_Anim, 'Servant01_Anim01', 8, , , , , 'ValvStNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Servant01_Anim01');
    CheckNPCState(1, 'StopPublicBathsServantSteamPipes', NPCState_Dead);
    CheckNPCState(1, 'StopPublicBathsServantSteamPipes', NPCState_Unconscious);
    CheckNPCState(1, 'StopPublicBathsServantSteamPipes', NPCState_Grabbed);
    SendPatternEvent('P_10_Bathhouse_PublicBathsValve01', 'StartPublicBathsValve01Pattern');
    ResetGoals(1, '');
    Jump('CheckNPCActivation');
StopPublicBathsServantSteamPipes:
    Log("");
    End();
PEDEnd:
    End();
}

