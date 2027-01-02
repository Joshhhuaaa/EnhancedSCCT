//=============================================================================
// P_09_SeoulTwo_GilRun
//=============================================================================
class P_09_SeoulTwo_GilRun extends EPattern;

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
        if (P.name == 'ENorthKoreanElite2')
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
GilRun:
    Log("gil runs back from plane");
    Goal_Default(1, GOAL_Wait, 'gilrun', 1, Vect(5726.345703, 1149.221313, 548.000000), , 'GilPointA', , , , 0.5, MOVE_StandJog, , MOVE_NotSpecified, 0.7);
    WaitForGoal(GOAL_Wait, 1, 'GilInterrupt', 'gilrun');
    SendPatternEvent('E6_fight', 'Look_Gil');
    Goal_Set(1, GOAL_Anim, 'gilanim', 2, , 'chil_look', , , 'ConvStNmTD2', false, , , , , false, true, , false, , , , None, 2, , 0.7, , , true);
    WaitForGoal(GOAL_Anim, 1, , 'gilanim');
    SendPatternEvent('E6_fight', 'Look_Gil2');
    Sleep(3);
    Goal_Default(1, GOAL_Wait, 'gilrun2', 3, Vect(5267.272949, 1108.797974, 540.000000), , 'GilPointB', , , , , MOVE_StandWalk, , MOVE_NotSpecified, 0.7);
    End();
GilInterrupt:
    Log("I'm being interrupted!!!");
    End();
PEDEnd:
    End();
}

