//=============================================================================
// P_09_SeoulTwo_Balcony
//=============================================================================
class P_09_SeoulTwo_Balcony extends EPattern;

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
start_Bae_Patrol:
    Log("");
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'balcony_patrol');
    SendPatternEvent('Objectives', 'Radar_CheckB');
    End();
TheEndObjectives:
    Log("where patterns are sent to end");
    End();
PEDEnd:
    End();
}

