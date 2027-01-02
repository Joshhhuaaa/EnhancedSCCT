//=============================================================================
// P_10_Bathhouse_SewerChat
//=============================================================================
class P_10_Bathhouse_SewerChat extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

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
        if (P.name == 'EDisplaceBodyguard7')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceBodyguard8')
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
StartSewerChatPattern:
    Log("This pattern handles the conversation between the two guards in the sreet sewer area.");
    Goal_Default(1, GOAL_Patrol, 'Patrol_01', 9, , , , 'StreetSewer_DG_Patrol_01');
    Goal_Default(2, GOAL_Patrol, 'Patrol_02', 9, , , , 'StreetSewer_DG_Patrol_02');
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, 'MoveTo_Conv01_P01', 9, Vect(3378.000000, 3655.000000, -790.000000), , 'EInfoPoint_StreetSewer_Conv01_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Wait, 'Wait_Conv01_P01', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'MoveTo_Conv01_P02', 9, Vect(3378.000000, 3655.000000, -790.000000), , 'EInfoPoint_StreetSewer_Conv01_P02', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, 'Wait_Conv01_P02', 1, Vect(3357.000000, 3142.000000, -790.000000), , 'EInfoPoint_StreetSewer_Conv01_P02', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MoveTo_Conv01_P01');
    WaitForGoal(GOAL_Wait, 2, , 'MoveTo_Conv01_P02');
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'TellMe', 3, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'OutHere', 2, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TellMe_listen', 2, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_000_01Zar', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'BossNeeds', 4, , 'StreetSewer_Displace_Guard_01', , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'DSLFrequencies', 3, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Boss_listen', 4, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'DSL_listen', 3, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_000_02Lut', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'IDont', 5, , 'StreetSewer_Displace_Guard_02', , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'BeQuick', 4, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'IDont_listen', 4, , , , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_000_03Zar', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'NoKidding', 6, , 'StreetSewer_Displace_Guard_01', , , 'WaitStNmFd1_odeur', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WorstPart', 5, , , , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'NoKidding_listen', 5, , , , , 'TalkStNmFd1List02', false, , , , , true, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_000_04Lut', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'What', 9, , 'StreetSewer_Displace_Guard_02', , , 'WaitStNmFd1_scratch', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_000_05Zar', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Yeah', 7, , 'StreetSewer_Displace_Guard_01', , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Foundation', 6, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Yeah_listen', 6, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_000_06Lut', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Tokyo', 8, , 'StreetSewer_Displace_Guard_02', , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Airport', 7, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Tokyo_listen', 7, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_000_07Zar', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Whatever', 9, , 'StreetSewer_Displace_Guard_01', , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Close', 8, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Whatever_listen', 8, , , , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_000_08Lut', 2, , , 0, false);
    Log("");
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
StopSewerChatPattern:
    Log("This pattern handles the conversation between the two guards in the sreet sewer area.");
    End();
PEDEnd:
    End();
}

