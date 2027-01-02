//=============================================================================
// P_11_KokuboSosho_AlarmCheck
//=============================================================================
class P_11_KokuboSosho_AlarmCheck extends EPattern;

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
    Log("Pattern for background checks for alarm comm launching.");
NumberOneAlarmCheck:
    Log("Background check for alarm level one.");
    Sleep(3);
    CheckAlertLevel(0, 'CommOneAlarmCheck');
    Jump('NumberOneAlarmCheck');
    End();
CommOneAlarmCheck:
    Log("When alarm one recognized, launches speech event.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BeenCaptured, PEDOT_Equal, 1, 'ThEnd');
    CheckVariables(V11_KokuboSosho(Level.VarObject).FailFlag, PEDOT_Equal, 1, 'ThEnd');
    SendPatternEvent('Comm', 'AlarmOneCommunications');
    Jump('NumberTwoAlarmCheck');
    End();
NumberTwoAlarmCheck:
    Log("Background check for alarm level two.");
    Sleep(3);
    CheckAlertLevel(1, 'CommTwoAlarmCheck');
    Jump('NumberTwoAlarmCheck');
    End();
CommTwoAlarmCheck:
    Log("When alarm two recognized, launches speech event.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BeenCaptured, PEDOT_Equal, 1, 'ThEnd');
    CheckVariables(V11_KokuboSosho(Level.VarObject).FailFlag, PEDOT_Equal, 1, 'ThEnd');
    SendPatternEvent('Comm', 'AlarmTwoCommunications');
    Jump('NumberThreeAlarmCheck');
    End();
NumberThreeAlarmCheck:
    Log("Background check for alarm level three.");
    Sleep(3);
    CheckAlertLevel(2, 'CommThreeAlarmCheck');
    Jump('NumberThreeAlarmCheck');
    End();
CommThreeAlarmCheck:
    Log("When alarm three recognized, launches speech event.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BeenCaptured, PEDOT_Equal, 1, 'ThEnd');
    CheckVariables(V11_KokuboSosho(Level.VarObject).FailFlag, PEDOT_Equal, 1, 'ThEnd');
    SendPatternEvent('Comm', 'AlarmThreeCommunications');
    Jump('NumberFourAlarmCheck');
    End();
NumberFourAlarmCheck:
    Log("Background check for alarm level four.");
    Sleep(3);
    CheckAlertLevel(3, 'CommFourAlarmCheck');
    Jump('NumberFourAlarmCheck');
    End();
CommFourAlarmCheck:
    Log("When alarm four recognized, launches speech event.");
    CheckVariables(V11_KokuboSosho(Level.VarObject).BeenCaptured, PEDOT_Equal, 1, 'ThEnd');
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).BaseAlertActive, 1, PEDVMT_SetTo);
    SendPatternEvent('WaitsHiroshi', 'TheEnd');
    SendPatternEvent('WaitsShigekazu', 'TheEnd');
    CheckVariables(V11_KokuboSosho(Level.VarObject).FailFlag, PEDOT_Equal, 1, 'ThEnd');
    SendPatternEvent('Comm', 'BaseAlertCommunications');
    End();
ISDFflickerLoop:
    Log("Loops hard flicker.");
    Sleep(0.10 + FRand() * (0.20 - 0.10));
    SendUnrealEvent('RealFlicker', 'Toggle');
    JumpRandom('ISDFflickerLoop', 0.75, 'ISDFflickerLoopB', 1.00, , , , , ,);
    End();
ISDFflickerLoopB:
    Log("Loops hard flicker b.");
    Sleep(0.30 + FRand() * (0.50 - 0.30));
    SendUnrealEvent('RealFlicker', 'Toggle');
    JumpRandom('ISDFflickerLoop', 0.75, 'ISDFflickerLoopB', 1.00, 'NumberOneAlarmCheck', 1.00, , , ,);
    End();
AlarmReduced:
    Log("AlarmReduced");
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_AlarmCheck", "POPUPMESSAGE_0001", false, false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_AlarmCheck", "POPUPMESSAGE_0002", false, false);
    PopUpMessage("Localization\\P_11_KokuboSosho", "P_11_KokuboSosho_AlarmCheck", "POPUPMESSAGE_0003", false, false);
    End();
ThEnd:
    Log("Ends pattern");
    End();
TheEndFromCapture:
    Log("Ends pattern after capture.");
    Sleep(2.50);
    GoToBaseAlert('CentralServers');
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).BaseAlertActive, 1, PEDVMT_SetTo);
    SendPatternEvent('WaitsHiroshi', 'TheEnd');
    SendPatternEvent('WaitsShigekazu', 'TheEnd');
    End();
PEDEnd:
    End();
}

