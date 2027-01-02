//=============================================================================
// P_02_CargoShip_AlarmManager
//=============================================================================
class P_02_CargoShip_AlarmManager extends EPattern;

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
CheckAlertLevel1:
    Log("P_AlarmManager************************(Label)**CheckAlertLevel1");
CheckAlarmOne:
    CheckAlertLevel(0, 'AlarmLevel1');
    Sleep(1);
    Jump('CheckAlarmOne');
CheckAlertLevel2:
    Log("P_AlarmManager************************(Label)**CheckAlertLevel2");
CheckAlarmTwo:
    CheckAlertLevel(1, 'AlarmLevel2');
    Sleep(1);
    Jump('CheckAlarmTwo');
CheckAlertLevel3:
    Log("P_AlarmManager************************(Label)**CheckAlertLevel3");
CheckAlarmThree:
    CheckAlertLevel(2, 'AlarmLevel3');
    Sleep(1);
    Jump('CheckAlarmThree');
CheckBaseAlert:
    Log("P_AlarmManager************************(Label)**CheckBaseAlert");
CheckAlarmBaseAlert:
    CheckAlertLevel(3, 'BaseAlert');
    Sleep(1);
    Jump('CheckAlarmBaseAlert');
AlarmLevel1:
    Log("P_AlarmManager************************(Label)**AlarmLevel1");
    SendPatternEvent('LambertComms', 'FirstAlarmSpeech');
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_AlarmManager", "POPUPMESSAGE_0001", false, false);
    ChangeVariableValue(V02_CargoShip(Level.VarObject).AlarmLevel1, 1, PEDVMT_SetTo);
    Jump('CheckAlertLevel2');
    End();
AlarmLevel2:
    Log("P_AlarmManager************************(Label)**AlarmLevel2");
    SendPatternEvent('LambertComms', 'SecondAndThirdAlarmSpeech');
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_AlarmManager", "POPUPMESSAGE_0002", false, false);
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_AlarmManager", "Note_0005L");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).AlarmLevel2, 1, PEDVMT_SetTo);
    Jump('CheckAlertLevel3');
    End();
AlarmLevel3:
    Log("P_AlarmManager************************(Label)**AlarmLevel3");
    SendPatternEvent('LambertComms', 'SecondAndThirdAlarmSpeech');
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_AlarmManager", "POPUPMESSAGE_0003", false, false);
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_AlarmManager", "Note_0006L");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).AlarmLevel3, 1, PEDVMT_SetTo);
    Jump('CheckBaseAlert');
    End();
BaseAlert:
    Log("P_AlarmManager************************(Label)**BaseAlert");
    SendPatternEvent('LambertComms', 'BaseAlertSpeech');
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_AlarmManager", "POPUPMESSAGE_0004", false, false);
    AddNote("Localization\\P_02_CargoShip", "P_02_CargoShip_AlarmManager", "Note_0007L");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

