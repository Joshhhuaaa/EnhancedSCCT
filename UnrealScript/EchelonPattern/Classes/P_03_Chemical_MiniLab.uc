//=============================================================================
// P_03_Chemical_MiniLab
//=============================================================================
class P_03_Chemical_MiniLab extends EPattern;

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
StartMiniLabPatterns:
    Log("This pattern handles the start and stop of the patterns occuring in the mini lab area.");
    SendPatternEvent('P_03_Chemical_MonkeyTechnician', 'StartMonkeyTechnicianPattern');
    End();
MiniLabComputer:
    Log("");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_MiniLab", "Note_0001L");
    End();
MiniLabCode:
    Log("");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_MiniLab", "Note_0002L");
    SendUnrealEvent('EKeyPad_MiniLabFridge', 'EVENT_ShowCode');
    End();
StopMiniLabPatterns:
    Log("");
    End();
PEDEnd:
    End();
}

