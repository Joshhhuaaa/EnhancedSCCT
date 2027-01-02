//=============================================================================
// P_06_Hokkaido_MeetingFlags
//=============================================================================
class P_06_Hokkaido_MeetingFlags extends EPattern;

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
        if (P.name == 'EMilanNedich0')
            Members[1] = P.controller;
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
    Log("Handles the flags in the meeting with Milan");
EnteredVent:
    Log("Flag that's triggered when Sam enters the vent under the seats");
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotA, 1, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotB, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotC, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotD, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotE, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).CanInterrupt, 1, PEDVMT_SetTo);
    End();
DropSpotB:
    Log("When Sam triggers the second volume under the seats");
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotB, 1, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotA, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotC, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotD, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotE, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).InterruptNOW, 1, PEDVMT_SetTo);
    End();
DropSpotC:
    Log("When Sam triggers the third volume under the seats");
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotC, 1, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotA, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotB, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotD, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotE, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).InterruptNOW, 1, PEDVMT_SetTo);
    End();
DropSpotD:
    Log("When Sam triggers the fourth volume under the seats");
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotD, 1, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotA, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotB, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotC, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotE, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).InterruptNOW, 1, PEDVMT_SetTo);
    End();
DropSpotE:
    Log("When Sam triggers the fifth volume under the seats");
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotE, 1, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotA, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotB, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotC, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).DropSpotD, 0, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).InterruptNOW, 1, PEDVMT_SetTo);
    End();
attachment:
    Log("");
    CheckVariables(V06_Hokkaido(Level.VarObject).MemorableMomentFinished, PEDOT_Equal, 1, 'End');
    AttachObjectToBone(1, 'nedich_cellphone', 'CellBone', false);
    SendPatternEvent('MeetingPalace', 'Sleep_Rand');
End:
    End();
PEDEnd:
    End();
}

