//=============================================================================
// P_10_Bathhouse_EventPlayerNotes
//=============================================================================
class P_10_Bathhouse_EventPlayerNotes extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Sam.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int SpyMeetingObjReminder;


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

    strOutput = strOutput @ "SpyMeetingObjReminder =" @ SpyMeetingObjReminder $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    if (!bInit)
    {
		bInit = true;
    SpyMeetingObjReminder = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartEventPlayerNotesPattern:
    Log("");
AmmoMassageRoom:
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_EventPlayerNotes", "Note_0002L");
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_EventPlayerNotes", "Note_0010L");
    End();
DrainageTunnel:
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_EventPlayerNotes", "Note_0003L");
    End();
RestaurantMedkit:
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_EventPlayerNotes", "Note_0004L");
    End();
PrivateShowersMedKit:
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_EventPlayerNotes", "Note_0009L");
    End();
FindShetlandContactObjReminder:
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_EventPlayerNotes", "POPUPMESSAGE_0006", false, false);
    End();
SpyMeetingObjReminder:
    Log("");
    CheckVariables(V10_Bathhouse(Level.VarObject).OBJ_10_P_10, PEDOT_Equal, 0, 'StopEventPlayerNotesPattern');
    CheckVariables(SpyMeetingObjReminder, PEDOT_Equal, 1, 'StopEventPlayerNotesPattern');
    ChangeVariableValue(SpyMeetingObjReminder, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_EventPlayerNotes", "POPUPMESSAGE_0007", false, false);
    End();
EliminateShetlandObjReminder:
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_EventPlayerNotes", "POPUPMESSAGE_0008", false, false);
    End();
SamGenericsStink:
    Log("");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Env_Stinky', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsHumid:
    Log("Sam humid comment");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Wea_HumidArea', 0, , , 0, false);
    EndConversation(false);
    End();
StopEventPlayerNotesPattern:
    Log("");
    End();
PEDEnd:
    End();
}

