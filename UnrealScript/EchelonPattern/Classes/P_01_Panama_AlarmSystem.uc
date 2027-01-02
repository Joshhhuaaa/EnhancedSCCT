//=============================================================================
// P_01_Panama_AlarmSystem
//=============================================================================
class P_01_Panama_AlarmSystem extends EPattern;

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
CheckAlarmLevel1:
    Log("P_01_Panama_AlarmSystem*****************************(Label)****CheckAlarmLevel1");
CheckLevel1:
    CheckAlertLevel(0, 'AlarmLevel1');
    Sleep(1.5);
    Jump('CheckLevel1');
    End();
CheckAlarmLevel2:
    Log("P_01_Panama_AlarmSystem**************************(Label)*******CheckAlarmLevel2");
CheckLevel2:
    CheckAlertLevel(1, 'AlarmLevel2');
    Sleep(1.5);
    Jump('CheckLevel2');
    End();
CheckAlarmLevel3:
    Log("P_01_Panama_AlarmSystem*****************************(Label)****CheckAlarmLevel3");
CheckLevel3:
    CheckAlertLevel(2, 'AlarmLevel3');
    Sleep(1.5);
    Jump('CheckLevel3');
    End();
CheckAlarmBaseAlert:
    Log("P_01_Panama_AlarmSystem*****************************(Label)****CheckAlarmBaseAlert");
CheckBaseAlert:
    CheckAlertLevel(3, 'AlarmBaseAlert');
    Sleep(1.5);
    Jump('CheckBaseAlert');
    End();
AlarmLevel1:
    Log("P_01_Panama_AlarmSystem*****************************(Label)****AlarmLevel1");
    ChangeVariableValue(V01_Panama(Level.VarObject).AlarmLevel1, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_01_Panama", "P_01_Panama_AlarmSystem", "POPUPMESSAGE_0001", false, false);
    Jump('CheckAlarmLevel2');
    End();
AlarmLevel2:
    Log("P_01_Panama_AlarmSystem*****************************(Label)****AlarmLevel2");
    ChangeVariableValue(V01_Panama(Level.VarObject).AlarmLevel2, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_01_Panama", "P_01_Panama_AlarmSystem", "POPUPMESSAGE_0002", false, false);
    AddNote("Localization\\P_01_Panama", "P_01_Panama_AlarmSystem", "Note_0003L");
    Jump('CheckAlarmLevel3');
    End();
AlarmLevel3:
    Log("P_01_Panama_AlarmSystem*****************************(Label)****AlarmLevel3");
    PopUpMessage("Localization\\P_01_Panama", "P_01_Panama_AlarmSystem", "POPUPMESSAGE_0004", false, false);
    AddNote("Localization\\P_01_Panama", "P_01_Panama_AlarmSystem", "Note_0005L");
    ChangeVariableValue(V01_Panama(Level.VarObject).AlarmLevel3, 1, PEDVMT_SetTo);
    Jump('CheckAlarmBaseAlert');
    End();
AlarmBaseAlert:
    Log("P_01_Panama_AlarmSystem*****************************(Label)****AlarmBaseAlert");
    ChangeVariableValue(V01_Panama(Level.VarObject).AlarmBaseAlert, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_01_Panama", "P_01_Panama_AlarmSystem", "POPUPMESSAGE_0006", false, false);
    AddNote("Localization\\P_01_Panama", "P_01_Panama_AlarmSystem", "Note_0007L");
    End();
PEDEnd:
    End();
}

