//=============================================================================
// P_04_Penthouse_Gnome_help
//=============================================================================
class P_04_Penthouse_Gnome_help extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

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
        if (P.name == 'EDvorakTechnicianGnome0')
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
    Log("This pattern deals with all the communications of the gnome that can help Sam in the server room.");
Gnome_Dials:
    Log("************************* Sam talks to the Gnome ********************************");
    CheckVariables(V04_Penthouse(Level.VarObject).ProgramON, PEDOT_Equal, 1, 'No_more_help');
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Is_rude, PEDOT_Equal, 1, 'Rude');
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_seer, PEDOT_Equal, 1, 'No_more_help');
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Wins, PEDOT_Equal, 1, 'No_more_help');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'Help');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_3, PEDOT_Equal, 1, 'Gnome');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_2, PEDOT_Equal, 1, 'Dvorak');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_1, PEDOT_Equal, 1, 'Jigger');
first_contact:
    Log("This label is triggered when Sam talks to the gnome for the first time [dial1]");
    Goal_Set(1, GOAL_Anim, '666', 1, , 'ESam', , , 'LC04gnome_wait01', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    BeginConversation(TR_GNOME, 1, , , , , , , , , , , , , , true, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_01Fis', 0, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'ahem', 4, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.8, , , false);
    Goal_Set(1, GOAL_Anim, 'dvorak', 3, , 'ESam', , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Goal_Set(1, GOAL_Anim, 'offlimits', 2, , 'ESam', , , 'TalkStNmFd1_TkCm01', false, , , , , false, false, , false, , , , None, 0, , 0.2, , , true);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_02Gno', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_03Fis', 0, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Wait, 'wellahem', 4, Vect(0.000000, 0.000000, 0.000000), , , , 'TalkStNmFd1_TkCm02', , 4, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.4, , 0.000000);
    Goal_Set(1, GOAL_Anim, 'no', 3, , 'ESam', , , 'TalkStNmFd1_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_04Gno', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_05Fis', 0, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'SuchARush', 5, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Fancy', 4, , 'ESam', , , 'TalkStNmFd1_TkEg01', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_06Gno', 1, , , 0, false);
    Log("");
    EndConversation(false);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).gnome_dial_1, 1, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, 'Reset', 9, , , , , 'LC04gnome_wait01', false, , , , , false, true, , false, , , , None, 1, , 0.8, , , false);
    SendPatternEvent('G_A', 'Wait01');
    Sleep(2);
    SendPatternEvent('G_L', 'Weird');
    End();
Jigger:
    Log("****************************** You're going to find Dvorak...[dial 2] ************************");
    SendPatternEvent('G_A', 'End');
    Goal_Set(1, GOAL_Anim, '666', 1, , 'ESam', , , 'LC04gnome_wait01', false, , , , , false, false, , false, , , , None, 0, , 1, , , false);
    BeginConversation(TR_GNOME, 1, , , , , , , , , , , , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'RemindsMe', 4, , 'ESam', , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 1, , 0.8, , , false);
    Goal_Set(1, GOAL_Anim, 'AhJiggers', 3, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'listen', 2, , 'ESam', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_11Gno', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_12Fis', 0, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'OhWell', 4, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'askyou', 3, , 'ESam', , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_13Gno', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_14Fis', 0, , , 0, false);
    Log("");
    SendPatternEvent('G_A', 'Position1');
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_15Gno', 1, , , 0, false);
    Log("");
    EndConversation(false);
    Log("c dingue...");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).gnome_dial_2, 1, PEDVMT_SetTo);
    End();
default_dial2:
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 9, Vect(5155.959473, 2150.292236, 4748.000488), , 'Gnome_dvorak', , , , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Dvorak:
    Log("**************************** conversation near the dvorak [dial 3]************************* ");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Gnome_In_the_Dvorak, 1, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).Gnome_In_the_Dvorak, PEDOT_Equal, 0, 'end');
    Goal_Set(1, GOAL_Anim, '666', 1, , 'ESam', , , 'LC04gnome_wait01', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    BeginConversation(TR_GNOME, 1, , , , , , , , , , , , , , true, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'thisis', 2, , 'ECustomObjectiveInteraction_Outputs', , , 'TalkStNmFd1_TkEg02', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'ahhaha', 2, , 'ESam', , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.8, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_16Gno', 1, , , 0, false);
    Log("");
    SendPatternEvent('obj', 'PO3_OK');
    EndConversation(false);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).gnome_dial_3, 1, PEDVMT_SetTo);
    SendPatternEvent('G_L', 'dvorak');
    SendPatternEvent('G_A', 'Wait_Dvorak');
    End();
Gnome:
    Log("************************** We learn some about the gnome [dial 4] **********************");
    SendPatternEvent('G_A', 'End');
    Goal_Set(1, GOAL_Anim, '666', 1, , 'ESam', , , 'LC04gnome_wait01', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    BeginConversation(TR_GNOME, 1, , , , , , , , , , , , , , true, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_22Fis', 0, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Imkeeper', 3, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.8, , , false);
    Goal_Set(1, GOAL_Anim, 'thankyoumost', 2, , 'ESam', , , 'TalkStNmFd1_TkCm04', false, , , , , false, false, , false, , , , None, 0, , 0.2, , , true);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_23Gno', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_24Fis', 0, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Wouldnt', 3, , 'ESam', , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Goal_Set(1, GOAL_Anim, 'DvorakIs', 4, , , , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_25Gno', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_26Fis', 0, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'DvorakIs', 5, , , , , 'TalkStNmFd1_TkEg01', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'axiom', 4, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'encodes', 3, , , , , 'TalkStNmFd1_TkCm03', false, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    SendPatternEvent('G_A', 'Position3');
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_27Gno', 1, , , 0, false);
    Log("");
    Sleep(2);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).gnome_dial_4, 1, PEDVMT_SetTo);
    SendPatternEvent('G_L', 'Outputs');
    EndConversation(false);
    End();
Help:
    Log("******************* Conversations when the gnome helps Sam ********************");
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 1, 'No_more_help');
Help1:
    Log("********************************* Sam needs help to retrieve outputs **********************");
    SendPatternEvent('G_A', 'End');
    Goal_Set(1, GOAL_Anim, '666', 1, , 'ESam', , , 'LC04gnome_wait01', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    BeginConversation(TR_GNOME, 1, , , , , , , , , , , , , , true, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_40Fis', 0, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'Indeed', 4, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.8, , , false);
    Goal_Set(1, GOAL_Anim, 'whatcanI', 3, , 'ESam', , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , true);
    Goal_Set(1, GOAL_Anim, 'wait', 2, , 'ESam', , , 'TalkStNmFd1_TkCm01', false, , , , , false, false, , false, , , , None, 0, , 0.2, , , true);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_41Gno', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_42Fis', 0, , , 0, false);
    Log("");
    ResetGoals(1, '');
    SendPatternEvent('G_A', 'Position4');
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_43Gno', 1, , , 0, false);
    Log("");
    EndConversation(false);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).gnome_help_1, 1, PEDVMT_SetTo);
    End();
No_more_help:
    Log("************************ loops for the Gnome if the player tries to talk to him more ************************");
    Sleep(1);
    JumpRandom('B', 0.50, 'C', 1.00, , , , , ,);
    End();
B:
    BeginConversation(TR_GNOME, 3, , , , , , , , , , , , , , true, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_52Gno', 1, , , 0, false);
    Log("");
    EndConversation(false);
    End();
C:
    BeginConversation(TR_GNOME, 3, , , , , , , , , , , , , , true, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_53Gno', 1, , , 0, false);
    Log("");
    EndConversation(false);
    End();
Rude:
    Log("***************************** Happens if player fast-forwards through any of the gnome's lines or if the player abandons the gnome ********************************");
    JumpRandom('Rude1', 0.50, 'Rude2', 1.00, , , , , ,);
Rude1:
    BeginConversation(TR_GNOME, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_01Gno', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).gnome_upset_1, 1, PEDVMT_SetTo);
    End();
Rude2:
    BeginConversation(TR_GNOME, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_02Gno', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).gnome_upset_2, 1, PEDVMT_SetTo);
    Sleep(2);
end:
    End();
end_progON:
    BeginConversation(TR_GNOME, 1, , , , , , , , , , , , , , true, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

