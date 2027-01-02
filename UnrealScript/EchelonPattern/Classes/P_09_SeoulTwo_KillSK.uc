//=============================================================================
// P_09_SeoulTwo_KillSK
//=============================================================================
class P_09_SeoulTwo_KillSK extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Gun.uax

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
        if (P.name == 'ENorthKoreanSoldier8')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier9')
            Members[2] = P.controller;
        if (P.name == 'ESouthKoreanSoldier4')
            Members[3] = P.controller;
        if (P.name == 'ESouthKoreanSoldier3')
            Members[4] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger1')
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
    Log("this kills SK in mrkt 1");
    CheckVariables(V09_SeoulTwo(Level.VarObject).hsin_out, PEDOT_Equal, 1, 'THe_End_Objectives');
shoot_Hsin:
    Goal_Set(1, GOAL_Shoot, 'soo_shoot2', 2, , , , , , , 3, MOVE_NotSpecified, , , , , , , true);
    WaitForGoal(GOAL_Shoot, 1, , 'soo_shoot');
    KillNPC('SKSol_Hsin', 'Young_Soo');
    End();
Kim_Kill_SK:
    Log("Kim kills the sk in Mrkt1");
    ResetGoals(2, '');
    CheckVariables(V09_SeoulTwo(Level.VarObject).manchu_out, PEDOT_Equal, 1, 'shoot_Hsin_two');
    Goal_Set(2, GOAL_Shoot, 'kim_shoot', 2, , , 'SKSol_Manchu', , , , 3, MOVE_NotSpecified, , , , , , , true);
    WaitForGoal(GOAL_Shoot, 1, , 'kim_shoot');
    KillNPC('SKSol_Manchu',);
    CheckVariables(V09_SeoulTwo(Level.VarObject).hsin_out, PEDOT_Equal, 1, 'THe_End_Objectives');
shoot_Hsin_two:
    Goal_Set(2, GOAL_Shoot, 'kim_shoot2', 2, , , , , , , 3, MOVE_NotSpecified, , , , , , , true);
    WaitForGoal(GOAL_Shoot, 1, , 'kim_shoot2');
    KillNPC('SKSol_Hsin',);
    End();
KillSK:
    Log("this kills the sk in Mrkt1");
    ChangeVariableValue(V09_SeoulTwo(Level.VarObject).sam_market_nospawn, 1, PEDVMT_SetTo);
    CheckVariables(V09_SeoulTwo(Level.VarObject).mrkt1_nk_dead, PEDOT_Equal, 1, 'THe_End_Objectives');
AK101_single_shots:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Aicw_Sin', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Aicw_Sin', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
    Goal_Set(3, GOAL_Anim, 'anim1', 3, , , , , 'HurtStAlRa2', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    KillNPC('SKSol_Hsin', 'Young_Soo');
    Sleep(3);
AK101_burst_fire:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Switch_Ak101_Bur', SLOT_SFX);
    Sleep(0.25 + FRand() * (1 - 0.25));
	SoundActors[0].PlaySound(Sound'SCX_Gun.StopNgo_Ak101_Bur', SLOT_SFX);
    Goal_Set(4, GOAL_Anim, 'anim1', 3, , , , , 'HurtStAlRa2', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    KillNPC('SKSol_Manchu', 'Young_Soo');
    Sleep(2);
    End();
Pong_Kill_SK:
    Log("this kills the sk in Mrkt1 (pong)");
    CheckNPCState(5, 'TheEndObjectives', NPCState_Dead);
    CheckNPCState(5, 'TheEndObjectives', NPCState_Unconscious);
    End();
THe_End_Objectives:
    Log("where KILLsk comes to end");
    End();
PEDEnd:
    End();
}

