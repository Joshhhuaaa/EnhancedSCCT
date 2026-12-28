//=============================================================================
// P_05_Displace01_ConferenceEvents
//=============================================================================
class P_05_Displace01_ConferenceEvents extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ConfProjectorProgress;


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

    strOutput = strOutput @ "ConfProjectorProgress =" @ ConfProjectorProgress $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceExecutive0')
            Members[1] = P.controller;
        if (P.name == 'EPolitician0')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EProjectorScreen1')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    ConfProjectorProgress = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern manages all conversation in Displace.");
ConfExecPauseHallway:
    Log("The executive and politician stop by a meeting room window.");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
CNV_05_050_18:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_18Jul', 1, , , 0, false);
CNV_05_050_19:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_19Tom', 2, , , 0, false);
CNV_05_050_20:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_20Jul', 1, , , 0, false);
CNV_05_050_21:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_21Tom', 2, , , 0, false);
CNV_05_050_22:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_22Jul', 1, , , 0, false);
CNV_05_050_23:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_23Tom', 2, , , 0, false);
CNV_05_050_24:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_050_24Jul', 1, , , 0, false);
    EndConversation(false);
HallwayPickUp:
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, 'WindowWait', 1, Vect(-4632.000000, -2791.000000, -756.000000), , 'MeetingRoomWindowPause', , , , 0.1, MOVE_StandWalkSlow, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.800000);
    WaitForGoal(GOAL_Wait, 1, , 'WindowWait');
    Goal_Set(1, GOAL_Anim, 'PickUpLap', 9, , , 'EExecLaptop', , 'LtopStNmPd0', false, , , , , true, false, , true, , , , None, 1, 'Mallette', 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'PickUpLap');
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopInHand, 1, PEDVMT_SetTo);
GotoOps:
    Log("The exec goes to the operations room");
    ChangeVariableValue(V05_Displace01(Level.VarObject).LaptopLocation, 32, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-988.971436, -2619.794922, -1268.668213), , 'ConfExecutiveCoverPoint', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    FollowerLeader(true, 2, 1);
    SendUnrealEvent('ExecPolOpsPause', 'Activate');
    End();
ConfProjector:
    Log("Player interacts with the conference room projector.");
    CheckVariables(ConfProjectorProgress, PEDOT_Equal, 1, 'GEN_05_100_02');
    CheckVariables(ConfProjectorProgress, PEDOT_Equal, 2, 'GEN_05_100_03');
    CheckVariables(ConfProjectorProgress, PEDOT_Equal, 3, 'GEN_05_100_04');
    CheckVariables(ConfProjectorProgress, PEDOT_Equal, 4, 'GEN_05_100_05');
    CheckVariables(ConfProjectorProgress, PEDOT_Equal, 5, 'GEN_05_100_06');
    CheckVariables(ConfProjectorProgress, PEDOT_Equal, 6, 'GEN_05_100_07');
    CheckVariables(ConfProjectorProgress, PEDOT_Equal, 7, 'GEN_05_100_08');
    CheckVariables(ConfProjectorProgress, PEDOT_Equal, 8, 'GEN_05_100_09');
    CheckVariables(ConfProjectorProgress, PEDOT_Equal, 9, 'Blank');
GEN_05_100_01:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_05_Displace01_ConferenceEvents", "Speech_0031L", "Localization\\P_05_Displace01"), Sound'SCX_Voice_05Displace.Play_GEN_05_100_01Nar', 0, 0, , 0, false);
    EndConversation(false);
    Log("before set flag");
    ChangeVariableValue(ConfProjectorProgress, 1, PEDVMT_SetTo);
    Log("set flag");
    End();
GEN_05_100_02:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_05Displace.Play_GEN_05_100_02Nar', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(ConfProjectorProgress, 2, PEDVMT_SetTo);
    End();
GEN_05_100_03:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_05Displace.Play_GEN_05_100_03Nar', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(ConfProjectorProgress, 3, PEDVMT_SetTo);
    End();
GEN_05_100_04:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_05Displace.Play_GEN_05_100_04Nar', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(ConfProjectorProgress, 4, PEDVMT_SetTo);
    End();
GEN_05_100_05:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_05Displace.Play_GEN_05_100_05Nar', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(ConfProjectorProgress, 5, PEDVMT_SetTo);
    End();
GEN_05_100_06:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_05Displace.Play_GEN_05_100_06Nar', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(ConfProjectorProgress, 6, PEDVMT_SetTo);
    End();
GEN_05_100_07:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_05Displace.Play_GEN_05_100_07Nar', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(ConfProjectorProgress, 7, PEDVMT_SetTo);
    End();
GEN_05_100_08:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_05Displace.Play_GEN_05_100_08Nar', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(ConfProjectorProgress, 8, PEDVMT_SetTo);
    End();
GEN_05_100_09:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_05Displace.Play_GEN_05_100_09Nar', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(ConfProjectorProgress, 9, PEDVMT_SetTo);
    End();
Blank:
    ChangeVariableValue(ConfProjectorProgress, 0, PEDVMT_SetTo);
    End();
    Log("Reactivation of exec/pol and teleport.");
StopGoals:
    Log("Cancels all Previous behaviors of exec and pol.");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

