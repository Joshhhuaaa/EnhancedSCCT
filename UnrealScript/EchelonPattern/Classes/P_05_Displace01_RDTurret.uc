//=============================================================================
// P_05_Displace01_RDTurret
//=============================================================================
class P_05_Displace01_RDTurret extends EPattern;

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
        if (P.name == 'EDisplaceTechnician1')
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
    Log("This pattern will deal with the turret in the RD firing range");
TurretToggle:
    Log("This is a temporary fix to turn off the turret");
    CheckNPCState(1, 'TechKO', NPCState_Unconscious);
    Sleep(2);
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(-6328.000000, -2832.000000, -1524.000000), , 'RDTurretConsolePoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-6328.000000, -2832.000000, -1524.000000), , 'RDTurretConsolePoint', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'LookStNmDn1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TurnOn', 7, , , , , 'LC05_ActivateTurret', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'TurnOn');
    SendUnrealEvent('ETurretRDRange', 'Activate');
    Sleep(5);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-5952.000000, -3698.000000, -1510.000000), , 'RDTurretTestPost', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
TechKO:
    End();
VentFound:
    Log("Player has found the vent to the server. This cancels the vent comm");
    ChangeVariableValue(V05_Displace01(Level.VarObject).VentComm, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

