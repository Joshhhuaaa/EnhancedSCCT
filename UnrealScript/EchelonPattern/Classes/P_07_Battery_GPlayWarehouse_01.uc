//=============================================================================
// P_07_Battery_GPlayWarehouse_01
//=============================================================================
class P_07_Battery_GPlayWarehouse_01 extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier4')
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
PlayGuitar:
    Log("This pattern controls the guitar player animations.");
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(1388.423462, -7391.929688, 2.000000), , 'GuitarSitHere', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '');
    Goal_Set(1, GOAL_Anim, 'TapFoot', 1, , , , , 'MusiSiGGNt2', false, , , , , false, true, , false, , , , None, 1000000000000, , 0.2, , , false);
    End();
PEDEnd:
    End();
}

