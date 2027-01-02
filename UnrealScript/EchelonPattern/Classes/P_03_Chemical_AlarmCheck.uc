//=============================================================================
// P_03_Chemical_AlarmCheck
//=============================================================================
class P_03_Chemical_AlarmCheck extends EPattern;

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
    Sleep(3);
    CheckAlertLevel(0, 'CommOneAlarmCheck');
    Jump('NumberOneAlarmCheck');
    End();
CommOneAlarmCheck:
    Log("Launches alarm comm one.");
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_AlarmCheck", "POPUPMESSAGE_0001", false, false);
    Jump('NumberTwoAlarmCheck');
    End();
NumberTwoAlarmCheck:
    Log("Checks if alarm two is sounded");
    Sleep(3);
    CheckAlertLevel(1, 'CommTwoAlarmCheck');
    Jump('NumberTwoAlarmCheck');
    End();
CommTwoAlarmCheck:
    Log("Launches alarm comm two.");
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_AlarmCheck", "POPUPMESSAGE_0002", false, false);
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_AlarmCheck", "Note_0003L");
    Jump('NumberThreeAlarmCheck');
    End();
NumberThreeAlarmCheck:
    Log("Checks if alarm three is sounded");
    Sleep(3);
    CheckAlertLevel(2, 'CommThreeAlarmCheck');
    Jump('NumberThreeAlarmCheck');
    End();
CommThreeAlarmCheck:
    Log("Launches alarm comm three.");
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_AlarmCheck", "POPUPMESSAGE_0004", false, false);
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_AlarmCheck", "Note_0005L");
    Jump('NumberFourAlarmCheck');
    End();
NumberFourAlarmCheck:
    Log("Checks if alarm four is sounded");
    Sleep(3);
    CheckAlertLevel(3, 'CommFourAlarmCheck');
    Jump('NumberFourAlarmCheck');
    End();
CommFourAlarmCheck:
    Log("Launches alarm comm four.");
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_AlarmCheck", "POPUPMESSAGE_0006", false, false);
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_AlarmCheck", "Note_0007L");
    End();
TheEnd:
    End();
PEDEnd:
    End();
}

