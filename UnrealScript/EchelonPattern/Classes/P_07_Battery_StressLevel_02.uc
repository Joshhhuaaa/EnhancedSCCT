//=============================================================================
// P_07_Battery_StressLevel_02
//=============================================================================
class P_07_Battery_StressLevel_02 extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier11')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier10')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier12')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanTechnician5')
            Members[4] = P.controller;
        if (P.name == 'ENorthKoreanSoldier14')
            Members[5] = P.controller;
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
    Log("Since Post Search doesn't handle stress levels automatically in the game, we need to create a pattern that will switch between Post Search Calm and Post Search Stressed. Part 3.");
    Log("EAST BATTERY");
EastBattery_01:
    CheckNPCState(1, 'EastBattery_01_Stressed', NPCState_Stressed);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(5452.929688, -12222.353516, -868.000000), , 'BinocularBoy', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
EastBattery_01_Stressed:
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(4688.000000, -11280.000000, -868.000000), , 'BinocularBoyGuard', , 'WaitCrPkFd1', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
EastBattery_02:
    CheckNPCState(2, 'EastBattery_02_Stressed', NPCState_Stressed);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(5259.957031, -12328.640625, -879.000000), , 'EastBatterySitsHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
EastBattery_02_Stressed:
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'EastLauncher_01');
    End();
EastBattery_03:
    CheckNPCState(3, 'EastBattery_03_Stressed', NPCState_Stressed);
    Goal_Default(3, GOAL_Wait, '666', 1, Vect(5724.050781, -11764.915039, -879.000000), , 'EastBatterySitsHere_01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
EastBattery_03_Stressed:
    Goal_Default(3, GOAL_Patrol, '666', 1, , , , 'EastLauncher_02');
    End();
    Log("WEST BATTERY");
WestBattery_01:
    CheckNPCState(4, 'WestBattery_01_Stressed', NPCState_Stressed);
    SendPatternEvent('GPlayBatteryWest', 'FixMissileEastBay');
    End();
WestBattery_01_Stressed:
    Goal_Default(4, GOAL_Patrol, '666', 1, , , , 'WestLauncher_02');
    End();
WestBattery_02:
    CheckNPCState(5, 'WestBattery_02_Stressed', NPCState_Stressed);
    Goal_Default(5, GOAL_Wait, '666', 1, Vect(-4504.043457, -12327.640625, -879.000000), , 'SitHere_BatteryWest', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
WestBattery_02_Stressed:
    Goal_Default(5, GOAL_Wait, '666', 1, Vect(-4701.571777, -12212.917969, -870.000000), , 'WestBattery_02_Guard', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

