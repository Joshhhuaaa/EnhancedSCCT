//=============================================================================
// P_04_Penthouse_BaseAlert2
//=============================================================================
class P_04_Penthouse_BaseAlert2 extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Ambush_done2;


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

    strOutput = strOutput @ "Ambush_done2 =" @ Ambush_done2 $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier4')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier13')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceSoldier5')
            Members[3] = P.controller;
        if (P.name == 'EDisplaceSoldier6')
            Members[4] = P.controller;
        if (P.name == 'EDisplaceSoldier14')
            Members[5] = P.controller;
        if (P.name == 'EDisplaceSoldier15')
            Members[6] = P.controller;
        if (P.name == 'EDisplaceSoldier16')
            Members[7] = P.controller;
        if (P.name == 'EDisplaceSoldier17')
            Members[8] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    Ambush_done2 = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This Pattern deals with all the stuff triggered during Base Alert");
Main_Floor:
    Log("");
    CheckVariables(V04_Penthouse(Level.VarObject).BaseAlert, PEDOT_Equal, 0, 'End');
    CheckVariables(Ambush_done2, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(Ambush_done2, 1, PEDVMT_SetTo);
    GoToBaseAlert();
    TriggerDynamicEvent('Barricades_mainfloor');
    Log("");
Check_GuestRoom:
    CheckNPCState(1, 'Backup_GuestRoom', NPCState_Dead);
    CheckNPCState(1, 'Backup_GuestRoom', NPCState_Unconscious);
    SendUnrealEvent('garde_guestroom', 'IgnoreSearchRequest');
Check_Peter:
    CheckNPCState(2, 'Backup_Peter', NPCState_Dead);
    CheckNPCState(2, 'Backup_Peter', NPCState_Unconscious);
    SendUnrealEvent('Peter', 'IgnoreSearchRequest');
Check_Slava:
    CheckNPCState(3, 'Backup_Slava', NPCState_Dead);
    CheckNPCState(3, 'Backup_Slava', NPCState_Unconscious);
    SendUnrealEvent('Slava', 'IgnoreSearchRequest');
Check_Garde_Salon:
    CheckNPCState(4, 'Backup_Garde_Salon', NPCState_Dead);
    CheckNPCState(4, 'Backup_Garde_Salon', NPCState_Unconscious);
    SendUnrealEvent('garde_salon', 'IgnoreSearchRequest');
    End();
    Log("");
Backup_GuestRoom:
    Log("");
    Teleport(1, 'teleport_guestroom', true, true,);
    Teleport(5, 'EInfoPoint_BA_Guestroom', false, true,);
    ResetGoals(5, '');
    ChangeNavigationMesh(5, 'NavMeshActor_MainFloor', 'BaseAlert_Guestroom',);
    Goal_Default(5, GOAL_Wait, '666', 9, Vect(3943.000000, 180.000000, 4756.000000), , 'EInfoPoint_BA_Guestroom', , 'WaitStGUFd2', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('Garde_Guestroom_2', 'IgnoreSearchRequest');
    Jump('Check_Peter');
Backup_Peter:
    Log("");
    Teleport(2, 'teleport_peter', true, true,);
    Teleport(6, 'EInfoPoint_BA_Peter', false, true,);
    ResetGoals(6, '');
    ChangeNavigationMesh(6, 'NavMeshActor_MainFloor', 'BaseAlert_Peter',);
    Goal_Default(6, GOAL_Wait, '666', 9, Vect(3361.717773, -817.432495, 4756.000000), , 'EInfoPoint_BA_Peter', , 'WaitStGUFd2', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('Peter_2', 'IgnoreSearchRequest');
    Jump('Check_Slava');
Backup_Slava:
    Log("");
    Teleport(3, 'teleport_slava', true, true,);
    Teleport(7, 'BA_MainFloor_3', false, true,);
    ResetGoals(7, '');
    ChangeNavigationMesh(7, 'NavMeshActor_MainFloor', 'BaseAlert_Slava',);
    Goal_Default(7, GOAL_Wait, '666', 9, Vect(4607.000000, -416.000000, 4751.000000), , 'BA_MainFloor_3', , 'WaitStGUFd2', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('Slava_2', 'IgnoreSearchRequest');
    Jump('Check_Garde_Salon');
Backup_Garde_Salon:
    Log("");
    Teleport(4, 'teleport_salon', true, true,);
    Teleport(8, 'Einfopoint_BA_salon', false, true,);
    ResetGoals(8, '');
    ChangeNavigationMesh(8, 'NavMeshActor_MainFloor', 'BaseAlert_Salon',);
    Goal_Default(8, GOAL_Wait, '666', 9, Vect(5408.449707, 202.646729, 4771.000000), , 'Einfopoint_BA_salon', , 'WaitStGUFd2', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('Garde_salon_2', 'IgnoreSearchRequest');
End:
    End();
PEDEnd:
    End();
}

