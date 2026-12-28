//=============================================================================
// P_07_Battery_ConvoWarehouse
//=============================================================================
class P_07_Battery_ConvoWarehouse extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpoke;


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

    strOutput = strOutput @ "AlreadySpoke =" @ AlreadySpoke $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanTechnician4')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier5')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpoke = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
ConvoWarehouse:
    Log("This pattern controls the conversation between the 2 soliders laughing  at the the dancing idiot.");
    CheckAlertLevel(3, 'EndThisPattern');
    CheckVariables(AlreadySpoke, PEDOT_Equal, 1, 'EndThisPattern');
    ChangeVariableValue(AlreadySpoke, 1, PEDVMT_SetTo);
    Sleep(2 + FRand() * (3 - 2));
    Goal_Default(1, GOAL_Wait, '555', 1, Vect(947.000305, -6588.009766, -369.000000), , 'SitHereLoadingBay', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'Warehouse_03_PA');
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_04', , , 'TalkStNmFd1_TkCm02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_03', , , 'TalkStNmFd2List02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_040_01Pin', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_04', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_03', , , 'TalkStNmFd2_TkCm04', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_040_02Pon', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_04', , , 'TalkStNmFd1_TkEg04', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_03', , , 'TalkStNmFd2List02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_040_03Pin', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_04', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_03', , , 'TalkStNmFd2_TkCm04', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_040_04Pon', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_04', , , 'TalkStNmFd1_TkEg04', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_03', , , 'TalkStNmFd2List02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_040_05Pin', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_04', , , 'TalkStNmFd1List01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Warehouse_03', , , 'TalkStNmFd2_TkCm04', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_040_06Pon', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
EndThisPattern:
    End();
PEDEnd:
    End();
}

