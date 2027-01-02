//=============================================================================
// P_02_CargoShip_CaptainCheckGrab
//=============================================================================
class P_02_CargoShip_CaptainCheckGrab extends EPattern;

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
        if (P.name == 'ECargoShipCaptain0')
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
CheckIfCaptainStillGrab:
    Log("P_CaptainCheckGrab***************************(Label)**************CheckIfCaptainStillGrab");
    Sleep(1.5);
    CheckNPCState(1, 'CheckIfCaptainStillGrab', NPCState_Grabbed);
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 1, 'StopCheckingOBJDone');
    End();
StopCheckingOBJDone:
    Log("P_CaptainCheckGrab***************************(Label)**************StopCheckingOBJDone");
    Log("P_CaptainCheckGrab*****************(Comment) ** The Captain Is Not Longer Grabbed  Ok to give The RDV With Lacerda (Lambert Speech)");
    CheckVariables(V02_CargoShip(Level.VarObject).CaptainPosition, PEDOT_Equal, 1, 'SecialCas');
    SendPatternEvent('LambertComms', 'FisherGetsLacerdasLocalisation');
    End();
SecialCas:
    Log("P_CaptainCheckGrab***************************(Label)**************SecialCas");
    End();
PEDEnd:
    End();
}

