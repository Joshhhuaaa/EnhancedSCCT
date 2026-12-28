//=============================================================================
// P_09_SeoulTwo_Laser
//=============================================================================
class P_09_SeoulTwo_Laser extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int airstrike_one;
var int interupt_convo;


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

    strOutput = strOutput @ "airstrike_one =" @ airstrike_one $ "LINE_BREAK";
    strOutput = strOutput @ "interupt_convo =" @ interupt_convo $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ELambert0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    airstrike_one = 0;
    interupt_convo = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Controls Laser designation event");
    Log("controls the speech at the plane");
plane:
    Log("plane pattern");
    AddNote("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Laser", "Note_0010L");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0024L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_99Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0014L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_04Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0015L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_05Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0016L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_06Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0017L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_07Lam', 1, 0, , 0, false);
    EndConversation(false);
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).plane_convo_end, 1, PEDVMT_SetTo);
    End();
    Log("summary to replace where needed");
    End();
plane_nopilots:
    Log("");
    AddNote("Localization\\P_09_SeoulTwo", "P_09_SeoulTwo_Laser", "Note_0023L");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0019L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_08Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0020L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_09Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0021L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_10Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0022L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_11Fis', 0, 0, , 0, false);
    EndConversation(false);
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).plane_convo_end, 1, PEDVMT_SetTo);
    End();
    Log("controls the actual aristrike");
Airstrike:
    Log("");
    CheckVariables(airstrike_one, PEDOT_Equal, 1, 'ReTarget');
    ChangeVariableValue(airstrike_one, 1, PEDVMT_SetTo);
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).Laser_Start, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotAsafe, PEDOT_Equal, 0, 'GodForgive');
    CheckVariables(V09_SeoulTwo(Level.VarObject).PilotBsafe, PEDOT_Equal, 0, 'GodForgive');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Jump('inbound');
GodForgive:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0001L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_35Fis', 0, 0, , 0, false);
inbound:
    Log("");
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0002L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_24Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0003L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_25Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0004L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_26Pil', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0005L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_27Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
EEVinterupt:
    Log("to impliment if sam stops paint");
    CheckVariables(interupt_convo, PEDOT_Equal, 1, 'end');
    CheckVariables(V09_SeoulTwo(Level.VarObject).Laser_Complete, PEDOT_Equal, 1, 'end');
    ChangeVariableValue(interupt_convo, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0006L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_28Pil', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0007L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_29Lam', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0008L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_30Fis', 0, 0, , 0, false);
    EndConversation(false);
end:
    End();
ReTarget:
    Log("to impliment if sam regains paint");
    CheckVariables(V09_SeoulTwo(Level.VarObject).Laser_Complete, PEDOT_Equal, 1, 'end');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_09_SeoulTwo_Laser", "Speech_0009L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_COM_09_010_31Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

