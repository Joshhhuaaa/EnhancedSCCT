//=============================================================================
// P_01_Panama_MeetingRoom
//=============================================================================
class P_01_Panama_MeetingRoom extends EPattern;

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
LoadingSceenText:
    Log("");
    AddNote("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "Note_0004L");
Note1:
    Log("P_MeetingRoom*****************************(Label)***Note1");
    AddNote("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "Note_0005L");
    SendUnrealEvent('EKeyPad5', 'EVENT_ShowCode');
    End();
Note2:
    Log("P_MeetingRoom*****************************(Label)***Note2");
    AddNote("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "Note_0006L");
    SendUnrealEvent('EKeyPad1', 'EVENT_ShowCode');
    End();
Note3:
    Log("P_MeetingRoom*****************************(Label)***Note3");
    AddNote("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "Note_0007L");
    SendUnrealEvent('EKeyPad2', 'EVENT_ShowCode');
    SendUnrealEvent('EKeyPad5', 'EVENT_ShowCode');
    End();
Note4:
    Log("P_MeetingRoom*****************************(Label)***Note4");
    AddNote("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "Note_0008L");
    SendUnrealEvent('EKeyPad3', 'EVENT_ShowCode');
    End();
Note5:
    Log("P_MeetingRoom*****************************(Label)***Note5");
    AddNote("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "Note_0009L");
    SendUnrealEvent('EKeyPad4', 'EVENT_ShowCode');
    End();
Note6:
    Log("P_MeetingRoom*****************************(Label)***Note6");
    AddNote("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "Note_0010L");
    End();
InteogatVpNotes:
    Log("P_MeetingRoom*****************************(Label)***InteogatVpNotes");
    AddNote("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "Note_0011L");
    SendUnrealEvent('EKeyPad3', 'EVENT_ShowCode');
    AddNote("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "Note_0012L");
    SendUnrealEvent('EKeyPad4', 'EVENT_ShowCode');
    End();
ArchavePopUpMessage:
    Log("P_MeetingRoom*****************************(Label)***ArchavePopUpMessage");
    PopUpMessage("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "POPUPMESSAGE_0013", false, false);
    End();
ServerPopUpMessage:
    Log("P_MeetingRoom*****************************(Label)***ServerPopUpMessage");
    PopUpMessage("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "POPUPMESSAGE_0014", false, false);
    End();
ExtractionPopUpMessage:
    Log("P_MeetingRoom*****************************(Label)***ExtractionPopUpMessage");
    PopUpMessage("Localization\\P_01_Panama", "P_01_Panama_MeetingRoom", "POPUPMESSAGE_0015", false, false);
    End();
SetLevelVariableVPUsedForRetinalScan:
    Log("P_MeetingRoom*****************************(Label)***SetLevelVariableVPUsedForRetinalScan");
    ChangeVariableValue(V01_Panama(Level.VarObject).VPUsedForeRetinalScan, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

