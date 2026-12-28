//=============================================================================
// P_08_SeoulOne_BackTh_Elite
//=============================================================================
class P_08_SeoulOne_BackTh_Elite extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Disturbed;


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

    strOutput = strOutput @ "Disturbed =" @ Disturbed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanElite1')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite0')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'SM_FlatBedTruck_SE1_0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    Disturbed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Elite agents behavior in Theatre back alley");
Inactive_Fire_Volume:
    Log("(BackTh_Elite) => Inactive Fire volume");
    SendUnrealEvent('EFireVolume_Bomb_Elite', 'Deactivate');
    End();
Check_Elite_state:
    Log("(BackTh_Elite) => Launch 'Check_elite' pattern ");
    SendPatternEvent('P_08_SeoulOne_Check_Elite', 'Check');
    End();
BackTh_Truck:
    Log("(BackTh_Elite) => Start truck engine and switch on lights");
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.Play_Sfx_Militartruck_Start_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Sleep(2);
    SendUnrealEvent('ELightSwitch_Truck', 'Activate');
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.Play_Sfx_MilitarTruck_Idle_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    End();
BackTh_Start:
    Log("(BackTh_Elite) => Start truck engine and switch on lights");
    CheckVariables(Disturbed, PEDOT_Equal, 1, 'BackTh_Bomb');
BackTh_To_map:
    Log("(BackTh_Elite) => Li 's going to map");
    Goal_Set(2, GOAL_Wait, '110', 1, Vect(-10202.427734, -3957.721680, 11.999390), , 'EInfoPoint_Li02', , , , 1, MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 2, 'BackTh_Map', '110');
BackTh_Map:
    Log("(BackTh_Elite) => Agents around map");
BackTh_Conv:
    Log("(BackTh_Elite) => Map_conversation");
    Goal_Set(2, GOAL_Anim, '115', 1, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '115');
    SendPatternEvent('P_08_SeoulOne_Conv_Elite_Map', 'Map_Conv');
    End();
BackTh_Pee:
    Log("(BackTh_Elite) => Soo is going to take a leak");
    Log("(BackTh_Elite) => Elite_near_bomb = 0");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elite_near_bomb, 0, PEDVMT_SetTo);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Wait, '120', 1, Vect(-10207.586914, -3949.689453, 11.999390), , 'EInfoPoint_Li02', , 'MappStNrNt0', , , MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, '502', 1, Vect(0.000000, 0.000000, 0.000000), 'EInfoPoint_Alley', , , , , 3, MOVE_NotSpecified, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '502');
    Goal_Set(1, GOAL_MoveTo, '505', 2, Vect(-13042.109375, -597.673706, -38.000610), 'EInfoPoint_Pee', 'EInfoPoint_Pee01', , , , , MOVE_StandWalk, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '505');
    Goal_Set(1, GOAL_Anim, '510', 3, , 'EInfoPoint_Pee', , , 'PissStNmBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '510');
    Goal_Set(1, GOAL_Anim, '520', 4, , 'EInfoPoint_Pee', , , 'PissStNmNt0', false, , , , , false, true, , false, , , , None, 6, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '520');
    Goal_Set(1, GOAL_Anim, '540', 5, , 'EInfoPoint_Pee', , , 'PissStNmEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '540');
BackTh_Bomb:
    Log("(BackTh_Elite) => Soo is going toward bomb");
    Goal_Set(1, GOAL_MoveTo, '560', 6, Vect(-13390.390625, -445.166046, -33.000610), 'EInfoPoint_manhole', 'EInfoPoint_Soo_01b', , , , , MOVE_StandWalk, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '560');
    Goal_Set(1, GOAL_MoveTo, '580', 7, Vect(-13765.153320, -439.624725, -24.000610), 'EInfoPoint_manhole', 'EInfoPoint_Soo_02', , , , , MOVE_StandWalkSlow, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '580');
BackTh_Bomb3:
    Log("(BackTh_Elite) => Soo give a close look");
    Goal_Set(1, GOAL_Anim, '610', 9, , , , , 'SrchStAlFd2NT_3', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '620', 8, Vect(-13765.153320, -439.624725, -24.000610), , 'EInfoPoint_Soo_02', , , , , MOVE_NotSpecified, , MOVE_CrouchWalk, , , , , , , , , , , 0.2, , 0.0);
BackTh_Bomb4:
    Log("(BackTh_Elite) => Soo looks around the bomb");
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, '666', 3, , , , , 'SrchStAlFd2NT_4', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, '650', 2, Vect(-13766.588867, -435.560577, -28.000610), 'EInfoPoint_manhole', 'EInfoPoint_Soo_02', , , , , MOVE_NotSpecified, , MOVE_CrouchWalk, , , , , , , , , , , 0.2, , 0.0);
BackTh_Bomb5:
    Log("(BackTh_Elite) => Soo is crouched near the bomb");
    Log("(BackTh_Elite) => Elite_near_bomb = 1");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elite_near_bomb, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, '700', 5, , , , , 'FixxStTrCr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Default(1, GOAL_Wait, '660', 4, Vect(-13765.153320, -439.624725, -24.000610), 'EInfoPoint_manhole', 'EInfoPoint_Soo_02', , 'FixxCrNmCC0', , , MOVE_CrouchWalk, , MOVE_CrouchWalk, 0.2);
    Goal_Default(1, GOAL_Wait, '680', 6, Vect(-13765.153320, -439.624725, -24.000610), 'EInfoPoint_manhole', 'EInfoPoint_Soo_02', , 'FixxCrNmCC0', , , MOVE_CrouchWalk, , MOVE_CrouchWalk, 0.2);
BackTh_GoPatrolNow:
    Log("(BackTh_Elite) => Li starts his patrol");
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Patrol, '111', 9, , , , 'PAT_Alley_Li');
    Jump('Post_Member1_wait');
Post_Member1:
    Log("(BackTh_Elite) => Post behvior for member 1");
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, '800', 9, Vect(0.000000, 0.000000, 0.000000), , 'EInfoPoint_Soo_02', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '800');
    Log("(BackTh_Elite) => Elite_near_bomb = 1");
    ChangeVariableValue(V08_SeoulOne(Level.VarObject).Elite_near_bomb, 1, PEDVMT_SetTo);
    Log("");
Post_Member1_wait:
    Log("(BackTh_Elite) => Soo is waiting near the bomb");
    JumpRandom('Kick2', 0.20, 'Look_closely', 0.70, 'Look_around', 1.00, , , ,);
Kick:
    Goal_Set(1, GOAL_Anim, '900', 1, , , , , 'KickStNrFd2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
Kick2:
    Goal_Set(1, GOAL_Anim, '910', 1, , , , , 'PokeStAlDn2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '910');
    Jump('Post_Member1_wait');
Look_closely:
    Goal_Set(1, GOAL_Anim, '920', 1, , , , , 'SrchStAlFd2NT_3', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '920');
    Jump('Post_Member1_wait');
Look_around:
    Goal_Set(1, GOAL_Anim, '930', 1, , , , , 'SrchStAlFd2NT_4', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '930');
    Jump('Post_Member1_wait');
Disturbed:
    Log("(BackTh_Elite) => Elite have been disturbed => no conversation");
    ChangeVariableValue(Disturbed, 1, PEDVMT_SetTo);
    End();
THE_END_BackTh_Elite:
    Log("(BackTh_Elite) => The End");
    End();
PEDEnd:
    End();
}

