//=============================================================================
// P_03_Chemical_Monkeys
//=============================================================================
class P_03_Chemical_Monkeys extends EPattern;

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
        if (P.name == 'EAIGenericNPC1')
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
StartMonkeysPattern:
    Log("This pattern handles the behaviour and reactions of the monkeys.");
M01_Wave:
    Log("MONKEY - Wave animation");
    Goal_Set(1, GOAL_Anim, 'Wave', 9, , , , , 'CoopLc03StNmFd0_Wave', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    End();
M01_LookRight:
    Log("");
    Goal_Set(1, GOAL_Anim, 'Wave', 9, , , , , 'CoopLc03StNmFd0_Wave', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    End();
M01_LookLeft:
    Log("");
    Goal_Set(1, GOAL_Anim, 'LookLeft', 9, , , , , 'CoopLc03StNmFd0_LookL', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    End();
M01_Peek:
    Log("");
    Goal_Set(1, GOAL_Anim, 'Peek', 9, , , , , 'CoopLc03StNmFd0_Peek', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    End();
M01_Rock:
    Log("");
    Goal_Set(1, GOAL_Anim, 'Rock', 9, , , , , 'CoopLc03StNmFd0_Rock', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    End();
M01_Sleep01:
    Log("");
    Goal_Set(1, GOAL_Anim, 'Sleep01', 9, , , , , 'CoopLc03StNmFd0_Sleep1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    End();
M01_Sleep02:
    Log("");
    Goal_Set(1, GOAL_Anim, 'Sleep02', 9, , , , , 'CoopLc03StNmFd0_Sleep2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    End();
M01_Sleep03:
    Log("");
    Goal_Set(1, GOAL_Anim, 'Sleep03', 9, , , , , 'CoopLc03StNmFd0_Sleep3', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    End();
StopMonkeysPattern:
    Log("");
PEDEnd:
    End();
}

