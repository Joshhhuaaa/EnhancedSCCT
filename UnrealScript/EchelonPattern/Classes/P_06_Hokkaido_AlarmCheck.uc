//=============================================================================
// P_06_Hokkaido_AlarmCheck
//=============================================================================
class P_06_Hokkaido_AlarmCheck extends EPattern;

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
    Log("This pattern handles all alarm checking");
NumberOneAlarmCheck:
    Log("Checks if alarm one is sounded");
LoopyPoopy:
    Sleep(3);
    CheckAlertLevel(0, 'CommOneAlarmCheck');
    Jump('LoopyPoopy');
    End();
CommOneAlarmCheck:
    Log("Launches alarm comm one.");
    SendPatternEvent('AlarmComms', 'AlarmWarningA');
    Jump('NumberTwoAlarmCheck');
    End();
NumberTwoAlarmCheck:
    Log("Checks if alarm two is sounded");
LoopyPoopy2:
    Sleep(3);
    CheckAlertLevel(1, 'CommTwoAlarmCheck');
    Jump('LoopyPoopy2');
    End();
CommTwoAlarmCheck:
    Log("Launches alarm comm two.");
    SendPatternEvent('AlarmComms', 'AlarmWarningB');
    Jump('NumberThreeAlarmCheck');
    End();
NumberThreeAlarmCheck:
    Log("Checks if alarm three is sounded");
LoopyPoopy3:
    Sleep(3);
    CheckAlertLevel(2, 'CommThreeAlarmCheck');
    Jump('LoopyPoopy3');
    End();
CommThreeAlarmCheck:
    Log("Launches alarm comm three.");
    SendPatternEvent('AlarmComms', 'AlarmWarningC');
    Jump('NumberFourAlarmCheck');
    End();
NumberFourAlarmCheck:
    Log("Checks if alarm four is sounded");
LoopyPoopy4:
    Sleep(3);
    CheckAlertLevel(3, 'CommFourAlarmCheck');
    Jump('LoopyPoopy4');
    End();
CommFourAlarmCheck:
    Log("Launches alarm comm four.");
    SendPatternEvent('AlarmComms', 'AlarmWarningBase');
    SendPatternEvent('Obj', 'MissionDisaster');
    Jump('TheEnd');
    End();
TheEnd:
    Log("Ends pattern.");
    End();
PEDEnd:
    End();
}

