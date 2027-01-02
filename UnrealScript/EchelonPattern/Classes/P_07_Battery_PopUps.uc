//=============================================================================
// P_07_Battery_PopUps
//=============================================================================
class P_07_Battery_PopUps extends EPattern;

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
POPIntentionalLaunch:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_PopUps", "POPUPMESSAGE_0001", false, false);
    End();
POPStopMissile:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_PopUps", "POPUPMESSAGE_0002", false, false);
    End();
POPTapLauncher:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_PopUps", "POPUPMESSAGE_0003", false, false);
    End();
POPAquireCodes:
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_PopUps", "POPUPMESSAGE_0004", false, false);
    End();
POPAbortMissile:
    CheckVariables(V07_Battery(Level.VarObject).AbortCodesObtained, PEDOT_Equal, 0, 'EndThisPattern');
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_PopUps", "POPUPMESSAGE_0005", false, false);
    SendUnrealEvent('AbortMissileVolume', 'Deactivate');
    End();
POPExtract:
    CheckVariables(V07_Battery(Level.VarObject).BIOSObjectiveComplete, PEDOT_Equal, 0, 'EndThisPattern');
    CheckVariables(V07_Battery(Level.VarObject).MissileObjectiveComplete, PEDOT_Equal, 0, 'EndThisPattern');
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_PopUps", "POPUPMESSAGE_0006", false, false);
    SendUnrealEvent('ExtractVolumePop', 'Deactivate');
    End();
POPDoorCode:
    CheckVariables(V07_Battery(Level.VarObject).DoorCodeInterogation, PEDOT_Equal, 0, 'EndThisPattern');
    PopUpMessage("Localization\\P_07_Battery", "P_07_Battery_PopUps", "POPUPMESSAGE_0007", false, false);
EndThisPattern:
    End();
PEDEnd:
    End();
}

