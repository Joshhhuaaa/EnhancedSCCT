//=============================================================================
// P_08_SeoulOne_PopUp
//=============================================================================
class P_08_SeoulOne_PopUp extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int NDTDrives_done;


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

    strOutput = strOutput @ "NDTDrives_done =" @ NDTDrives_done $ "LINE_BREAK";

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
    NDTDrives_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
POP_GoToRooftop:
    PopUpMessage("Localization\\P_08_SeoulOne", "P_08_SeoulOne_PopUp", "POPUPMESSAGE_0001", false, false);
    End();
POP_TapMCC:
    PopUpMessage("Localization\\P_08_SeoulOne", "P_08_SeoulOne_PopUp", "POPUPMESSAGE_0002", false, false);
    End();
POP_NDTDrives:
    CheckVariables(V08_SeoulOne(Level.VarObject).P10_completed, PEDOT_Equal, 1, 'EndThisPattern');
    PopUpMessage("Localization\\P_08_SeoulOne", "P_08_SeoulOne_PopUp", "POPUPMESSAGE_0005", false, false);
    End();
POP_EliteInterrogation:
    CheckVariables(V08_SeoulOne(Level.VarObject).P30_completed, PEDOT_Equal, 1, 'EndThisPattern');
    PopUpMessage("Localization\\P_08_SeoulOne", "P_08_SeoulOne_PopUp", "POPUPMESSAGE_0004", false, false);
EndThisPattern:
    End();
PEDEnd:
    End();
}

