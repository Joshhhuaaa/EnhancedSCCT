//=============================================================================
// P_01_Lighthouse_CnvRainPatrol
//=============================================================================
class P_01_Lighthouse_CnvRainPatrol extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ConversationTriggered;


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

    strOutput = strOutput @ "ConversationTriggered =" @ ConversationTriggered $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceSoldier11')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSergent0')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    ConversationTriggered = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles the conversation between two guards about doing a patrol in the rain.");
    Log("Note: Diego = Hector (1 handed) and Ignacio = Segundo (2 handed)");
BeginRainPatrolConv:
    Log("Begin the rain patrol conversation...");
    CheckVariables(ConversationTriggered, PEDOT_Equal, 1, 'SkipConversation');
    ChangeVariableValue(ConversationTriggered, 1, PEDVMT_SetTo);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gSegundoWaitDisabled, 1, PEDVMT_SetTo);
    Sleep(11 + FRand() * (20 - 11));
    Goal_Set(1, GOAL_Wait, 'GotoChat1', 2, Vect(5067.475586, -3120.132324, 839.000000), , 'WeatherChat1', , , , 1, MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, 'WaitChat', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'GotoChat2', 2, Vect(5144.448730, -3191.642822, 839.000000), , 'WeatherChat2', , , , 1, MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'WaitChat', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_StandWalkSlow, , MOVE_StandWalkSlow, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'GotoChat1');
    WaitForGoal(GOAL_Wait, 2, , 'GotoChat2');
    CheckNPCState(2, 'FinishEarly', NPCState_Grabbed);
    CheckNPCState(1, 'FinishEarly', NPCState_Grabbed);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'CheckRain', 3, , , , , 'WetOStNmRn1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TalkBuffer2', 2, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'ListenBuffer2', 2, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_080_01Lie', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'CheckRainToo', 4, , , , , 'WetOStNmRn2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TalkBuffer3', 3, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'ListenBuffer3', 3, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_080_02Ign', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'What', 5, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TalkBuffer4', 4, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'ListenBuffer4', 4, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_080_03Lie', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Nothing', 6, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TalkBuffer5', 5, , , , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'ListenBuffer5', 5, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_080_04Ign', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'What2', 7, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TalkBuffer6', 6, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'ListenBuffer6', 6, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_080_05Lie', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Topple', 8, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TalkBuffer7', 7, , , , , 'TalkStNmFd2_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'ListenBuffer7', 7, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_080_06Ign', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Fine', 9, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TalkBuffer8', 8, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'ListenBuffer8', 8, , , , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_080_07Lie', 1, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Log("Member 2 (Hector) walks away on Patrol");
    Sleep(5);
    Log("");
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_080_08Lie', 1, , , 0, false);
    EndConversation(false);
    SendPatternEvent('IntCaptain', 'Anim_SegundoRestart');
SkipConversation:
    End();
FinishEarly:
    Log("Come here when the conversation exits prematurely.");
    ResetGoals(1, '');
    ResetGoals(2, '');
    SendPatternEvent('IntCaptain', 'Anim_SegundoRestart');
    End();
PEDEnd:
    End();
}

