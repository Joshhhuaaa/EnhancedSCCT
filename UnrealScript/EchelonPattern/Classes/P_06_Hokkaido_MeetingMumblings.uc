//=============================================================================
// P_06_Hokkaido_MeetingMumblings
//=============================================================================
class P_06_Hokkaido_MeetingMumblings extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax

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
        if (P.name == 'EDisplaceSoldier13')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier12')
            Members[2] = P.controller;
        if (P.name == 'EMilanNedich0')
            Members[3] = P.controller;
        if (P.name == 'EDisplaceSoldier14')
            Members[4] = P.controller;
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
    Log("This pattern is used for the random mumblings coming from the meeting room with Milan");
StartMumbling:
    Log("Start the mumblings");
    CheckVariables(V06_Hokkaido(Level.VarObject).MemorableMomentFinished, PEDOT_Equal, 1, 'StopMumbling');
Start:
    Log("");
    CheckVariables(V06_Hokkaido(Level.VarObject).MemorableMomentFinished, PEDOT_Equal, 1, 'StopMumbling');
    Goal_Set(3, GOAL_Anim, 'DefaultMumble3', 1, , , , , 'GEN_06_100_01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'transition1', 4, , , , , 'WaitStNmLt2_Transition', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'altPose', 3, , , , , 'WaitStNmLt2_Pose', false, , , , , false, true, , false, , , , None, 20, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, 'transition2', 2, , , , , 'WaitStNmLt2_Transition', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(0.5);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, 3, 4, , true, false);
    Goal_Set(1, GOAL_Anim, 'reschedule', 1, , , , , 'TalkSiNmFd0_02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_01lut', 1, , , 0, false);
    EndConversation(false);
    Sleep(0.5);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Goal_Set(2, GOAL_Anim, 'imnotsure', 1, , , , , 'TalkSiNmFd0_03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_02Jor', 2, , , 0, false);
    EndConversation(false);
    Sleep(0.5);
    Goal_Set(4, GOAL_Anim, 'lookdown', 1, , , , , 'WaitStNmFd2_LkDn', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Goal_Set(1, GOAL_Anim, 'butifhesays', 1, , , , , 'TalkSiNmFd0_01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_03Zre', 1, , , 0, false);
    EndConversation(false);
    Sleep(0.5);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Goal_Set(1, GOAL_Anim, 'nono', 1, , , , , 'TalkSiNmFd0_03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_04lut', 1, , , 0, false);
    EndConversation(false);
    Sleep(0.5);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Goal_Set(2, GOAL_Anim, 'ithink', 1, , , , , 'TalkSiNmFd0_04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_05Jor', 2, , , 0, false);
    EndConversation(false);
    Sleep(0.5);
    Goal_Set(4, GOAL_Anim, 'yawn', 1, , , , , 'WaitStNmFd2_Yawn', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Goal_Set(1, GOAL_Anim, 'whatabout', 1, , , , , 'TalkSiNmFd0_01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_06Zre', 1, , , 0, false);
    EndConversation(false);
    Sleep(0.5);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Goal_Set(2, GOAL_Anim, 'yesyeah', 1, , , , , 'TalkSiNmFd0_02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_07lut', 2, , , 0, false);
    EndConversation(false);
    Sleep(0.5);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Goal_Set(1, GOAL_Anim, 'backtoNew', 1, , , , , 'TalkSiNmFd0_04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_08Jor', 1, , , 0, false);
    EndConversation(false);
    Jump('Start');
StopMumbling:
    EndConversation(false);
    End();
NedichSpeechHack:
    Log("Overlaps Nedich's last line before the coins get dropped so that we get a more realistic effect.");
    Log("");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Goal_Set(3, GOAL_Anim, 'Offices', 5, , , , , 'CNV_06_000_05SEB', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_000_03Ned', 3, , , 0, false);
    ResetGoals(3, '');
    Goal_Default(3, GOAL_Wait, 'DefaultWait', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'CNV_06_000_07SEB', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

