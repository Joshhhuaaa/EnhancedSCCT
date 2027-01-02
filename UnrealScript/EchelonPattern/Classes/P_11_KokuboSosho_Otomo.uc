//=============================================================================
// P_11_KokuboSosho_Otomo
//=============================================================================
class P_11_KokuboSosho_Otomo extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('DeadOtomo');
            break;
        case AI_TAKE_DAMAGE:
            if (TriggerActor == Members[1])
                EventJump('DeadOtomo');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('DeadOtomo');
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
        if (P.name == 'EToshiroOtomo0')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger2')
            SoundActors[0] = A;
        if (A.name == 'EGameplayObject21')
            SoundActors[1] = A;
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
    Log("This pattern controls Otomo's actions, up intil his suicide.");
MilestoneOtomo:
    Log("Start of the otomo hara-kiri pattern.");
    Goal_Set(1, GOAL_Wait, '2', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'WaitStNmFd1', , 10000000, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    SendUnrealEvent('ESam', 'Sam_Converse');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
otomoA:
	SoundActors[1].PlaySound(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_060_01Oto', SLOT_Voice);
    Goal_Set(1, GOAL_Anim, '111', 4, , , , , 'LC11_060_HaraKiri_A', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '111');
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_060_02Fis', 0, , , 0, false);
otomoB:
	SoundActors[1].PlaySound(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_060_03Oto', SLOT_Voice);
    Goal_Set(1, GOAL_Anim, '112', 4, , , , , 'LC11_060_HaraKiri_B', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '112');
    Goal_Set(1, GOAL_Anim, '113', 4, , , , , 'LC11_060_Pose_A', false, , , , , false, false, , false, , , , None, 2, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '113');
    Goal_Set(1, GOAL_Anim, '114', 4, , , , , 'LC11_060_Tran_A_B', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '114');
    Goal_Set(1, GOAL_Anim, '115', 4, , , , , 'LC11_060_Pose_B', false, , , , , false, false, , false, , , , None, 5, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '115');
    Goal_Set(1, GOAL_Anim, '116', 4, , , , , 'LC11_060_Tran_C_B', false, , , , , true, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '116');
    Goal_Set(1, GOAL_Anim, '117', 4, , , , , 'LC11_060_Pose_C', false, , , , , false, false, , false, , , , None, 12, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '117');
    Goal_Set(1, GOAL_Anim, '118', 4, , , , , 'LC11_060_Tran_A_C', false, , , , , true, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '118');
    Goal_Set(1, GOAL_Anim, '119', 4, , , , , 'LC11_060_Pose_A', false, , , , , false, false, , false, , , , None, 14, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '119');
    Goal_Set(1, GOAL_Anim, '120', 4, , , , , 'LC11_060_Tran_A_C', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '120');
    Goal_Set(1, GOAL_Anim, '121', 4, , , , , 'LC11_060_Pose_C', false, , , , , false, false, , false, , , , None, 20, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '121');
    Goal_Set(1, GOAL_Anim, '122', 4, , , , , 'LC11_060_Tran_C_B', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '122');
    Goal_Set(1, GOAL_Anim, '123', 4, , , , , 'LC11_060_Pose_B', false, , , , , false, false, , false, , , , None, 18, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '123');
    Goal_Set(1, GOAL_Anim, '124', 4, , , , , 'LC11_060_Tran_B_B', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '124');
    Goal_Set(1, GOAL_Anim, '125', 4, , , , , 'LC11_060_Pose_B', false, , , , , false, false, , false, , , , None, 9, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '125');
    Goal_Set(1, GOAL_Wait, '222', 2, Vect(0.000000, 0.000000, 0.000000), , , , 'LC11_060_Pose_B', , 10000000, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
	WaitForSound(1, Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_060_03Oto');
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_060_04Fis', 0, , , 0, false);
otomoC:
	SoundActors[1].PlaySound(Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_060_05Oto', SLOT_Voice);
    Goal_Set(1, GOAL_Anim, '126', 4, , , , , 'LC11_060_Tran_A_B', false, , , , , true, false, , false, , , , None, 1, , 0.1, , , false);
    WaitForGoal(GOAL_Anim, 1, , '126');
    Goal_Set(1, GOAL_Anim, '127', 4, , , , , 'LC11_060_Pose_A', false, , , , , false, false, , false, , , , None, 19, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '127');
    Goal_Set(1, GOAL_Anim, '128', 4, , , , , 'LC11_060_Tran_A_B', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '128');
    Goal_Set(1, GOAL_Anim, '129', 4, , , , , 'LC11_060_Pose_B', false, , , , , false, false, , false, , , , None, 3, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '129');
    Goal_Set(1, GOAL_Anim, '130', 4, , , , , 'LC11_060_Tran_B_B', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '130');
    Goal_Set(1, GOAL_Anim, '131', 4, , , , , 'LC11_060_Pose_B', false, , , , , false, false, , false, , , , None, 6, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '131');
    Goal_Set(1, GOAL_Anim, '132', 4, , , , , 'LC11_060_Tran_B_B', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '132');
    Goal_Set(1, GOAL_Anim, '133', 4, , , , , 'LC11_060_Pose_B', false, , , , , false, false, , false, , , , None, 6, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '133');
    Goal_Set(1, GOAL_Anim, '134', 4, , , , , 'LC11_060_Tran_A_B', false, , , , , true, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '134');
    Goal_Set(1, GOAL_Anim, '135', 4, , , , , 'LC11_060_Pose_A', false, , , , , false, false, , false, , , , None, 12, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '135');
    Goal_Set(1, GOAL_Anim, '136', 4, , , , , 'LC11_060_Tran_A_C', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '136');
    Goal_Set(1, GOAL_Anim, '137', 4, , , , , 'LC11_060_Pose_C', false, , , , , false, false, , false, , , , None, 8, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '137');
    Goal_Set(1, GOAL_Anim, '138', 4, , , , , 'LC11_060_Tran_C_B', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '138');
    Goal_Set(1, GOAL_Anim, '139', 4, , , , , 'LC11_060_Pose_B', false, , , , , false, false, , false, , , , None, 10, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '139');
    Goal_Set(1, GOAL_Anim, '140', 4, , , , , 'LC11_060_Tran_A_B', false, , , , , true, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '140');
    Goal_Set(1, GOAL_Anim, '141', 4, , , , , 'LC11_060_Pose_A', false, , , , , false, false, , false, , , , None, 20, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '141');
    Goal_Set(1, GOAL_Anim, '142', 4, , , , , 'LC11_060_Tran_A_E', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '142');
    Goal_Set(1, GOAL_Anim, '143', 4, , , , , 'LC11_060_Pose_E', false, , , , , false, false, , false, , , , None, 20, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '143');
    Goal_Set(1, GOAL_Anim, '144', 4, , , , , 'LC11_060_Tran_A_E', false, , , , , true, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '144');
    Goal_Set(1, GOAL_Anim, '145', 4, , , , , 'LC11_060_Pose_A', false, , , , , false, false, , false, , , , None, 18, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '145');
    Goal_Set(1, GOAL_Anim, '146', 4, , , , , 'LC11_060_Tran_A_D', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '146');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, '147', 4, Vect(0.000000, 0.000000, 0.000000), , , , 'LC11_060_Pose_D', , 10000, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
	WaitForSound(1, Sound'SCX_Voice_11KokuboSosho.Play_CNV_11_060_05Oto');
    Goal_Set(1, GOAL_Anim, '148', 4, , , 'OtomoKnife', , 'LC11_060_HaraKiri_C', true, , , , , false, false, , true, , , , None, 1, 'tagTantoKnife_NPC', 0.2, , , false);
    Sleep(5);
    SendUnrealEvent('Otomo', 'EVENT_DropAccessories');
    SendUnrealEvent('ESam', 'Sam_ConverseEnd');
    WaitForGoal(GOAL_Anim, 1, , '148');
    Goal_Set(1, GOAL_Anim, '9696969', 4, , , , , 'LC11_060_HaraKiri_D', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    EndConversation(false);
    SendUnrealEvent('Otomo', 'SetNotResponsive');
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).OtomoSpeech, 1, PEDVMT_SetTo);
    Jump('OtomoKillsHimself');
    End();
OtomoKillsHimself:
    Log("Otomo stabs his guts.");
    SendPatternEvent('Obj', 'HaraKiriObjectives');
    SendPatternEvent('Sec', 'FinalGrateASecurity');
    Jump('CheckNoKillOtomo');
    End();
CheckNoKillOtomo:
    Log("Background check to see of Otomo has been killed.");
    Sleep(300);
    KillNPC('Otomo',);
    End();
DeadOtomo:
    Log("If Otomo dies.");
    SendPatternEvent('Comm', 'OtomoMurdererCommunications');
    End();
TheEnd:
    Log("Ends Otomo pattern");
    ResetGoals(1, '');
    End();
PEDEnd:
    End();
}

