//=============================================================================
// P_08_SeoulOne_Conv_NDT_C4
//=============================================================================
class P_08_SeoulOne_Conv_NDT_C4 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Before_played;
var int Disrupted_played;
var int Sam_seen_played;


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

    strOutput = strOutput @ "Before_played =" @ Before_played $ "LINE_BREAK";
    strOutput = strOutput @ "Disrupted_played =" @ Disrupted_played $ "LINE_BREAK";
    strOutput = strOutput @ "Sam_seen_played =" @ Sam_seen_played $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier2')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier1')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Before_played = 0;
    Disrupted_played = 0;
    Sam_seen_played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Two soldiers talk about blowing the server room door");
Before_Explosion:
    Log("");
    Log("[Conv_NDT_C4) => Triggered when Sam gets close // Trigger once only");
    CheckVariables(Before_played, PEDOT_Equal, 1, 'THE_END');
    ChangeVariableValue(Before_played, 1, PEDVMT_SetTo);
    Log("[Conv_NDT_C4) => If Sam is out of comm room, don't do Nohearing and EyesClosed to NPC");
    CheckVariables(V08_SeoulOne(Level.VarObject).Sam_IN, PEDOT_Equal, 0, 'Standard_Conv');
    Log("[Conv_NDT_C4) => Do Nohearing and EyesClosed to NPC");
    SendUnrealEvent('Ndt_NPC_01_Bong', 'EyesClosed');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'EyesClosed');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'EyesClosed');
    SendUnrealEvent('Ndt_NPC_01_Bong', 'NoHearing');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'NoHearing');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'NoHearing');
Standard_Conv:
    Log("");
    Log("[Conv_NDT_C4) => C4_std_conv_started = 1");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).C4_std_conv_started, 1, PEDVMT_SetTo);
    Sleep(0 + FRand() * (1.5 - 0));
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '10', 2, , , , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '100', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '200', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_01Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '15', 4, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '110', 3, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '210', 3, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_02Fen', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '20', 6, , , , , 'TalkStNmFd2List02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '120', 5, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '220', 5, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_03Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '25', 8, , , , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '130', 7, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '230', 7, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_04Fen', 2, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Anim, '30', 2, , , , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '140', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '240', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_05Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '35', 4, , , , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '150', 3, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '250', 3, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_06Fen', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '40', 6, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '160', 5, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '260', 5, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_07Bon', 1, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Wait, '170', 7, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '270', 7, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_08Fen', 2, , , 0, false);
    Log("");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Anim, '50', 2, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '180', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '280', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_09Bon', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '55', 4, , , , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '190', 3, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '290', 3, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_10Fen', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '60', 6, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '195', 5, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '295', 5, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_11Bon', 1, , , 0, false);
    EndConversation(false);
    SendUnrealEvent('Ndt_NPC_01_Bong', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_01_Bong', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'EyesOpened');
    Log("[Conv_NDT_C4) => C4_std_conv_completed = 1");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).C4_std_conv_completed, 1, PEDVMT_SetTo);
    Log("[Conv_NDT_C4) => NormalHearing and EyesOpened DONE");
    SendPatternEvent('P_08_SeoulOne_NDT_C4', 'C4_GoToCover');
    End();
Ears_and_eyes_back:
    Log("");
    SendUnrealEvent('Ndt_NPC_01_Bong', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'NormalHearing');
    SendUnrealEvent('Ndt_NPC_01_Bong', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_02_Feng', 'EyesOpened');
    SendUnrealEvent('Ndt_NPC_04_Manchu', 'EyesOpened');
    Log("[Conv_NDT_C4) => NormalHearing and EyesOpened DONE");
    End();
    Log("[Conv_NDT_C4) => Both - <get behind cover slowly>");
    Log("[Conv_NDT_C4) => Door - <explodes>");
Sam_is_seen:
    Log("");
    Log("[Conv_NDT_C4) => Interrupt if they see Sam inside. // Trigger once only");
    CheckVariables(Sam_seen_played, PEDOT_Equal, 1, 'THE_END');
    ChangeVariableValue(Sam_seen_played, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_12Fen', 2, , , 0, true);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_13Bon', 1, , , 0, true);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_14Fen', 2, , , 0, true);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_15Bon', 1, , , 0, true);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_16Fen', 2, , , 0, true);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_17Bon', 1, , , 0, true);
    EndConversation(false);
    End();
    Log("[Conv_NDT_C4) => Both - <get behind cover quickly>");
    Log("[Conv_NDT_C4) => Door - <explodes>");
Disrupted:
    Log("");
    Log("[Conv_NDT_C4) => Interrupt if they see something unknown inside (smoke, light switched) // Trigger once only");
    CheckVariables(Disrupted_played, PEDOT_Equal, 1, 'THE_END');
    ChangeVariableValue(Disrupted_played, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_18Fen', 2, , , 0, true);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_19Bon', 1, , , 0, true);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_20Fen', 2, , , 0, true);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_21Bon', 1, , , 0, true);
    Log("[Conv_NDT_C4) => Both - <get behind cover>");
    Log("[Conv_NDT_C4) => Door - <explodes>");
    EndConversation(false);
Blow_the_door:
    Log("");
    Log("[Conv_NDT_C4) => 'Blow the door !!'");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_08Seoul1.Play_CNV_08_070_14Fen', 2, , , 0, true);
    EndConversation(false);
    End();
THE_END:
    Log("(Conv_NDT_C4) => The end");
    End();
PEDEnd:
    End();
}

