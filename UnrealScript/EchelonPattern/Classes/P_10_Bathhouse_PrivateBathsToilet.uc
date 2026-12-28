//=============================================================================
// P_10_Bathhouse_PrivateBathsToilet
//=============================================================================
class P_10_Bathhouse_PrivateBathsToilet extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_NpcFoley.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int PatternPlayed;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_CHANGED_DOOR_BROKEN:
            EventJump('StopPrivateBathsToiletBehaviour');
            break;
        case AI_HEAR_DOOR:
            EventJump('StopPrivateBathsToiletBehaviour');
            break;
        case AI_HEAR_QUIET_FOOTSTEP:
            EventJump('StopPrivateBathsToiletBehaviour');
            break;
        case AI_SEE_ENEMY_BARELY:
            EventJump('StopPrivateBathsToiletBehaviour');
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

    strOutput = strOutput @ "PatternPlayed =" @ PatternPlayed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier3')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EDisplaceSoldier3')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    PatternPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartPrivateBathsToiletBehaviour:
    Log("This pattern handles the behaviour of the guard coming out of the toilet.");
    SendUnrealEvent('EAIVolume_PrivateBaths_ToiletEvent_A');
    SendUnrealEvent('EAIVolume_PrivateBaths_ToiletEvent_B');
    Goal_Default(1, GOAL_Patrol, 'Patrol_01', 9, , , , 'PrivateBath_DG_Patrol_03');
    Log("");
    Goal_Set(1, GOAL_Wait, 'Wait01_PeePoint', 9, Vect(5648.631836, 5743.746582, -432.000000), , 'EInfoPoint_PrivateBaths_PeePoint', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Wait01_PeePoint');
    Goal_Set(1, GOAL_Anim, 'Anim02', 7, , , , , 'PissStNmBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim02');
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Play_Fol_NPC_Pee', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Goal_Set(1, GOAL_Anim, 'Anim03', 6, , , , , 'PissStNmNt0', false, , , , , false, true, , false, , , , None, 6, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim03');
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.StopNGo_NPC_Pee', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Goal_Set(1, GOAL_Anim, 'Anim04', 5, , , , , 'PissStNmEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim04');
    ResetGoals(1, '');
    Log("");
    Goal_Set(1, GOAL_Wait, 'Wait02_WashHands', 9, Vect(5506.543457, 6069.820801, -432.000000), , 'EInfoPoint_PrivateBaths_WashHandsAction_P01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Wait02_WashHands');
    Goal_Set(1, GOAL_Anim, 'Anim01', 8, , , , , 'Wash_StNmFd2_Debut', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim02', 7, , , , , 'Wash_StNmFd2_Cycle', false, , , , , false, true, , false, , , , None, 4, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim03', 6, , , , , 'Wash_StNmFd2_Fin', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim03');
    ResetGoals(1, '');
    Log("");
    Goal_Set(1, GOAL_Wait, 'Wait03_Com', 9, Vect(5804.366211, 6017.289551, -432.000000), , 'EInfoPoint_PrivateBaths_ComAfterWashHands01', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Anim, 'Anim01', 9, , , , , 'TalkStNmFd1_TkCm04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim02', 8, , , , , 'LookStNmUp1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim03', 7, , , , , 'LookStNmBk1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim04', 6, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(1, GOAL_Wait, 'Wait03_Com', 5, Vect(5454.968262, 5925.131348, -432.000000), , , , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Anim, 'Anim04', 4, , , , , 'LookStNmLt1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim04', 3, , , , , 'LookStNmRt1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_070_01Fli', 1, , , 0, false);
    EndConversation(false);
StopPrivateBathsToiletBehaviour:
    Log("");
    ResetGoals(1, '');
	SoundActors[0].PlaySound(Sound'SCX_NpcFoley.Stop_Fol_NPC_Pee', SLOT_SFX);
    End();
PEDEnd:
    End();
}

