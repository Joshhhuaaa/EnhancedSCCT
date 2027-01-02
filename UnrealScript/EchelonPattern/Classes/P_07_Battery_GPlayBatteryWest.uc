//=============================================================================
// P_07_Battery_GPlayBatteryWest
//=============================================================================
class P_07_Battery_GPlayBatteryWest extends EPattern;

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
        if (P.name == 'ENorthKoreanTechnician5')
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
FixMissileEastBay:
    Log("This pattern controls the technician working on the missile in the EAST BAY.");
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(-4571.017578, -11924.269531, -870.000000), 'OpenPanelHere', 'MoveHereWestBattery', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
KneelStraight:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'FixxCrNmAA0', false, , , , , false, true, , false, , , , None, 10, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    JumpRandom('HandOverFace', 0.20, 'ScratchBackOfHead', 0.40, 'PinchChin', 0.60, 'Screwdrive', 0.80, 'Flashlight', 1.00);
    Log("GESTURES");
HandOverFace:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'FixxCrNmDi0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('KneelStraight');
ScratchBackOfHead:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'FixxCrNmSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('KneelStraight');
PinchChin:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'FixxCrNmSh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('KneelStraight');
    Log("SCREWDRIVE");
Screwdrive:
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'FixxCrTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , 'Driver_WestBattery', , 'FixxCrSdTk0', false, , , , , false, true, , true, , , , None, 1, 'Tag_Screwdriver_NPC', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , 'Driver_WestBattery', , 'FixxCrSdCy0', false, , , , , false, false, , true, , , , None, 3, 'Tag_Screwdriver_NPC', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 6, , , 'Driver_WestBattery', , 'FixxCrSdTk0', false, , , , , true, true, , true, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'screw', 5, , , , , 'FixxCrTkTb0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'screw');
    Jump('KneelStraight');
    Log("FLASHLIGHT");
Flashlight:
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'FixxCrTkTb0', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , 'Flashlight_WestBattery', , 'FixxCrFlTk0', false, , , , , false, false, , true, , , , None, 1, 'DummyAttach', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , 'Flashlight_WestBattery', , 'FixxCrFlCy0', false, , , , , false, false, , true, , , , None, 3, 'DummyAttach', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 6, , , 'Flashlight_WestBattery', , 'FixxCrFlTk0', false, , , , , true, false, , true, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'flash', 5, , , , , 'FixxCrTkTb0', false, , , , , true, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'flash');
    Jump('KneelStraight');
    End();
PEDEnd:
    End();
}

