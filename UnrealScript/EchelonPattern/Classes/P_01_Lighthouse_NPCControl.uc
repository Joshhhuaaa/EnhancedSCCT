//=============================================================================
// P_01_Lighthouse_NPCControl
//=============================================================================
class P_01_Lighthouse_NPCControl extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int HighTechGunDone;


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

    strOutput = strOutput @ "HighTechGunDone =" @ HighTechGunDone $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceSoldier2')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceSoldier13')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    HighTechGunDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
Start:
    Log("This pattern controls NPCs in the Lighthouse Map");
    End();
    Log("Below controls the patrol of Felix, the gun totin' drunk guy in the wine cellar.");
    Log("Move to another place...");
Wander:
    CheckVariables(V01_Lighthouse(Level.VarObject).SamInAmpitheatre, PEDOT_Equal, 1, 'HighTechGunEnd');
    JumpRandom('MoveToPointA', 0.40, 'MoveToPointB', 0.75, 'MoveToPointC', 1.00, , , ,);
MoveToPointA:
    Goal_Set(1, GOAL_Wait, 'ToPtA', 1, Vect(3677.296387, -2732.497070, 61.000000), 'TargetBarrel2', 'HighTechPoint1', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'ToPtA');
    Jump('ThinkStand');
MoveToPointB:
    Goal_Set(1, GOAL_Wait, 'ToPtB', 1, Vect(3811.828125, -2869.656250, 63.000000), 'TargetBarrel2', 'HighTechPoint2', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'ToPtB');
    Jump('ThinkStand');
MoveToPointC:
    Goal_Set(1, GOAL_MoveTo, 'ToPtC', 1, Vect(5408.353027, -4226.383301, 258.000000), 'TargetBarrel2', 'HighTechGunPoint3', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'ToPtC');
    Jump('CheckShots');
    Log("Felix goes to admire his handiwork.");
CheckOrWander:
    JumpRandom('CheckShots', 0.30, 'Wander', 1.00, , , , , ,);
CheckShots:
    JumpRandom('AdmireGun', 0.22, 'AdmireShots1', 0.53, 'AdmireShots2', 0.76, 'AdmireGunOther', 1.00, ,);
AdmireGun:
    Goal_Set(1, GOAL_Anim, 'AdmLight', 1, , , , , 'ChkGunStNmXX2 GunRub', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AdmLight');
    Jump('CheckOrWander');
AdmireGunOther:
    Goal_Set(1, GOAL_Anim, 'AdmOther', 1, , , , , 'PrsoStNmAA2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AdmOther');
    Jump('CheckOrWander');
AdmireShots1:
    Goal_Set(1, GOAL_Anim, 'xx', 3, , , , , 'LookStNmDn2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'xx', 2, , , , , 'LookStNmFB2', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'AdmShts', 1, , , , , 'LookStNmFd2', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AdmShts');
    Jump('CheckOrWander');
AdmireShots2:
    Goal_Set(1, GOAL_Anim, 'AdmShts', 3, , , , , 'LookStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AdmShts');
    Jump('CheckOrWander');
    Log("DECIDING FACTOR");
ThinkStand:
    CheckNPCState(1, 'HighTechGunDone', NPCState_Dead);
    CheckNPCState(1, 'HighTechGunDone', NPCState_Unconscious);
    CheckNPCState(1, 'HighTechGunDone', NPCState_Grabbed);
    CheckNPCState(1, 'HighTechGunDone', NPCState_InAttack);
    CheckNPCState(1, 'HighTechGunDone', NPCState_InSearch);
    JumpRandom('Wander', 0.40, 'Stay', 1.00, , , , , ,);
Stay:
    JumpRandom('DontShoot', 0.65, 'Shoot', 0.80, 'Shoot2', 1.00, , , ,);
DontShoot:
    JumpRandom('AdmireLight', 0.20, 'AdmireOther', 0.40, 'AdmireHeavy', 0.60, 'AimHeavy', 0.85, 'Aim', 1.00);
    End();
    Log("Shooting and admiring animations");
AdmireLight:
    Goal_Set(1, GOAL_Anim, 'AdmLight', 1, , , , , 'ChkGunStNmXX2 LookAtGun', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AdmLight');
    Jump('ThinkStand');
AdmireOther:
    Goal_Set(1, GOAL_Anim, 'AdmOther', 1, , , , , 'PrsoStNmAA2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AdmOther');
    Jump('ThinkStand');
AdmireHeavy:
    Goal_Set(1, GOAL_Anim, 'AdmHvy', 1, , , , , 'ChkGunStNmXX2 GunRub', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AdmHvy');
    Jump('ThinkStand');
AimHeavy:
    Goal_Set(1, GOAL_Anim, 'AimHvy', 1, , , , , 'PrsoStNmBB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AimHvy');
    Jump('ThinkStand');
Aim:
    Goal_Set(1, GOAL_Anim, 'xx', 3, , , , , 'ChkGunStNmXX2 UpToShoot', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'xx', 2, , , , , 'WaitStGUFd2', false, , , , , false, true, , false, , , , None, 11, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Relax', 1, , , , , 'ChkGunStNmXX2 DownToRelax', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Relax');
    Jump('ThinkStand');
Shoot:
    Goal_Set(1, GOAL_Anim, 'xx', 3, , , , , 'ChkGunStNmXX2 UpToShoot', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Shoot, 'Sht', 2, , , 'TargetBarrel2', , , , 1.0, MOVE_NotSpecified, , , , , , , true);
    Goal_Set(1, GOAL_Anim, 'Relax', 1, , , , , 'ChkGunStNmXX2 DownToRelax', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Relax');
    Jump('ThinkStand');
Shoot2:
    Goal_Set(1, GOAL_Anim, 'xx', 3, , , , , 'ChkGunStNmXX2 UpToShoot', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Shoot, 'Sht', 2, , , 'TargetBarrel2', , , , 1.1, MOVE_NotSpecified, , , , , , , true);
    Goal_Set(1, GOAL_Anim, 'Relax', 1, , , , , 'ChkGunStNmXX2 DownToRelax', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Relax');
    Jump('ThinkStand');
    Log("");
    Log("");
HighTechGunStart:
    CheckVariables(HighTechGunDone, PEDOT_Equal, 1, 'HighTechGunSkip');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gHighTechGunActivated, 1, PEDVMT_SetTo);
    Log("High tech gun guy has been triggered ");
    Goal_Set(1, GOAL_Wait, 'ToPtB', 1, Vect(3812.477051, -2959.260254, 63.000000), 'TargetBarrel2', 'HighTechPoint2', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'tempfail', 'ToPtB');
    Goal_Set(1, GOAL_Shoot, 'Sht', 2, , , 'StaticMeshActor', , , , 1.5, MOVE_NotSpecified, , , , , , , true);
    Goal_Set(1, GOAL_Anim, 'Relax', 1, , , , , 'ChkGunStNmXX2 DownToRelax', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Relax');
    Jump('ThinkStand');
tempfail:
    Log("We failed!");
    End();
HighTechGunEnd:
    Log("Reset the high tech gun guy");
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
HighTechGunSkip:
    End();
HighTechGunDone:
    Log("The High Tech Gun guy has been put in search or attack, so he'll no longer do his High tech gun stuff.");
    ChangeVariableValue(HighTechGunDone, 1, PEDVMT_SetTo);
    End();
    Log("");
    Log("Extra behaviour for the sleeping guard in the keep.");
SleeperPostSearch:
    Log("After searching, check to see if Empenada is agitated.  This means he found the body of his buddy.  If yes, change default behavior (he doesn't go back to sleep...).");
    CheckNPCState(2, 'SleeperAgitated', NPCState_Stressed);
    Goal_Default(2, GOAL_Wait, 'Sleep', 1, Vect(3971.256836, -4777.057617, 1217.099976), , 'KeepBed1', , , , , MOVE_StandWalkSlow, , MOVE_StandWalkSlow, 0.2);
    End();
SleeperAgitated:
    Log("");
    Goal_Default(2, GOAL_Patrol, 'Guard', 1, , , , 'KeepAgitatedSleeper');
    End();
    Log("");
EduardoBackup:
    Log("BACKUP: Tries to teleport Eduardo if a certain time passes and he hasn't teleported yet.");
    DisplaySleep(5);
    Sleep(5);
    CheckVariables(V01_Lighthouse(Level.VarObject).gTechInSWTower, PEDOT_Equal, 1, 'Skip');
    SendPatternEvent('IntTorture', 'TeleportEduardo');
Skip:
    End();
    Log("");
PEDEnd:
    End();
}

