//=============================================================================
// P_04_GCS_ConvPubPhoneChu
//=============================================================================
class P_04_GCS_ConvPubPhoneChu extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\Coop_GCS_SFX.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_54GSC.uax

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
        if (P.name == 'ENorthKoreanColonel0')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite9')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject7')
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
    Log("This Pattern deals with chu having a conversation on the public phone in the main hall.");
ChuGoToPhone:
    Log("Chu gets triggered to go answer the Phone.");
    Sleep(20);
	SoundActors[0].PlaySound(Sound'Coop_GCS_SFX.Play_Sfx_C04_PhRing', SLOT_SFX);
    Sleep(3.5);
    FollowerLeader(true, 2, 1);
    SendPatternEvent('P_04_GCS_MainHallGuards', 'HallGuardsMove');
    Goal_Set(1, GOAL_MoveTo, '100', 9, Vect(4933.229004, -14783.435547, 1500.000000), 'telephone', 'telephoneInfoPoint', , , , , MOVE_StandWalk, , , , , , , , , 0.470000, , , , , false);
    Goal_Set(1, GOAL_Anim, '102', 8, , , 'CentralPhoneReciever', , 'CoopLc04StNmXX0_Chu_GrabPhone', false, , , , , false, false, , true, , , , None, 1, 'tag_PayPhoneReceiver_GCS', 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '102');
    Goal_Set(1, GOAL_Anim, '102', 8, , , 'CentralPhoneReciever', , 'CoopLc04StNmXX0_Chu_TalkPhone', false, , , , , false, false, , true, , , , None, 0, 'tag_PayPhoneReceiver_GCS', 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_01Chu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_02Kim', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_03Chu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_04Kim', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_05Chu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_06Kim', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_07Chu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_08Kim', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_09Chu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_10Kim', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_010_14Chu', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V04_GCS(Level.VarObject).ChuHangedUpPhone, 1, PEDVMT_SetTo);
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Anim, '104', 8, , , 'CentralPhoneReciever', , 'CoopLc04StNmXX0_Chu_GrabPhone', false, , , , , true, false, , true, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '104');
    SendPatternEvent('P_04_GCS_Communications', 'PubPhoneConvEardedComm');
    SendPatternEvent('P_04_GCS_ChuBodyGuard', 'EscortChu');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(9259.000000, -16238.000000, 1273.000000), , 'CHU_Sneeze', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'WaitStNrFd1_sleep', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'WaitStNrFd1_sneeze', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_MoveTo, '106', 6, Vect(9760.000000, -14784.000000, 1260.000000), 'DoorCasier', 'lockertag', , , , , MOVE_StandWalk, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, 'EndThisPattern', '106');
    FollowerLeader(false, 2,);
LockerDoor:
    Log("The Locker");
    SendPatternEvent('P_04_GCS_Communications', 'TakeChuOutComm');
    SendUnrealEvent('LockerRoomKeypad', 'Interaction_Activate');
    Goal_Set(1, GOAL_Anim, '108', 8, , 'DoorCasier', , , 'CoopLc04StNmXX0_Chu_Anti01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '110', 7, , 'DoorCasier', 'LockerSeryngue', , 'CoopLc04StNmXX0_Chu_Anti02', false, , , , , false, true, , true, , , , None, 1, 'FlareBone', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '112', 6, , 'DoorCasier', , , 'CoopLc04StNmXX0_Chu_Anti03', false, , , , , false, true, , true, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '108');
    SendUnrealEvent('DoorCasier', 'Activate');
    WaitForGoal(GOAL_Anim, 1, , '110');
    SendPatternEvent('P_04_GCS_Communications', 'YouKilledChuComm');
    End();
PostSearchAndAttack:
    Log("BHU Post attack behavior");
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, '106', 9, Vect(9760.000000, -14784.000000, 1260.000000), 'DoorCasier', 'lockertag', , , , , MOVE_StandWalk, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(1, GOAL_Anim, '108', 8, , 'DoorCasier', , , 'CoopLc04StNmXX0_Chu_Anti01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '110', 7, , 'DoorCasier', 'LockerSeryngue', , 'CoopLc04StNmXX0_Chu_Anti02', false, , , , , false, true, , true, , , , None, 1, 'FlareBone', 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '112', 6, , 'DoorCasier', , , 'CoopLc04StNmXX0_Chu_Anti03', false, , , , , false, true, , true, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '108');
    CheckNPCState(1, 'EndThisPattern', NPCState_Grabbed);
    SendUnrealEvent('DoorCasier', 'Activate');
    WaitForGoal(GOAL_Anim, 1, , '110');
    SendPatternEvent('P_04_GCS_Communications', 'YouKilledChuComm');
    End();
Finished:
    Log("Chu has taken the antidote.");
    EndMission(false, 0);
EndThisPattern:
    End();
PEDEnd:
    End();
}

