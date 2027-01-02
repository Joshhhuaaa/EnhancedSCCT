//=============================================================================
// P_01_Panama_LockerRoom
//=============================================================================
class P_01_Panama_LockerRoom extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_51Panama.uax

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

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPanamianSoldier4')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier5')
            Members[2] = P.controller;
        if (P.name == 'EPanamianSoldier7')
            Members[3] = P.controller;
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
StartLockerRoomConversation:
    Log("P_01_Panama_LockerRoom****************************(Label)********StartLockerRoomConversation");
    CheckVariables(V01_Panama(Level.VarObject).AlarmBaseAlert, PEDOT_Equal, 1, 'DoNothing');
    SendUnrealEvent('LockerConvVol1');
    SendUnrealEvent('LockerConvVol2');
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    JumpRandom('LockerRoomConvFirstVarant', 0.34, 'LockerRoomConvSecondVarant', 0.67, 'LockerRoomConvThirdVarant', 1.00, , , ,);
LockerRoomConvFirstVarant:
    Log("P_01_Panama_LockerRoom****************************(Label)********LockerRoomConvFirstVarant");
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'LockerSol1Patrol');
    Goal_Default(3, GOAL_Patrol, '666', 1, , , , 'LockerRoomSmalPatrol');
    Goal_Set(2, GOAL_Anim, 'WaitS2', 2, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    Goal_Set(3, GOAL_Anim, 'WaitS3', 2, , 'EEliteForceBackUp01', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 9, , 'EEliteForceBackUp02', , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_01Ari', 1, , , 0, false);
    Goal_Set(3, GOAL_Anim, 'Wait2S3', 3, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_02Ric', 2, , , 0, false);
    Goal_Set(3, GOAL_Anim, '666', 8, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_03Est', 3, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'ConvStNmTA2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    ResetGoals(2, 'WaitS2');
    ResetGoals(3, 'WaitS3');
    ResetGoals(3, 'Wait2S3');
    End();
LockerRoomConvSecondVarant:
    Log("P_01_Panama_LockerRoom****************************(Label)********LockerRoomConvSecondVarant");
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'LockerSol1Patrol');
    Goal_Default(3, GOAL_Patrol, '666', 1, , , , 'LockerRoomSmalPatrol');
    Goal_Set(2, GOAL_Anim, 'WaitS2', 2, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    Goal_Set(3, GOAL_Anim, 'WaitS3', 2, , 'EEliteForceBackUp01', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 9, , 'EEliteForceBackUp02', , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_06Ari', 1, , , 0, false);
    Goal_Set(3, GOAL_Anim, 'Wait2S3', 3, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_07Est', 3, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_08Ari', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_09Ric', 2, , , 0, false);
    EndConversation(true);
    ResetGoals(2, 'WaitS2');
    ResetGoals(3, 'WaitS3');
    ResetGoals(3, 'Wait2S3');
    End();
LockerRoomConvThirdVarant:
    Log("P_01_Panama_LockerRoom****************************(Label)********LockerRoomConvThirdVarant");
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'LockerSol1Patrol');
    Goal_Default(3, GOAL_Patrol, '666', 1, , , , 'LockerRoomSmalPatrol');
    Goal_Set(2, GOAL_Anim, 'WaitS2', 2, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1, , , false);
    Goal_Set(3, GOAL_Anim, 'WaitS3', 2, , 'EEliteForceBackUp01', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'TalkSiLtFd0', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(1, GOAL_Anim, '666', 9, , 'EEliteForceBackUp02', , , 'TalkSiNmFd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_10Ari', 1, , , 0, false);
    Goal_Set(3, GOAL_Anim, 'Wait2S3', 3, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_11Est', 3, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_12Ric', 2, , , 0, false);
    Goal_Set(3, GOAL_Anim, 'Wait2S3', 3, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_050_13Est', 3, , , 0, false);
    EndConversation(true);
    ResetGoals(2, 'WaitS2');
    ResetGoals(3, 'WaitS3');
    ResetGoals(3, 'Wait2S3');
    End();
DoNothing:
    Log("P_01_Panama_LockerRoom****************************(Label)********DoNothing");
    End();
PEDEnd:
    End();
}

