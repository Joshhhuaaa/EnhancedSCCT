//=============================================================================
// P_04_Penthouse_Gnome_stunned
//=============================================================================
class P_04_Penthouse_Gnome_stunned extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int conversation_done;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[2])
                EventJump('Gnome_Knocked');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "conversation_done =" @ conversation_done $ "LINE_BREAK";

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
        if (P.name == 'EDvorakTechnicianGnome0')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    conversation_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with the conversation after Sam has knock out the Gnome");
Loop_Stun:
    Log("************** Loop about knocking out the gnome is launched ******************");
Loop:
    Sleep(3);
    Jump('Loop');
    End();
Gnome_Knocked:
    Log("*********************** Sam has knocked the gnome **************************");
    CheckVariables(conversation_done, PEDOT_Equal, 1, 'End');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 0, 'SetFlag');
    CheckVariables(V04_Penthouse(Level.VarObject).ProgramON, PEDOT_Equal, 0, 'SetFlag');
    SendPatternEvent('DPM', 'Gnome_out');
SetFlag:
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Gnome_killed, 1, PEDVMT_SetTo);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).gnome_help_1, 0, PEDVMT_SetTo);
    ChangeVariableValue(conversation_done, 1, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).Sam_Wins, PEDOT_Equal, 1, 'If_Sam_Won');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_stunned", "Speech_0001L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_11Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_stunned", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_12Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_stunned", "Speech_0003L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_13Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
If_Sam_Won:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_stunned", "Speech_0004L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_11Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_stunned", "Speech_0005L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_stunned", "Speech_0006L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_08Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_stunned", "Speech_0007L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_09Fis', 0, 0, , 0, false);
    EndConversation(false);
End:
    End();
PEDEnd:
    End();
}

