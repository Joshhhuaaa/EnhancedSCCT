//=============================================================================
// P_06_Hokkaido_PatrolTriggers
//=============================================================================
class P_06_Hokkaido_PatrolTriggers extends EPattern;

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
        if (P.name == 'EDisplaceSoldier5')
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
    Log("This pattern is used to trigger all the patrols in the map");
MicrophoneAPatrol:
    Log("Triggers the first search for microphones in the Old Shoin");
    Goal_Default(1, GOAL_Patrol, '666', 9, , , , 'MicrophoneGuyA');
    SendPatternEvent('MicrophoneATalk', 'TalkingAlone');
    End();
PEDEnd:
    End();
}

