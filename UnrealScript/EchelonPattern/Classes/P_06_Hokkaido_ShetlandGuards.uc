//=============================================================================
// P_06_Hokkaido_ShetlandGuards
//=============================================================================
class P_06_Hokkaido_ShetlandGuards extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int reset_goals;
var int teleports;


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

    strOutput = strOutput @ "reset_goals =" @ reset_goals $ "LINE_BREAK";
    strOutput = strOutput @ "teleports =" @ teleports $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier21')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier22')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceSoldier23')
            Members[3] = P.controller;
        if (P.name == 'EMilanNedich0')
            Members[4] = P.controller;
        if (P.name == 'EDisplaceSoldier3')
            Members[5] = P.controller;
        if (P.name == 'EDisplaceSoldier4')
            Members[6] = P.controller;
        if (P.name == 'EDisplaceSoldier2')
            Members[7] = P.controller;
        if (P.name == 'EDisplaceSoldier1')
            Members[8] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    reset_goals = 0;
    teleports = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
ShetlandGuards:
    Log("Teleports the soldiers near the Jeep to protect Shetland's helicopter");
    CheckVariables(teleports, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(teleports, 1, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).NedichAtHelipad, 1, PEDVMT_SetTo);
    Teleport(1, 'EndBackupGroupA', false, false,);
    Teleport(2, 'EndBackupGroupB', false, false,);
    Teleport(3, 'EndBackupGroupC', false, false,);
TeleportOUT:
    Log("Teleports out the NPCs that were already in the garden");
    Teleport(5, 'JeepTeleportA', true, true,);
    Teleport(6, 'JeepTeleportB', true, true,);
    Teleport(7, 'JeepTeleportC', true, true,);
    Teleport(8, 'JeepTeleportD', true, true,);
    KillNPC('Miroslav',);
    KillNPC('Maxime',);
    KillNPC('Jason',);
    KillNPC('Paul',);
TeleportNedich:
    Log("If Nedich didnt get killed in the palace he will be teleported here");
    CheckVariables(V06_Hokkaido(Level.VarObject).NedichDied, PEDOT_Equal, 1, 'SkipNedich');
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_ShetlandGuards", "POPUPMESSAGE_0001", false, false);
    ChangeObjectiveBeaconStatus("Milan", false, 00, "", false);
    ChangeObjectiveBeaconStatus("Milan", true, 01, "", false);
    ResetGoals(4, '');
    CheckNPCState(4, 'Dont_Teleport_Nedich', NPCState_Grabbed);
    Teleport(4, 'EndBackupGroupNedich', false, false, 'OldShoinGarden_Aizone');
Dont_Teleport_Nedich:
    SendUnrealEvent('Milan', 'NoMorePost');
    ChangeNavigationMesh(4, 'OldShoinGarden', ,);
    Goal_Default(4, GOAL_Wait, '666', 9, Vect(6352.972168, -1651.674927, 818.000000), , 'EndBackupGroupNedich', , , , 15, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
SkipNedich:
    End();
ResetBackupGoals:
    Log("Reset ALL NPC goals in Jeep Garden");
    CheckVariables(reset_goals, PEDOT_Equal, 1, 'End');
    SendUnrealEvent('Karol', 'IgnoreSearchRequest');
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 9, Vect(5084.000000, -1788.000000, 831.000000), , 'EndBackupGroupA', , , , , MOVE_StandWalkSearchStressed, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('Igor', 'IgnoreSearchRequest');
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Wait, '666', 9, Vect(5032.411621, -1261.120361, 834.000000), , 'EndBackupGroupB', , 'BackStAlNt2', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    SendUnrealEvent('Clint2', 'IgnoreSearchRequest');
    ResetGoals(3, '');
    Goal_Default(3, GOAL_Wait, '666', 9, Vect(6742.192871, -1073.338989, 830.000000), , 'EndBackupGroupC', , , , , MOVE_StandWalkSearchStressed, , MOVE_CrouchJog, 0.2);
    CheckVariables(V06_Hokkaido(Level.VarObject).NedichDied, PEDOT_Equal, 1, 'SkipNedich');
    ChangeNavigationMesh(4, 'OldShoinGarden', ,);
    SendUnrealEvent('Milan', 'IgnoreSearchRequest');
    ResetGoals(4, '');
    Goal_Default(4, GOAL_Wait, '666', 9, Vect(6352.972168, -1651.674927, 818.000000), , 'EndBackupGroupNedich', , , , 15, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(4, GOAL_Patrol, '666', 1, , , , 'NedichGardenPatrol');
    ChangeVariableValue(reset_goals, 1, PEDVMT_SetTo);
BackingOFF:
    Log("When all the soldiers are backing off to the jeeps");
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'BackStPkBR2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Wait, '666', 8, Vect(0.000000, 0.000000, 0.000000), , , , 'BackStPkNR2', , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'BackStPkBR2', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Patrol, '666', 6, , , , 'JeepBackOff_A');
    Goal_Set(1, GOAL_Patrol, '666', 9, , , , 'JeepBackOff_B');
    End();
WaitPoint_Igor:
    Log("When Karol stops at the Jeep");
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(5872.274902, -1513.790283, 820.000000), , 'IgorGuardPoint', , 'WaitCrGUFd2', , , MOVE_StandWalkSearchStressed, , MOVE_StandWalkSearchStressed, 0.2);
    End();
WaitPoint_Karol:
    Log("When Igor stops at the Jeep");
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(6326.895020, -1019.449768, 813.000000), , 'KarolGuardPoint', , 'WaitStGUFd2', , , MOVE_StandWalkSearchStressed, , MOVE_StandWalkSearchStressed, 0.2);
    End();
NedichLookingAtMap:
    Log("When Nedich stops at the Jeep to look at a map");
    SendUnrealEvent('NedichCollisionHack');
    Goal_Set(4, GOAL_MoveTo, '666', 9, Vect(6198.559570, -1172.337158, 810.000000), 'NedichFocusAtJeep', 'NedichLokkingAtMap', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(4, GOAL_Wait, '666', 8, Vect(6198.245117, -1188.394775, 810.000000), 'NedichFocusAtJeep', 'NedichLokkingAtMap', , 'MappStNrNt0', , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(4, GOAL_Anim, '666', 7, , 'NedichFocusAtJeep', , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(4, GOAL_Anim, '666', 6, , 'NedichFocusAtJeep', , , 'MappStNrNt0_1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Default(4, GOAL_Wait, '666', 1, Vect(6198.245117, -1188.394775, 810.000000), 'NedichFocusAtJeep', 'NedichLokkingAtMap', , 'MappStNrNt0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
End:
    End();
PEDEnd:
    End();
}

