//=============================================================================
// P_01_Panama_TheVP
//=============================================================================
class P_01_Panama_TheVP extends EPattern;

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
            EventJump('RepairClassic');
            break;
        case AI_DEAD:
            EventJump('VPDead');
            break;
        case AI_UNCONSCIOUS:
            EventJump('VPKnocked');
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

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPanamianColonel0')
            Members[1] = P.controller;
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
VPDead:
    Log("P_TheVP*************************(Label)*****VPDead**This event will be use to see if the VP is kill.");
    SendPatternEvent('P_01_Panama_Communications', 'KillTheVP');
    End();
VPKnocked:
    Log("P_TheVP*************************(Label)****VPKnocked***This event will be use if the VP is Knocked.");
    CheckVariables(V01_Panama(Level.VarObject).VPUsedForeRetinalScan, PEDOT_Equal, 1, 'DoNothing');
    SendPatternEvent('P_01_Panama_Communications', 'KnockTheVP');
    End();
VPHealtKnocked:
    Log("P_TheVP*************************(Label)***VPHealtKnocked****This event will see if someone will wake up the VP once Knocked.");
    CheckNPCState(1, 'VPAlwaysUnconscious', NPCState_Alive);
VPAlwaysUnconscious:
    CheckNPCState(1, 'VPStillUnconscious', NPCState_Unconscious);
    CheckNPCState(1, 'VPDead', NPCState_Dead);
    Sleep(1);
    Jump('VPHealt');
VPStillUnconscious:
    Sleep(1);
    Jump('VPHealtKnocked');
    End();
VolumeStartNervousScript:
    Log("P_TheVP*************************(Label)*****VolumeStartNervousScript");
    SendUnrealEvent('VPNervousVlo1');
    SendPatternEvent('P_01_Panama_ArchiveRoom', 'CheckVPStat');
JumpVPBecomeNervousRandom:
    Log("P_TheVP*************************(Label)*****JumpVPBecomeNervousRandom");
    CheckVariables(V01_Panama(Level.VarObject).AlarmBaseAlert, PEDOT_Equal, 1, 'DoNothing');
    JumpRandom('VpNervousRandomSlection1', 0.50, 'VpNervousRandomSlection2', 1.00, , , , , ,);
    End();
VpNervousRandomSlection1:
    Log("P_TheVP*************************(Label)*****VpNervousRandomSlection1**(RanSentences 1 to 5)");
    JumpRandom('NervousRandomSentence1', 0.20, 'NervousRandomSentence2', 0.40, 'NervousRandomSentence3', 0.60, 'NervousRandomSentence4', 0.80, 'NervousRandomSentence5', 1.00);
    End();
VpNervousRandomSlection2:
    Log("P_TheVP*************************(Label)*****VpNervousRandomSlection2**(RanSentences 6 to 10)");
    JumpRandom('NervousRandomSentence6', 0.20, 'NervousRandomSentence7', 0.40, 'NervousRandomSentence8', 0.60, 'NervousRandomSentence9', 0.80, 'NervousRandomSentence10', 1.00);
    End();
NervousRandomSentence1:
    Log("P_TheVP*************************(Label)*****NervousRandomSentence1");
    ResetGoals(1, 'WaitAnim2');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6024.000000, -8832.000000, 716.000000), 'VPFoucsPointA', 'VPPointA', , , , 1, MOVE_StandWalkSearch, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'WaitAnim1', 1, , 'VPFoucsPointA', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimEyes', 7, , 'VPFoucsPointA', , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimEyes');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_060_01VP', 1, , , 0, false);
    EndConversation(false);
    Sleep(3);
    Goal_Set(1, GOAL_MoveTo, 'MoveBackBPoint', 6, Vect(6000.000000, -8336.000000, 716.000000), , 'VPPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveBackBPoint');
    ResetGoals(1, 'WaitAnim1');
    Goal_Set(1, GOAL_Anim, 'WaitAnim2', 1, , 'VPFoucsPointB', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (16 - 8));
    Jump('JumpVPBecomeNervousRandom');
    End();
NervousRandomSentence2:
    Log("P_TheVP*************************(Label)*****NervousRandomSentence2");
    ResetGoals(1, 'WaitAnim2');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6024.000000, -8832.000000, 716.000000), 'VPFoucsPointA', 'VPPointA', , , , 1, MOVE_StandWalkSearch, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'WaitAnim1', 1, , 'VPFoucsPointA', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimEyes', 7, , 'VPFoucsPointA', , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimEyes');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_060_02VP', 1, , , 0, false);
    EndConversation(false);
    Sleep(3);
    Goal_Set(1, GOAL_MoveTo, 'MoveBackBPoint', 6, Vect(6000.000000, -8336.000000, 716.000000), , 'VPPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveBackBPoint');
    ResetGoals(1, 'WaitAnim1');
    Goal_Set(1, GOAL_Anim, 'WaitAnim2', 1, , 'VPFoucsPointB', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (16 - 8));
    Jump('JumpVPBecomeNervousRandom');
    End();
NervousRandomSentence3:
    Log("P_TheVP*************************(Label)*****NervousRandomSentence3");
    ResetGoals(1, 'WaitAnim2');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6024.000000, -8832.000000, 716.000000), 'VPFoucsPointA', 'VPPointA', , , , 1, MOVE_StandWalkSearch, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'WaitAnim1', 1, , 'VPFoucsPointA', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimEyes', 7, , 'VPFoucsPointA', , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimEyes');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_060_03VP', 1, , , 0, false);
    EndConversation(false);
    Sleep(3);
    Goal_Set(1, GOAL_MoveTo, 'MoveBackBPoint', 6, Vect(6000.000000, -8336.000000, 716.000000), , 'VPPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveBackBPoint');
    ResetGoals(1, 'WaitAnim1');
    Goal_Set(1, GOAL_Anim, 'WaitAnim2', 1, , 'VPFoucsPointB', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (16 - 8));
    Jump('JumpVPBecomeNervousRandom');
    End();
NervousRandomSentence4:
    Log("P_TheVP*************************(Label)*****NervousRandomSentence4");
    ResetGoals(1, 'WaitAnim2');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6024.000000, -8832.000000, 716.000000), 'VPFoucsPointA', 'VPPointA', , , , 1, MOVE_StandWalkSearch, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'WaitAnim1', 1, , 'VPFoucsPointA', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimEyes', 7, , 'VPFoucsPointA', , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimEyes');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_060_04VP', 1, , , 0, false);
    EndConversation(false);
    Sleep(3);
    Goal_Set(1, GOAL_MoveTo, 'MoveBackBPoint', 6, Vect(6000.000000, -8336.000000, 716.000000), , 'VPPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveBackBPoint');
    ResetGoals(1, 'WaitAnim1');
    Goal_Set(1, GOAL_Anim, 'WaitAnim2', 1, , 'VPFoucsPointB', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (16 - 8));
    Jump('JumpVPBecomeNervousRandom');
    End();
NervousRandomSentence5:
    Log("P_TheVP*************************(Label)*****NervousRandomSentence5");
    ResetGoals(1, 'WaitAnim2');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6024.000000, -8832.000000, 716.000000), 'VPFoucsPointA', 'VPPointA', , , , 1, MOVE_StandWalkSearch, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'WaitAnim1', 1, , 'VPFoucsPointA', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimEyes', 7, , 'VPFoucsPointA', , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimEyes');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_060_05VP', 1, , , 0, false);
    EndConversation(false);
    Sleep(3);
    Goal_Set(1, GOAL_MoveTo, 'MoveBackBPoint', 6, Vect(6000.000000, -8336.000000, 716.000000), , 'VPPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveBackBPoint');
    ResetGoals(1, 'WaitAnim1');
    Goal_Set(1, GOAL_Anim, 'WaitAnim2', 1, , 'VPFoucsPointB', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (16 - 8));
    Jump('JumpVPBecomeNervousRandom');
    End();
NervousRandomSentence6:
    Log("P_TheVP*************************(Label)*****NervousRandomSentence6");
    ResetGoals(1, 'WaitAnim2');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6024.000000, -8832.000000, 716.000000), 'VPFoucsPointA', 'VPPointA', , , , 1, MOVE_StandWalkSearch, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'WaitAnim1', 1, , 'VPFoucsPointA', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimEyes', 7, , 'VPFoucsPointA', , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimEyes');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_060_06VP', 1, , , 0, false);
    EndConversation(false);
    Sleep(3);
    Goal_Set(1, GOAL_MoveTo, 'MoveBackBPoint', 6, Vect(6000.000000, -8336.000000, 716.000000), , 'VPPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveBackBPoint');
    ResetGoals(1, 'WaitAnim1');
    Goal_Set(1, GOAL_Anim, 'WaitAnim2', 1, , 'VPFoucsPointB', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (16 - 8));
    Jump('JumpVPBecomeNervousRandom');
    End();
NervousRandomSentence7:
    Log("P_TheVP*************************(Label)*****NervousRandomSentence7");
    ResetGoals(1, 'WaitAnim2');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6024.000000, -8832.000000, 716.000000), 'VPFoucsPointA', 'VPPointA', , , , 1, MOVE_StandWalkSearch, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'WaitAnim1', 1, , 'VPFoucsPointA', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimEyes', 7, , 'VPFoucsPointA', , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimEyes');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_060_07VP', 1, , , 0, false);
    EndConversation(false);
    Sleep(3);
    Goal_Set(1, GOAL_MoveTo, 'MoveBackBPoint', 6, Vect(6000.000000, -8336.000000, 716.000000), , 'VPPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveBackBPoint');
    ResetGoals(1, 'WaitAnim1');
    Goal_Set(1, GOAL_Anim, 'WaitAnim2', 1, , 'VPFoucsPointB', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (16 - 8));
    Jump('JumpVPBecomeNervousRandom');
    End();
NervousRandomSentence8:
    Log("P_TheVP*************************(Label)*****NervousRandomSentence8");
    ResetGoals(1, 'WaitAnim2');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6024.000000, -8832.000000, 716.000000), 'VPFoucsPointA', 'VPPointA', , , , 1, MOVE_StandWalkSearch, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'WaitAnim1', 1, , 'VPFoucsPointA', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimEyes', 7, , 'VPFoucsPointA', , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimEyes');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_060_08VP', 1, , , 0, false);
    EndConversation(false);
    Sleep(3);
    Goal_Set(1, GOAL_MoveTo, 'MoveBackBPoint', 6, Vect(6000.000000, -8336.000000, 716.000000), , 'VPPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveBackBPoint');
    ResetGoals(1, 'WaitAnim1');
    Goal_Set(1, GOAL_Anim, 'WaitAnim2', 1, , 'VPFoucsPointB', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (16 - 8));
    Jump('JumpVPBecomeNervousRandom');
    End();
NervousRandomSentence9:
    Log("P_TheVP*************************(Label)*****NervousRandomSentence9");
    ResetGoals(1, 'WaitAnim2');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6024.000000, -8832.000000, 716.000000), 'VPFoucsPointA', 'VPPointA', , , , 1, MOVE_StandWalkSearch, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'WaitAnim1', 1, , 'VPFoucsPointA', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimEyes', 7, , 'VPFoucsPointA', , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimEyes');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_060_09VP', 1, , , 0, false);
    EndConversation(false);
    Sleep(3);
    Goal_Set(1, GOAL_MoveTo, '666', 6, Vect(6000.000000, -8336.000000, 716.000000), , , , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveBackBPoint');
    ResetGoals(1, 'WaitAnim1');
    Goal_Set(1, GOAL_Anim, 'WaitAnim2', 1, , 'VPFoucsPointB', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (16 - 8));
    Jump('JumpVPBecomeNervousRandom');
    End();
NervousRandomSentence10:
    Log("P_TheVP*************************(Label)*****NervousRandomSentence10");
    ResetGoals(1, 'WaitAnim2');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6024.000000, -8832.000000, 716.000000), 'VPFoucsPointA', 'VPPointA', , , , 1, MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Anim, 'WaitAnim1', 1, , 'VPFoucsPointA', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, 'AnimEyes', 7, , 'VPFoucsPointA', , , 'WaitStNmFd1_rub_eyes', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'AnimEyes');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_060_10VP', 1, , , 0, false);
    EndConversation(false);
    Sleep(3);
    Goal_Set(1, GOAL_MoveTo, 'MoveBackBPoint', 6, Vect(6000.000000, -8336.000000, 716.000000), , 'VPPointB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'MoveBackBPoint');
    ResetGoals(1, 'WaitAnim1');
    Goal_Set(1, GOAL_Anim, 'WaitAnim2', 1, , 'VPFoucsPointB', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Sleep(8 + FRand() * (16 - 8));
    Jump('JumpVPBecomeNervousRandom');
    End();
VPsPhoneAndIntercom:
    Log("P_TheVP*************************(Label)*****VPsPhoneAndIntercom");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_SPC_51_010_01Sec', 1, , , 0, false);
    Sleep(2);
    Talk(Sound'SCX_Voice_51Panama.Play_SPC_51_010_02Sec', 1, , , 0, false);
    Sleep(2);
    Talk(Sound'SCX_Voice_51Panama.Play_SPC_51_010_03Sec', 1, , , 0, false);
    End();
    Talk(Sound'SCX_Voice_51Panama.Play_SPC_51_020_01Rog', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_SPC_51_020_02Lon', 1, , , 0, false);
    EndConversation(false);
    End();
RepairClassic:
    Log("P_TheVP*************************(Label)*****RepairClassic");
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, 'fixMusique', 9, Vect(5647.070313, -8297.126953, 724.000000), , 'EInfoPointRepairRadio', , , , 10, MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'RepairClassic', 'fixMusique');
    Jump('VolumeStartNervousScript');
    End();
SwitchOnClassic:
    Log("P_TheVP*************************(Label)*****SwitchOnClassic");
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, 'fixMusique', 9, Vect(5647.070313, -8297.126953, 724.000000), , 'EInfoPointRepairRadio', , , , 10, MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'SwitchOnClassic', 'fixMusique');
    SendUnrealEvent('VpsRadio', 'toggle');
    Jump('VolumeStartNervousScript');
    End();
DoNothing:
    Log("P_TheVP*************************(Label)*****DoNothing");
    End();
PEDEnd:
    End();
}

