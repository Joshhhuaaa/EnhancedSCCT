//=============================================================================
// P_10_Bathhouse_AlarmCheck
//=============================================================================
class P_10_Bathhouse_AlarmCheck extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlarmBase;
var int AlarmOne;
var int AlarmThree;
var int AlarmTwo;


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

    strOutput = strOutput @ "AlarmBase =" @ AlarmBase $ "LINE_BREAK";
    strOutput = strOutput @ "AlarmOne =" @ AlarmOne $ "LINE_BREAK";
    strOutput = strOutput @ "AlarmThree =" @ AlarmThree $ "LINE_BREAK";
    strOutput = strOutput @ "AlarmTwo =" @ AlarmTwo $ "LINE_BREAK";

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
    AlarmBase = 0;
    AlarmOne = 0;
    AlarmThree = 0;
    AlarmTwo = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartAlarmCheckPattern:
    Log("Alarm Check");
    Sleep(3);
    MultipleCheck(2, 2, 2, 2, 2, 2, 2, 2, AlarmOne, AlarmTwo, AlarmThree, AlarmBase, 1, 1, 1, 1, 'StopAlarmCheckPattern');
    CheckAlertLevel(0, 'CheckAlarmStateOne');
    CheckAlertLevel(1, 'CheckAlarmStateTwo');
    CheckAlertLevel(2, 'CheckAlarmStateThree');
    CheckAlertLevel(3, 'CheckAlarmStateBase');
    Jump('StartAlarmCheckPattern');
CheckAlarmStateOne:
    Log("CheckAlarmStateOne");
    CheckVariables(AlarmOne, PEDOT_Equal, 1, 'StartAlarmCheckPattern');
    ChangeVariableValue(AlarmOne, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_AlarmCheck", "POPUPMESSAGE_0001", false, false);
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_Alarm01');
    Jump('StartAlarmCheckPattern');
CheckAlarmStateTwo:
    Log("CheckAlarmStateTwo");
    CheckVariables(AlarmTwo, PEDOT_Equal, 1, 'StartAlarmCheckPattern');
    ChangeVariableValue(AlarmTwo, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_AlarmCheck", "POPUPMESSAGE_0008", false, false);
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_AlarmCheck", "Note_0009L");
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_Alarm02');
    Jump('StartAlarmCheckPattern');
CheckAlarmStateThree:
    Log("CheckAlarmStateThree");
    CheckVariables(AlarmThree, PEDOT_Equal, 1, 'StartAlarmCheckPattern');
    ChangeVariableValue(AlarmThree, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_AlarmCheck", "POPUPMESSAGE_0010", false, false);
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_AlarmCheck", "Note_0011L");
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_Alarm03');
    Jump('StartAlarmCheckPattern');
CheckAlarmStateBase:
    Log("CheckAlarmStateBase");
    CheckVariables(AlarmBase, PEDOT_Equal, 1, 'StartAlarmCheckPattern');
    ChangeVariableValue(AlarmBase, 1, PEDVMT_SetTo);
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, 1, PEDVMT_SetTo);
    PopUpMessage("Localization\\P_10_Bathhouse", "P_10_Bathhouse_AlarmCheck", "POPUPMESSAGE_0012", false, false);
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_AlarmCheck", "Note_0013L");
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_BaseAlert');
    Jump('StartAlarmCheckPattern');
StopAlarmCheckPattern:
    Log("");
    End();
PEDEnd:
    End();
}

