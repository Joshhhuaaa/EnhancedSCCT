//=============================================================================
// P_04_Penthouse_Gnome_Lambert
//=============================================================================
class P_04_Penthouse_Gnome_Lambert extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int First_help;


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

    strOutput = strOutput @ "First_help =" @ First_help $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EAIGenericNPC29')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    First_help = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with all the conversations between Sam and the headquarterduring the Dvorak scene.");
    Log("");
Gnome_upset:
    Log("******************* Lines played if Sam has been rude **************************");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0049L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_03Fis', 0, 0, , 0, false);
on_your_own:
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0051L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("");
Sam_is_a_Seer:
    Log("****************************** Sam solves the problem without talking to anybody *******************************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Sam_seer, 1, PEDVMT_SetTo);
    SendPatternEvent('Obj', 'PO3_OK');
    SendPatternEvent('Obj', 'PO4');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0037L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_27Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0038L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_28Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0039L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_29Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0040L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_30Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0041L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_31Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0042L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_32Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0043L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_33Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
Success_of_the_Seer:
    Log("************************* Sam has the outputs (without any help) ********************");
    SendPatternEvent('obj', 'check_p');
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0044L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_34Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0045L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_35Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0046L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_36Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0047L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_37Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0048L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_38Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
    Log("");
Gnome_bypassed:
    Log("********************* Sam is in front of the Dvorak but has not consulted the gnome *********************************");
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_seer, PEDOT_Equal, 1, 'Instructions');
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , false, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0024L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_14Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0025L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_15Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Gnome_Useless:
    Log("**************************** the gnome has been skipped, killed or knocked out ****************************");
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_seer, PEDOT_Equal, 1, 'Instructions');
    CheckVariables(First_help, PEDOT_Equal, 1, 'Instructions');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'end');
    ChangeVariableValue(First_help, 1, PEDVMT_SetTo);
    SendPatternEvent('obj', 'po3_ok');
    SendPatternEvent('obj', 'PO4');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0026L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_16Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0027L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_17Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0028L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_18Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0029L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_19Lam', 1, 0, , 0, false);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Grim_Helps, 1, PEDVMT_SetTo);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0030L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_20Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0031L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_21Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0032L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_22Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
Grim_Helps:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    SendPatternEvent('obj', 'po3_ok');
    SendPatternEvent('obj', 'PO4');
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0052L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_19Lam', 1, 0, , 0, false);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Grim_Helps, 1, PEDVMT_SetTo);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0053L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_20Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0054L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_21Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0055L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_22Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("");
Instructions:
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).grim_instructions, PEDOT_Equal, 1, 'Fail_loops');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).grim_instructions, 1, PEDVMT_SetTo);
First_instructions:
    Log("************************ player fails to get through the puzzle on the first try ***********************");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0033L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_23Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
Fail_loops:
    Log("************************** a random message from Grim when Sam fail to retrieve outputs **************************");
    JumpRandom('A', 0.33, 'B', 0.66, 'C', 1.00, , , ,);
A:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0034L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_24Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
B:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0035L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_25Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
C:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0036L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_26Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("");
Weird:
    Log("*************************** First doubts : Lambert tell Sam to question the gnome ****************************");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , false, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0001L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_08Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0003L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_09Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0004L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_10Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Dvorak:
    Log("************************** headquarter conversation about dvorak ********************");
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , false, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0005L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_17Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0006L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_18Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0007L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_19Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0008L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_20Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0009L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_21Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Outputs:
    Log("********************** Grim explains how Dvorak works *********************");
    SendPatternEvent('obj', 'PO4');
    BeginConversation(TR_HEADQUARTER, 2, , , , , , , , , , , , , , false, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0010L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_28Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0011L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_29Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0014L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_30Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0015L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_31Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0016L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_32Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0017L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_33Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0018L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_34Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0019L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_35Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0020L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_36Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0021L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_37Gri', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0022L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_38Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_Lambert", "Speech_0023L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_39Gri', 1, 0, , 0, false);
    EndConversation(false);
end:
    End();
PEDEnd:
    End();
}

