//=============================================================================
// P_09_SeoulTwo_Slaughter
//=============================================================================
class P_09_SeoulTwo_Slaughter extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int NK_teleport;
var int SK_convo;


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

    strOutput = strOutput @ "NK_teleport =" @ NK_teleport $ "LINE_BREAK";
    strOutput = strOutput @ "SK_convo =" @ SK_convo $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ESouthKoreanSoldier2')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier8')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier9')
            Members[3] = P.controller;
        if (P.name == 'ESouthKoreanSoldier3')
            Members[4] = P.controller;
        if (P.name == 'ESouthKoreanSoldier4')
            Members[5] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger1')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    NK_teleport = 0;
    SK_convo = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("this pattern controls the events in Market 1");
Fire:
    Log("this sets off the scene with the SK getting gunned down");
    CheckVariables(SK_convo, PEDOT_Equal, 1, 'set_enemy');
    Sleep(1);
    SendPatternEvent('NKSoundEFX', 'TheEndObjectives');
    SendPatternEvent('SKSoundEFX', 'TheEndObjectives');
    SendPatternEvent('Mrkt1com', 'under_fire');
    ChangeVariableValue(SK_convo, 1, PEDVMT_SetTo);
set_enemy:
    Log("sets all enemies in market 1");
    SetEnemy(2, 'SKSol_Manchu');
    SetEnemy(2, 'SKSol_Hsin');
    SetEnemy(4, 'Young_Soo');
    SetEnemy(5, 'Young_Soo');
    Log("all enemies should be set");
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Shoot, 'preshoot', 1, , , 'Dong', , , , 3, MOVE_NotSpecified, , , , , , , true);
    WaitForGoal(GOAL_Shoot, 2, , 'preshoot');
    Goal_Default(1, GOAL_Wait, 'dong_wait', 1, Vect(-956.578613, 3366.964355, 742.000000), , 'chul_point', , , , 1, MOVE_StandJog, , MOVE_CrouchWalk, 0.2);
    WaitForGoal(GOAL_Wait, 1, , 'dong_wait');
    Goal_Set(1, GOAL_Shoot, 'DongShoot', 2, , , 'SKTarget01', , , , 3, MOVE_NotSpecified, , , , , , , true);
    WaitForGoal(GOAL_Shoot, 1, , 'DongShoot');
    Log("first goal shoots");
    Goal_Set(2, GOAL_Shoot, 'shoot', 2, , , 'Dong', , , , 4, MOVE_NotSpecified, , , , , , , true);
    WaitForGoal(GOAL_Shoot, 2, , 'shoot');
    Log("second goal shoots");
    Goal_Set(1, GOAL_Anim, 'anim1', 3, , , , , 'HurtStAlRa2', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
kill1:
    KillNPC('Dong', 'Young_Soo');
    Sleep(2);
    CheckVariables(NK_teleport, PEDOT_Equal, 1, 'TheEndObjectives');
    SendPatternEvent('Mrkt1com', 'under_fire2');
    Teleport(3, 'teleport_tank', false, false,);
    Goal_Default(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_CrouchWalk, 0.2);
    SetEnemy(3, 'SKSol_Manchu');
    SetEnemy(3, 'SKSol_Hsin');
    SetEnemy(4, 'Young_Kim');
    SetEnemy(5, 'Young_Kim');
    ChangeVariableValue(NK_teleport, 1, PEDVMT_SetTo);
    End();
TheEndObjectives:
    Log("where patterns come to end");
    End();
PEDEnd:
    End();
}

