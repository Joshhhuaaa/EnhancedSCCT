//=============================================================================
// P_02_Seoulthree_fishmarket
//=============================================================================
class P_02_Seoulthree_fishmarket extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Machine.uax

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
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier33')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier32')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier31')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier19')
            Members[4] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject3')
            SoundActors[0] = A;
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
firstmove:
    Log("When we get in the fish market, the npcs move to their default behavior");
	SoundActors[0].PlaySound(Sound'SCX_Machine.Play_Sfx_MachineIndus_Idle_8', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Goal_Default(1, GOAL_Patrol, '101', 1, , , , 'fm_boat_patrol');
    Goal_Default(2, GOAL_Patrol, '201', 1, , , , 'fm_whole_docks');
    End();
teleport_breakneck:
    Log("We teleport the guard between the fish market and the cyber café");
    Teleport(3, 'tele_breakneck', false, false,);
    Goal_Default(3, GOAL_Patrol, '366', 1, , , , 'cc_insideway_outside_pat');
    ResetGoals(3, '');
    End();
newguard_escape_jong:
    Log("When Jong escapes, the npc in the fish market change position to guard Jong");
    ChangeNavigationMesh(1, 'cybercafenavmesh', 'cyber_retreat3', 'retreath_fourth_fishg');
    ChangeNavigationMesh(2, 'cybercafenavmesh', 'cyber_retreat4', 'retreat_third_fishg');
    ChangeNavigationMesh(3, 'cybercafenavmesh', 'cyber_retreat1', 'retreat_first_fishg');
    ChangeNavigationMesh(4, 'cybercafenavmesh', 'cyber_retreat2', 'retreat_second_fishg');
    Goal_Set(1, GOAL_Wait, '111', 1, Vect(-206.000488, 6920.999023, -1350.000000), , 'guard_escape_4', , , , , MOVE_StandJog, , MOVE_CrouchWalk, , , , , , , , , , , 0.2, , 0.600000);
    Goal_Default(2, GOAL_Wait, '222', 1, Vect(-728.000000, 5552.000000, -995.000000), , 'guard_escape_3', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(3, GOAL_Wait, '333', 1, Vect(-3031.878906, 6940.089355, -985.000000), , 'guard_escape_1', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    Goal_Default(4, GOAL_Wait, '444', 1, Vect(-1842.000000, 7414.000000, -1000.000000), , 'guard_escape_2', , , , , MOVE_StandJog, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

