//=============================================================================
// P_07_Battery_GPlayGuardPost
//=============================================================================
class P_07_Battery_GPlayGuardPost extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int GuardGoingDown;
var int InsideOfElevator;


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

    strOutput = strOutput @ "GuardGoingDown =" @ GuardGoingDown $ "LINE_BREAK";
    strOutput = strOutput @ "InsideOfElevator =" @ InsideOfElevator $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier15')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    GuardGoingDown = 0;
    InsideOfElevator = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
SearchElevator:
    Log("This pattern controls the guard who will search the elevator.");
    Sleep(3);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(102.883690, -9279.395508, 1203.000000), , 'GPostSitsHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('GPlayGuardPost_01', 'StopUsingComputer');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(374.800415, -9494.279297, 1223.000000), 'LookHereElevator', 'LookInsideElevator', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , 'LookHereElevator', , , 'LookStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , 'LookHereElevator', , , 'LookStNmFB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_MoveTo, '666', 6, Vect(309.855743, -9345.982422, 1223.000000), 'LookHereBellBoy', 'AfterLookInsideElevator', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    SendPatternEvent('Barks', 'FifthBoredNPC');
    Goal_Set(1, GOAL_Anim, '666', 5, , 'LookHereBellBoy', , , 'WaitStNmFd2_wipe_forehead', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Shithead', 4, , 'LookHereBellBoy', , , 'WaitStNmFd2_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Shithead');
MoveToWarRoom:
    Log("This pattern will move the NPC to the War Room.");
    Goal_Default(1, GOAL_Wait, '666', 3, Vect(1005.000000, -7215.000000, 1201.000000), , 'WarRoomChair', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('GPlayGuardPost_01', 'StopUsingComputer');
    ResetGoals(1, '');
    End();
BackToElevator:
    Log("This pattern controls the guard who will search the elevator.");
    Sleep(3);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(102.883690, -9279.395508, 1203.000000), , 'GPostSitsHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('GPlayGuardPost_01', 'StopUsingComputer');
    End();
PEDEnd:
    End();
}

