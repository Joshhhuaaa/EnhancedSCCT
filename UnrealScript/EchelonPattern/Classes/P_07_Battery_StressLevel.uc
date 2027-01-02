//=============================================================================
// P_07_Battery_StressLevel
//=============================================================================
class P_07_Battery_StressLevel extends EPattern;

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
        if (P.name == 'ENorthKoreanTechnician0')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanTechnician1')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier0')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier2')
            Members[4] = P.controller;
        if (P.name == 'ENorthKoreanSoldier1')
            Members[5] = P.controller;
        if (P.name == 'ENorthKoreanSoldier3')
            Members[6] = P.controller;
        if (P.name == 'ENorthKoreanTechnician2')
            Members[7] = P.controller;
        if (P.name == 'ENorthKoreanTechnician3')
            Members[8] = P.controller;
        if (P.name == 'ENorthKoreanSoldier4')
            Members[9] = P.controller;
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
    Log("Since Post Search doesn't handle stress levels automatically in the game, we need to create a pattern that will switch between Post Search Calm and Post Search Stressed. Part 1.");
    Log("GARAGE");
Garage_01:
    CheckNPCState(1, 'Garage_01_Stressed', NPCState_Stressed);
    SendPatternEvent('GPlayGarage', 'DirectlyMoveAfterSearch');
    End();
Garage_01_Stressed:
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'Garage_01_PA');
    End();
Garage_02:
    CheckNPCState(2, 'Garage_02_Stressed', NPCState_Stressed);
    SendPatternEvent('GPlayGarage_01', 'DirectlyMoveAfterSearch');
    End();
Garage_02_Stressed:
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'Garage_02_PA');
    End();
    Log("OUTPOST");
Outpost_01:
    CheckNPCState(3, 'Outpost_01_Stressed', NPCState_Stressed);
    Goal_Default(3, GOAL_Wait, '666', 1, Vect(2444.689941, -4725.219727, 1.000000), , 'OutpostChair', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Outpost_01_Stressed:
    Goal_Default(3, GOAL_Patrol, '666', 1, , , , 'Outpost_01_PA');
    End();
    Log("OFFICE");
Office_01:
    CheckNPCState(4, 'Office_01_Stressed', NPCState_Stressed);
    Goal_Default(4, GOAL_Wait, '666', 1, Vect(3199.302490, -5578.605957, 1.000000), , 'MemberOneChair', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Office_01_Stressed:
    Goal_Default(4, GOAL_Wait, '666', 1, Vect(2875.658447, -5068.016602, 12.000000), , 'Office_01_Guard', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('GPlayOutpost', 'StopUsingComputer');
    ResetGoals(4, '');
    End();
Office_03:
    CheckNPCState(5, 'Office_03_Stressed', NPCState_Stressed);
    Goal_Default(5, GOAL_Wait, '666', 1, Vect(4006.342285, -5368.104004, 1.000000), , 'MemberTwoChair', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Office_03_Stressed:
    Goal_Default(5, GOAL_Wait, '666', 1, Vect(3739.246582, -5187.860352, 12.000000), , 'Office_03_Guard', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('GPlayOffice_02', 'StopUsingComputer');
    ResetGoals(5, '');
    End();
    Log("BEDROOM");
Bedroom_01:
    CheckNPCState(6, 'Bedroom_01_Stressed', NPCState_Stressed);
    Goal_Default(6, GOAL_Wait, '666', 1, Vect(2120.998291, -5527.992188, 16.000000), , 'Bedroom_01_Chair', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Bedroom_01_Stressed:
    SendPatternEvent('GPlayBedroom', 'EndPatternHere');
    Goal_Default(6, GOAL_Patrol, '666', 1, , , , 'Bedroom_01_PA');
    ResetGoals(6, '');
    End();
Bedroom_02:
    CheckNPCState(7, 'Bedroom_02_Stressed', NPCState_Stressed);
    Goal_Default(7, GOAL_Wait, '666', 1, Vect(2567.000000, -5655.000000, 16.000000), , 'Bedroom_Bed', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Bedroom_02_Stressed:
    Goal_Default(7, GOAL_Wait, '666', 1, Vect(2509.772949, -5122.963379, 13.000000), , 'Bedroom_02_MoveHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    ResetGoals(7, '');
    End();
    Log("WAREHOUSE");
Warehouse_01:
    CheckNPCState(8, 'Warehouse_01_Stressed', NPCState_Stressed);
    SendPatternEvent('GPlayWarehouse', 'GuitarPlayer');
    End();
Warehouse_01_Stressed:
    Goal_Default(8, GOAL_Patrol, '666', 1, , , , 'Warehouse_01_PA');
    End();
Warehouse_02:
    CheckNPCState(9, 'Warehouse_02_Stressed', NPCState_Stressed);
    SendPatternEvent('GPlayWarehouse_01', 'PlayGuitar');
    End();
Warehouse_02_Stressed:
    Goal_Default(9, GOAL_Patrol, '666', 1, , , , 'Warehouse_02_PA');
    End();
PEDEnd:
    End();
}

