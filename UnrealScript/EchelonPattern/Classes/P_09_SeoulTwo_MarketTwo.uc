//=============================================================================
// P_09_SeoulTwo_MarketTwo
//=============================================================================
class P_09_SeoulTwo_MarketTwo extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Fight_KoreanInexp.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int gil_run;
var int NK_Out;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[4])
                EventJump('NK_Out');
            else if (TriggerActor == Members[5])
                EventJump('NK_Out');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "gil_run =" @ gil_run $ "LINE_BREAK";
    strOutput = strOutput @ "NK_Out =" @ NK_Out $ "LINE_BREAK";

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
        if (P.name == 'ENorthKoreanSoldier13')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier12')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanElite1')
            Members[4] = P.controller;
        if (P.name == 'ENorthKoreanElite2')
            Members[5] = P.controller;
        if (P.name == 'ENorthKoreanSoldier14')
            Members[6] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    gil_run = 0;
    NK_Out = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Controls events in Market Two");
NK_Out:
    Log("if NK chil or gil is dead");
    CheckVariables(V09_SeoulTwo(Level.VarObject).Esix_NK_out, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).first_plane_played, PEDOT_Equal, 0, 'TheEndObjectives');
    CheckVariables(V09_SeoulTwo(Level.VarObject).SpawnNKok, PEDOT_Equal, 0, 'TheEndObjectives');
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).Esix_NK_out, 1, PEDVMT_SetTo);
Spawn_NK:
    Log("spawns NK at crashsite");
    Teleport(6, 'nk_tp', false, false,);
    Goal_Default(6, GOAL_Wait, '666', 1, Vect(6632.133301, 2749.045654, 564.000000), , 'nk_tp', , , , 4, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(6, GOAL_Patrol, 'patrol', 1, , , , 'Plane_patrol2');
    End();
Run:
    Log("NK run when missle comes");
    Sleep(18);
    ChangeNavigationMesh(4, 'NavMeshActor_e6', 'Sub_G1',);
    ChangeNavigationMesh(5, 'NavMeshActor_e6', 'Sub_G1',);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Fight_KoreanInexp.Play_random_INK_Fig_Tea_Ret', 4, , , 0, true);
    EndConversation(true);
    Goal_Default(4, GOAL_Wait, 'ChilRun', 1, Vect(5714.000000, 830.000000, 540.000000), 'chil_retreat', 'chil_retreat', , , , , MOVE_StandJog, , MOVE_CrouchWalk, 0.2);
    Goal_Default(5, GOAL_Wait, 'GilRun', 1, Vect(5704.000000, 746.000000, 540.000000), 'gil_retreat', 'gil_retreat', , , , , MOVE_StandJog, , MOVE_CrouchWalk, 0.2);
    CheckVariables(V09_SeoulTwo(Level.VarObject).Esix_NK_out, PEDOT_Equal, 0, 'TheEndObjectives');
    ChangeNavigationMesh(6, 'NavMeshActor_e6', 'Sub_G1',);
    Goal_Default(6, GOAL_Wait, 'PolRun', 1, Vect(6640.639160, 2749.045654, 564.000000), 'nk_tp', 'nk_tp', , , , , MOVE_StandJog, , MOVE_CrouchWalk, 0.2);
    End();
TheEndObjectives:
    Log("where MarketTwo patterns come to die");
    End();
PEDEnd:
    End();
}

