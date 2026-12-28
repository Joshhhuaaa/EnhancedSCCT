//=============================================================================
// P_04_Penthouse_Gnome_killed
//=============================================================================
class P_04_Penthouse_Gnome_killed extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Gnome_complains;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[2])
                EventJump('Kill');
            break;
        case AI_HEAR_RICOCHET:
            if (TriggerActor == Members[2])
                EventJump('Gnome_Upset');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "Gnome_complains =" @ Gnome_complains $ "LINE_BREAK";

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
    Gnome_complains = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern is used when the Gnome has been killed");
Loop_killing:
    Log("**************** loop for killing the gnome is launched ****************");
    SendPatternEvent('G_S', 'Loop_Stun');
Loop:
    Sleep(3);
    Jump('Loop');
    End();
Kill:
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 0, 'SetFlag');
    CheckVariables(V04_Penthouse(Level.VarObject).ProgramON, PEDOT_Equal, 0, 'SetFlag');
    SendPatternEvent('DPM', 'Gnome_out');
SetFlag:
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Gnome_killed, 1, PEDVMT_SetTo);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).gnome_help_1, 0, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).First_kill, PEDOT_Equal, 1, 'Gnome_killed_2');
Gnome_killed:
    Log("************************** Sam fucked up.... *********************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).First_kill, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_killed", "Speech_0001L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_06Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_killed", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_killed", "Speech_0003L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_08Lam', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Gnome_killed", "Speech_0004L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_09Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
Gnome_killed_2:
    Log("************************ Sam fucked up for the 2 time **********************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Sam_Is_A_Killer, 1, PEDVMT_SetTo);
    SendUnrealEvent('ELambert', 'ZeroStats');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_Gnome_killed", "Speech_0005L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_020_10Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Gnome_Upset:
    Log("********************* Sam shooted the gnome but missed him **********");
    CheckVariables(Gnome_complains, PEDOT_Equal, 1, 'Loop');
    ChangeVariableValue(Gnome_complains, 1, PEDVMT_SetTo);
    SendPatternEvent('Gnome_Upset', 'Gnome_Upset');
    End();
PEDEnd:
    End();
}

