//=============================================================================
// P_03_Bank_SecurityPostA
//=============================================================================
class P_03_Bank_SecurityPostA extends EPattern;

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
        if (P.name == 'EPanamianColonel1')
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
    Log("This pattern deals with the events linked to the 3 guys standing in the security post A.");
GoStandSecurityPostA:
    Log("When the colonel goes from the 1st floor lounge to the security post A.");
    Sleep(20 + FRand() * (23 - 20));
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndSecPostA');
    Goal_Default(1, GOAL_Wait, '1', 1, Vect(-3744.266602, 6040.111816, -94.000000), 'ColonelLookPoint', 'ColonelMovePoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    WaitForGoal(GOAL_Wait, 1, , '1');
    SendPatternEvent('WaitsHermano', 'WaitsHermanoMilestone');
    End();
TheEndSecPostA:
    Log("Ends pattern.");
    End();
PEDEnd:
    End();
}

