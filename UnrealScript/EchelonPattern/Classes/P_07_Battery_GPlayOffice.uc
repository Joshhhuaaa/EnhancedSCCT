//=============================================================================
// P_07_Battery_GPlayOffice
//=============================================================================
class P_07_Battery_GPlayOffice extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier2')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier1')
            Members[2] = P.controller;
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
    SendPatternEvent('GPlayOutpost', 'StopUsingComputer');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(3619.450928, -5084.261230, 12.000000), 'LookAtThisMonitor', 'MemberOneStand', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_MoveTo, 'MoveToComp', 1, Vect(3619.450928, -5084.261230, 12.000000), 'LookAtThisMonitor', 'MemberOneStand', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, 'StandInFrontComp', 2, Vect(3748.166504, -5057.599121, 12.000000), , 'MemberOneStand', , 'MusiStNmNt1', , 60, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    End();
PEDEnd:
    End();
}

