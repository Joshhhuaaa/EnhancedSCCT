//=============================================================================
// P_06_Hokkaido_AlarmComms
//=============================================================================
class P_06_Hokkaido_AlarmComms extends EPattern;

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
        if (P.name == 'EAIGenericNPC15')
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
    Log("This Pattern deals with all the Alarm Comms");
AlarmWarningA:
    Log("If Sam triggers the first alarm");
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_AlarmComms", "POPUPMESSAGE_0001", false, false);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_06_Hokkaido_AlarmComms", "Speech_0002L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_040_01LAM', 1, 0, , 0, false);
    EndConversation(false);
    End();
AlarmWarningB:
    Log("If Sam triggers the second alarm");
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_AlarmComms", "POPUPMESSAGE_0003", false, false);
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_AlarmComms", "Note_0013L");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_06_Hokkaido_AlarmComms", "Speech_0004L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_040_02Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AlarmWarningC:
    Log("If Sam triggers the third alarm");
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_AlarmComms", "POPUPMESSAGE_0005", false, false);
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_AlarmComms", "Note_0014L");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_06_Hokkaido_AlarmComms", "Speech_0006L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_040_03LAM', 1, 0, , 0, false);
    EndConversation(false);
    End();
AlarmWarningBase:
    Log("If Sam triggers the base alarm");
    CheckVariables(V06_Hokkaido(Level.VarObject).PrimaryOBJCompleted, PEDOT_LessThenOrEqual, 1, 'AlarmWarningBaseA');
    CheckVariables(V06_Hokkaido(Level.VarObject).PrimaryOBJCompleted, PEDOT_Equal, 3, 'AlarmWarningBaseB');
    CheckVariables(V06_Hokkaido(Level.VarObject).B_LicencePlates_Given, PEDOT_Equal, 0, 'AlarmWarningBaseB');
AlarmWarningBaseA:
    Log("If Sam triggers the base alarm and has NOT completed his objectives");
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_AlarmComms", "POPUPMESSAGE_0007", false, false);
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_AlarmComms", "Note_0015L");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_AlarmComms", "Speech_0008L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_040_99Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_AlarmComms", "Speech_0009L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_040_04Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
AlarmWarningBaseB:
    Log("If Sam triggers the base alarm and has already completed his objectives");
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_AlarmComms", "POPUPMESSAGE_0010", false, false);
    AddNote("Localization\\P_06_Hokkaido", "P_06_Hokkaido_AlarmComms", "Note_0016L");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_AlarmComms", "Speech_0011L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_040_99Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_AlarmComms", "Speech_0012L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_040_05Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

