//=============================================================================
// P_10_Bathhouse_TechnicianRepair
//=============================================================================
class P_10_Bathhouse_TechnicianRepair extends EPattern;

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
StartTechnicianRepairPattern:
    Log("This pattern handles the behaviour of the technician setting up the communication network in the street area.");
LookPanel:
    Log("");
    Goal_Set(1, GOAL_Wait, 'Tech01_Wait03', 9, Vect(3585.154053, 2193.240234, -784.000000), , 'EInfoPoint_StreetSewer_Tech_02', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Tech01_Wait03');
    Goal_Set(1, GOAL_Anim, 'Anim01', 9, , , , , 'FixxStTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim02', 8, , , 'EFlashLight_StreetSewer_Flashlight01', , 'FixxStFlTk0', false, , , , , false, true, , true, , , , None, 1, 'TAG_Flashlight_NPC', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim03', 7, , , 'EFlashLight_StreetSewer_Flashlight01', , 'FixxStFlCy0', false, , , , , false, true, , true, , , , None, 4, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim04', 6, , , 'EFlashLight_StreetSewer_Flashlight01', , 'FixxStFlTk0', false, , , , , true, true, , true, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim05', 5, , , , , 'FixxStTkTb0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim05');
    ResetGoals(1, '');
    JumpRandom('SitOnBox', 0.20, 'TapPhoneLine', 1.00, , , , , ,);
TapPhoneLine:
    Log("");
    Goal_Set(1, GOAL_Wait, 'Tech01_Wait02', 9, Vect(3139.995605, 1790.450073, -784.000000), , 'EInfoPoint_StreetSewer_Tech_01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Tech01_Wait02');
    Goal_Set(1, GOAL_Anim, 'Anim01', 9, , , , , 'FixxStNmCC0', false, , , , , false, true, , false, , , , None, 30, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim02', 8, , , , , 'FixxStNmNt0', false, , , , , false, true, , false, , , , None, 10, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim03', 7, , , , , 'FixxStTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim04', 6, , , 'EAccessory_StreetSewer_Screwdriver', , 'FixxStSdTk0', false, , , , , false, true, , true, , , , None, 1, 'Tag_Screwdriver_NPC', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim05', 5, , , 'EAccessory_StreetSewer_Screwdriver', , 'FixxStSdCy0', false, , , , , false, true, , true, , , , None, 10, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim06', 4, , , 'EAccessory_StreetSewer_Screwdriver', , 'FixxStSdTk0', false, , , , , true, true, , true, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim07', 3, , , , , 'FixxStTkTb0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim07');
    ResetGoals(1, '');
    JumpRandom('SitOnBox', 0.80, 'LookPanel', 1.00, , , , , ,);
SitOnBox:
    Log("");
    Goal_Set(1, GOAL_Wait, 'Tech01_Wait01', 9, Vect(3465.000000, 1750.000000, -758.000000), , 'EChair_StreetSewer_Chair01', , , , 15, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Tech01_Wait01');
    ResetGoals(1, '');
    JumpRandom('LookPanel', 0.50, 'TapPhoneLine', 1.00, , , , , ,);
    End();
StopTechnicianRepairPattern:
    Log("");
    End();
PEDEnd:
    End();
}

