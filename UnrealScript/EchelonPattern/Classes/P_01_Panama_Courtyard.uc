//=============================================================================
// P_01_Panama_Courtyard
//=============================================================================
class P_01_Panama_Courtyard extends EPattern;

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
        if (P.name == 'EPanamianSoldier16')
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
ChatterOneMoveTo:
    Log("P_Courtyard*******************************(Label)*****ChatterOneMoveTo");
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(1290.561523, -9864.939453, 1447.000000), , 'VPPointA', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    End();
EBeamEpositionRoomLasers:
    Log("P_Courtyard*******************************(Label)*****EBeamEpositionRoomLasers");
    End();
CheckAndSwitchVpsRadioStat:
    Log("P_Courtyard*******************************(Label)*****CheckAndSwitchVpsRadioStat");
    Sleep(1);
    CheckVariables(V01_Panama(Level.VarObject).VpsRadioStat, PEDOT_Equal, 0, 'SwitchVpsRadioOnStat');
SwitchVpsRadioOffStat:
    Log("P_Courtyard*******************************(Label)*****SwitchVpsRadioOffStat");
    ChangeVariableValue(V01_Panama(Level.VarObject).VpsRadioStat, 0, PEDVMT_SetTo);
    Sleep(1);
    SendPatternEvent('P_01_Panama_TheVP', 'SwitchOnClassic');
    End();
SwitchVpsRadioOnStat:
    Log("P_Courtyard*******************************(Label)*****SwitchVpsRadioOnStat");
    ChangeVariableValue(V01_Panama(Level.VarObject).VpsRadioStat, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

