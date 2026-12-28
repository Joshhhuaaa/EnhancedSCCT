//=============================================================================
// P_04_Penthouse_BaseAlert
//=============================================================================
class P_04_Penthouse_BaseAlert extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Ambush_done;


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

    strOutput = strOutput @ "Ambush_done =" @ Ambush_done $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier0')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier2')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceSoldier1')
            Members[3] = P.controller;
        if (P.name == 'EDisplaceSoldier3')
            Members[4] = P.controller;
        if (P.name == 'EDisplaceSoldier19')
            Members[5] = P.controller;
        if (P.name == 'EDisplaceSoldier20')
            Members[6] = P.controller;
        if (P.name == 'EDisplaceSoldier18')
            Members[7] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Ambush_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
Fake_BA:
    Log("");
    GoToBaseAlert();
    End();
Lower_Floor:
    Log("************* pattern base alert construction is launched *****************");
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 0, 'End');
    CheckVariables(Ambush_done, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(Ambush_done, 1, PEDVMT_SetTo);
    GoToBaseAlert();
    TriggerDynamicEvent('Barricades_LowFloor');
    SendUnrealEvent('garde_plans', 'IgnoreSearchRequest');
    Log("***************** teleports ON *****************");
Check_Terrasse:
    CheckNPCState(1, 'Backup_GardeTerrasse', NPCState_Dead);
    CheckNPCState(1, 'Backup_GardeTerrasse', NPCState_Unconscious);
    SendUnrealEvent('garde_terrasse', 'IgnoreSearchRequest');
Check_Rolf:
    CheckNPCState(2, 'Backup_Rolf', NPCState_Dead);
    CheckNPCState(2, 'Backup_Rolf', NPCState_Unconscious);
    SendUnrealEvent('Rolf', 'IgnoreSearchRequest');
Check_Gerald:
    CheckNPCState(3, 'Backup_Gerald', NPCState_Dead);
    CheckNPCState(3, 'Backup_Gerald', NPCState_Unconscious);
    SendUnrealEvent('Gerald', 'IgnoreSearchRequest');
    End();
    Log("");
Backup_GardeTerrasse:
    Log("");
    Teleport(1, 'teleport_garde_terrasse', true, true,);
    Teleport(5, 'BA_GardeTerrasse', false, true,);
    ResetGoals(5, '');
    ChangeNavigationMesh(5, 'NavMeshActor_construction', 'BA_Sub_GardeCorridor',);
    Goal_Default(5, GOAL_Wait, '666', 9, Vect(4932.000000, -140.000000, 4362.000000), , 'BA_GardeTerrasse', , 'WaitStGUFd1', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('garde_terrasse_2', 'IgnoreSearchRequest');
    Jump('Check_Rolf');
Backup_Rolf:
    Log("");
    Teleport(2, 'teleport_Rolf', true, true,);
    Teleport(7, 'BA_Rolf', false, true,);
    ResetGoals(7, '');
    ChangeNavigationMesh(7, 'NavMeshActor_construction', 'BA_Sub_Rolf',);
    Goal_Default(7, GOAL_Wait, '666', 9, Vect(4633.270996, 377.106384, 4368.000000), , 'BA_Rolf', , 'WaitStPkFd1', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('Rolf_2', 'IgnoreSearchRequest');
    Jump('Check_Gerald');
Backup_Gerald:
    Log("");
    Teleport(3, 'EInfoPoint_teleport_Gerald', true, true,);
    Teleport(6, 'BA_Gerald', false, true,);
    ResetGoals(6, '');
    ChangeNavigationMesh(6, 'NavMeshActor_construction', 'BA_Sub_Gerald',);
    Goal_Default(6, GOAL_Wait, '666', 9, Vect(4295.114258, 208.027695, 4368.000488), , 'BA_Gerald', , 'WaitStGUFd2', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('garde_terrasse_2', 'IgnoreSearchRequest');
End:
    End();
PEDEnd:
    End();
}

