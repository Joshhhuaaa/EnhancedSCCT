//=============================================================================
// P_09_SeoulTwo_Mrkt1
//=============================================================================
class P_09_SeoulTwo_Mrkt1 extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int sniper;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[2])
                EventJump('Manchu_Out');
            else if (TriggerActor == Members[1])
                EventJump('Hsin_Out');
            else if (TriggerActor == Members[3])
                EventJump('Kim_Out');
            else if (TriggerActor == Members[4])
                EventJump('Soo_Out');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[2])
                EventJump('Manchu_Out');
            else if (TriggerActor == Members[1])
                EventJump('Hsin_Out');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "sniper =" @ sniper $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ESouthKoreanSoldier4')
            Members[1] = P.controller;
        if (P.name == 'ESouthKoreanSoldier3')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier9')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanSoldier8')
            Members[4] = P.controller;
        if (P.name == 'ENorthKoreanSoldier10')
            Members[5] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    sniper = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("this controls the NK and SK in market 1 ");
fire:
    Log("this starts the real fight");
    End();
    Log("this controls the NK and SK in market 1 after deaths of enemies");
SK_Dead:
    Log("this controls the NK if both SK are dead");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).mrkt1_sk_dead, 1, PEDVMT_SetTo);
    Sleep(5);
    ResetGoals(4, '');
    ChangeNavigationMesh(4, 'NavMeshActor', 'Sub_G4',);
    Goal_Default(4, GOAL_Patrol, '143', 1, , , , 'NK_Mrkt1_Patrol');
    End();
NK_Dead:
    Log("this controls the SK if all NK are dead");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).mrkt1_nk_dead, 1, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Wait, 'hsinwait', 9, Vect(-637.571655, 3862.078369, 739.000000), , 'hsin_Point', , , , , MOVE_CrouchWalk, , MOVE_CrouchWalk, 0.2);
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Wait, 'manchwait', 9, Vect(-594.379639, 3705.908936, 739.000000), , 'Manchu_Point', , , , , MOVE_CrouchWalk, , MOVE_CrouchWalk, 0.2);
    End();
    Log("checks on SK states");
Hsin_Out:
    Log("set flag if hsin is uncon or dead");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).hsin_out, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).manchu_out, PEDOT_Equal, 1, 'SK_Dead');
    End();
Manchu_Out:
    Log("set flag if manchu is uncon or dead");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).manchu_out, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).hsin_out, PEDOT_Equal, 1, 'SK_Dead');
    End();
    Log("checks on NK states");
Kim_Out:
    Log("set flag if kim is dead and teleports sniper!");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).kim_out, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).sam_market_nospawn, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(sniper, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(sniper, 1, PEDVMT_SetTo);
    Teleport(5, 'telep', false, false,);
    SetEnemy(5, 'SKSol_Hsin');
    SetEnemy(5, 'SKSol_Manchu');
    SetEnemy(1, 'NKSol_Pong');
    SetEnemy(2, 'NKSol_Pong');
    Goal_Default(5, GOAL_Patrol, '232', 1, , , , 'pong_patrol');
    CheckVariables(V09_SeoulTwo(Level.VarObject).soo_out, PEDOT_Equal, 1, 'NK_Dead');
    End();
Soo_Out:
    Log("set flag if soo is dead and teleport sniper!");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).soo_out, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).sam_market_nospawn, PEDOT_Equal, 1, 'TheEndObjectives');
    CheckVariables(sniper, PEDOT_Equal, 1, 'TheEndObjectives');
    ChangeVariableValue(sniper, 1, PEDVMT_SetTo);
    Teleport(5, 'telep', false, false,);
    SetEnemy(5, 'SKSol_Hsin');
    SetEnemy(5, 'SKSol_Manchu');
    SetEnemy(1, 'NKSol_Pong');
    SetEnemy(2, 'NKSol_Pong');
    Goal_Default(5, GOAL_Patrol, '232', 1, , , , 'pong_patrol');
    CheckVariables(V09_SeoulTwo(Level.VarObject).soo_out, PEDOT_Equal, 1, 'NK_Dead');
    End();
TheEndObjectives:
    Log("where mrkt 2 pattern comes to end");
    End();
PEDEnd:
    End();
}

