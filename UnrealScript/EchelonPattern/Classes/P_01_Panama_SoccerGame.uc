//=============================================================================
// P_01_Panama_SoccerGame
//=============================================================================
class P_01_Panama_SoccerGame extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\Coop_Pan_Amb.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_51Panama.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_CHANGED_MALFUNCTIONING:
            EventJump('RepairTV');
            break;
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
        if (P.name == 'EPanamianSoldier9')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier8')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ETelevision1')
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
SoccerGameConversation:
    Log("P_01_Panama_SoccerGame*************(Label)**************SoccerGameConversation");
    CheckNPCState(1, 'DoNothing', NPCState_InAttack);
    CheckNPCState(1, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    CheckVariables(V01_Panama(Level.VarObject).AlarmBaseAlert, PEDOT_Equal, 1, 'DoNothing');
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
	SoundActors[0].PlaySound(Sound'Coop_Pan_Amb.Stop_TH_CO_AM_FOOTLP', SLOT_SFX);
	SoundActors[0].PlaySound(Sound'Coop_Pan_Amb.Play_TH_CO_AM_FOOTGOAL', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    JumpRandom('SoccerGameConversationFirstVariant', 0.34, 'SoccerGameConversationSecondVariant', 0.67, 'SoccerGameConversationThirdVariant', 1.00, , , ,);
SoccerGameConversationFirstVariant:
    Log("P_01_Panama_SoccerGame*************(Label)**************SoccerGameConversationFirstVariant");
    Sleep(5);
    CheckNPCState(1, 'DoNothing', NPCState_InAttack);
    CheckNPCState(1, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'SittBCNmTr0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'FirstWaitSol1', 1, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'SittDDNmBB0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'SittEANmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'SittEENmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_01Ole', 1, , , 0, false);
    Sleep(2);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'SittDENmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_02Vid', 2, , , 0, false);
    Sleep(3);
    Goal_Set(1, GOAL_Anim, '666', 3, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_03Ole', 1, , , 0, false);
    Sleep(1);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_04Vid', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'CoopLc01SiClXX0_Futbol01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'CoopLc01SiClXX0_Futbol01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_05Ole', 1, , , 0, false);
    EndConversation(false);
    End();
SoccerGameConversationSecondVariant:
    Log("P_01_Panama_SoccerGame*************(Label)**************SoccerGameConversationSecondVariant");
    Sleep(4);
    CheckNPCState(1, 'DoNothing', NPCState_InAttack);
    CheckNPCState(1, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'SittBCNmTr0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'FirstWaitSol1', 1, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'SittDDNmBB0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'SittEANmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'SittEENmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_06Ole', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'SittDENmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_07Vid', 2, , , 0, false);
    Sleep(3);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_08Ole', 1, , , 0, false);
    Sleep(2);
    Goal_Set(1, GOAL_Anim, '666', 3, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_09Vid', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'CoopLc01SiClXX0_Futbol02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_10Ole', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'CoopLc01SiClXX0_Futbol02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_11Vid', 2, , , 0, false);
    EndConversation(false);
    End();
SoccerGameConversationThirdVariant:
    Log("P_01_Panama_SoccerGame*************(Label)**************SoccerGameConversationThirdVariant");
    Sleep(4);
    CheckNPCState(1, 'DoNothing', NPCState_InAttack);
    CheckNPCState(1, 'DoNothing', NPCState_InSearch);
    CheckNPCState(2, 'DoNothing', NPCState_InAttack);
    CheckNPCState(2, 'DoNothing', NPCState_InSearch);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'SittBCNmTr0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'FirstWaitSol1', 1, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'SittDDNmBB0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'SittEANmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'SittEENmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_12Ole', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'SittDENmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_13Vid', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 3, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_14Ole', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'CoopLc01SiClXX0_Futbol02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_15Vid', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'CoopLc01SiClXX0_Futbol02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_16Ole', 1, , , 0, false);
    EndConversation(false);
    End();
MemberOneLoopSentences:
    Log("P_01_Panama_SoccerGame*************(Label)**************MemberOneLoopSentences");
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'SittBCNmTr0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'FirstWaitSol1', 1, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'SittDDNmBB0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'SittEANmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'SittEENmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_17Ole', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'SittDENmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_18Ole', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 3, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_19Ole', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'CoopLc01SiClXX0_Futbol01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'CoopLc01SiClXX0_Futbol01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_20Ole', 1, , , 0, false);
    EndConversation(true);
    End();
MemberTwoLoopSentences:
    Log("P_01_Panama_SoccerGame*************(Label)**************MemberTwoLoopSentences");
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'SittBCNmTr0', false, , , , , true, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'FirstWaitSol1', 1, , , , , 'SittBBNmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'SittDDNmBB0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 1, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'SittDDNmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'SittEANmTr0', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'SittEENmCC0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_21Vid', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'SittDENmTr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_22Vid', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 3, , , , , 'SittEENmAA0', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'CoopLc01SiClXX0_Futbol01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_23Vid', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'CoopLc01SiClXX0_Futbol01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_030_24Vid', 2, , , 0, false);
    EndConversation(true);
    End();
RepairTV:
    Log("P_Lounge******************************(Label)****RepairTV**Once the TV bug this script will send the BodyGuard in front of the Door to see what's goig on.");
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(3210.478027, -8885.312500, 735.000000), , 'EInfoPointRepairTV', , , , , MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.000000);
    Sleep(10);
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(2758.499268, -9165.251953, 735.000000), , 'EInfoPointRepairTVFinishRepair', , , , , MOVE_NotSpecified, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.000000);
    End();
DoNothing:
    Log("P_Lounge******************************(Label)****DoNothing");
    End();
PEDEnd:
    End();
}

