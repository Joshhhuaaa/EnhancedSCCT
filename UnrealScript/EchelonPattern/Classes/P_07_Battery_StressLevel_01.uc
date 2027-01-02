//=============================================================================
// P_07_Battery_StressLevel_01
//=============================================================================
class P_07_Battery_StressLevel_01 extends EPattern;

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
        if (P.name == 'ENorthKoreanTechnician4')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier7')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier6')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier8')
            Members[4] = P.controller;
        if (P.name == 'ENorthKoreanSoldier9')
            Members[5] = P.controller;
        if (P.name == 'ENorthKoreanColonel0')
            Members[6] = P.controller;
        if (P.name == 'ENorthKoreanTechnician7')
            Members[7] = P.controller;
        if (P.name == 'ENorthKoreanSoldier17')
            Members[8] = P.controller;
        if (P.name == 'ENorthKoreanSoldier16')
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
    Log("Since Post Search doesn't handle stress levels automatically in the game, we need to create a pattern that will switch between Post Search Calm and Post Search Stressed. Part 2.");
    Log("LOADING BAY");
Warehouse_03:
    CheckNPCState(1, 'Warehouse_03_Stressed', NPCState_Stressed);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(947.000305, -6588.009766, -369.000000), , 'SitHereLoadingBay', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Warehouse_03_Stressed:
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'Warehouse_04_PA');
    End();
    Log("LOADING BAY");
MissileBay_01:
    CheckNPCState(2, 'MissileBay_01_Stressed', NPCState_Stressed);
    SendPatternEvent('ConvoMissileBay_01', 'InventoryCheck');
    End();
MissileBay_01_Stressed:
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'MissileBay_03_PA');
    End();
MissileBay_02:
    CheckNPCState(3, 'MissileBay_02_Stressed', NPCState_Stressed);
    SendPatternEvent('GPlayMissileCtrl', 'InventoryCheck');
    End();
MissileBay_02_Stressed:
    Goal_Set(3, GOAL_Patrol, '666', 1, , , , 'MissileBay_02_PA');
    End();
MissileBay_03:
    CheckNPCState(4, 'MissileBay_03_Stressed', NPCState_Stressed);
    Goal_Default(4, GOAL_Wait, '666', 1, Vect(-425.996704, -9509.001953, -254.999969), , 'MissileCtrlSitHere_01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
MissileBay_03_Stressed:
    Goal_Default(4, GOAL_Patrol, '666', 1, , , , 'MissileBay_02_PA');
    End();
MissileBay_04:
    CheckNPCState(5, 'MissileBay_04_Stressed', NPCState_Stressed);
    Goal_Default(5, GOAL_Wait, '666', 1, Vect(1447.997192, -9518.002930, -255.000000), , 'MissileCtrlSitHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
MissileBay_04_Stressed:
    Goal_Default(5, GOAL_Patrol, '666', 1, , , , 'MissileBay_01');
    End();
    Log("COMMAND CENTER");
Colonel:
    CheckNPCState(6, 'Colonel_Stressed', NPCState_Stressed);
    Goal_Default(6, GOAL_Wait, '666', 1, Vect(1605.000366, -7699.000000, 1216.000000), , 'ColonelSitsHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Colonel_Stressed:
    Goal_Default(6, GOAL_Wait, '666', 1, Vect(1708.349365, -7722.657227, 1210.000000), , 'ColonelGuardHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
CommandCenter_01:
    CheckNPCState(7, 'CommandCenter_01_Stressed', NPCState_Stressed);
    Goal_Default(7, GOAL_Wait, '666', 1, Vect(904.000000, -7525.000000, 1057.000000), , 'TechnicianSitsHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
CommandCenter_01_Stressed:
    Goal_Default(7, GOAL_Wait, '666', 1, Vect(1765.081665, -7482.314453, 1220.000000), , 'TechnicianGuardHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
CommandCenter_02:
    CheckNPCState(8, 'CommandCenter_02_Stressed', NPCState_Stressed);
    SendPatternEvent('GPlayCmdCenter_04', 'InventoryCheck');
    End();
CommandCenter_02_Stressed:
    Goal_Default(8, GOAL_Patrol, '666', 1, , , , 'CommandCenter_01_PA');
    End();
CommandCenter_03:
    CheckNPCState(9, 'CommandCenter_03_Stressed', NPCState_Stressed);
    Goal_Default(9, GOAL_Wait, '666', 1, Vect(591.000000, -7928.000000, 1057.000000), , 'CmdCenter_01', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
CommandCenter_03_Stressed:
    Goal_Default(9, GOAL_Patrol, '666', 1, , , , 'CommandCenter_02_PA');
    End();
PEDEnd:
    End();
}

