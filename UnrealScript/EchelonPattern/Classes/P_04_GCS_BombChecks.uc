//=============================================================================
// P_04_GCS_BombChecks
//=============================================================================
class P_04_GCS_BombChecks extends EPattern;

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
    Log("Checks which bombs has been deactivated and sends the appropriate communications");
FirstBomb:
    Log("");
    CheckVariables(V04_GCS(Level.VarObject).BombADisarmed, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(V04_GCS(Level.VarObject).BombADisarmed, 1, PEDVMT_SetTo);
    SendPatternEvent('P_04_GCS_Communications', 'FirstBombDoneComm');
    End();
SecondBomb:
    Log("");
    CheckVariables(V04_GCS(Level.VarObject).BombBDisarmed, PEDOT_Equal, 1, 'StopPattern');
    SendUnrealEvent('BombTrigger');
    ChangeVariableValue(V04_GCS(Level.VarObject).BombBDisarmed, 1, PEDVMT_SetTo);
    SendPatternEvent('P_04_GCS_Communications', 'SecondBombDoneComm');
    End();
ThirdBomb:
    Log("");
    CheckVariables(V04_GCS(Level.VarObject).BombCDisarmed, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(V04_GCS(Level.VarObject).BombCDisarmed, 1, PEDVMT_SetTo);
    SendPatternEvent('P_04_GCS_Communications', 'AllBombsDoneComm');
StopPattern:
    End();
PEDEnd:
    End();
}

