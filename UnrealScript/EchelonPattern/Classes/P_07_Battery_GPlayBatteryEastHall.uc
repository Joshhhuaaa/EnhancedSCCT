//=============================================================================
// P_07_Battery_GPlayBatteryEastHall
//=============================================================================
class P_07_Battery_GPlayBatteryEastHall extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySetOff;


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

    strOutput = strOutput @ "AlreadySetOff =" @ AlreadySetOff $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier8')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySetOff = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
ActivateHallSequence:
    Log("This pattern controls the gameplay in the East Battery Hall.");
    CheckVariables(V07_Battery(Level.VarObject).BaseOnRedAlert, PEDOT_Equal, 0, 'EndThisPattern');
    CheckVariables(AlreadySetOff, PEDOT_Equal, 1, 'EndThisPattern');
    ChangeVariableValue(AlreadySetOff, 1, PEDVMT_SetTo);
    Teleport(1, 'TeleportEBHallHere', false, false, 'MissileBay');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'EastLauncherHall');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(3528.474121, -10673.041016, -371.999878), , 'HallGuardMoveHere', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.230000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
EndThisPattern:
    End();
PEDEnd:
    End();
}

