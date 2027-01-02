//=============================================================================
// P_01_Panama_Outside
//=============================================================================
class P_01_Panama_Outside extends EPattern;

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
        if (P.name == 'EPanamianSoldier23')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier12')
            Members[2] = P.controller;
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
StartOutSideConversation:
    Log("P_01_Panama_Outside*****************************(Label)*******StartOutSideConversation");
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'GardenPatrol2');
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'WetIStNmSp1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 8, , , , , 'WetOStNmRn2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_MoveTo, 'TalkPoint', 7, Vect(644.770996, -6782.997070, 10.000000), , 'OutSideTalkPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, 'StartOutSideConversation', 'TalkPoint');
    Goal_Set(1, GOAL_Anim, 'WaitS1', 2, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_01Ama', 1, , , 0, false);
    JumpRandom('OutSideConversatioFirstVariant', 0.34, 'OutSideConversatioSecondVariant', 0.67, 'OutSideConversatioThirdVariant', 1.00, , , ,);
OutSideConversatioFirstVariant:
    Log("P_01_Panama_Outside*****************************(Label)*******OutSideConversatioFirstVariant");
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 9, , 'EEliteForceOutside02', , , 'ConvStNmTB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_02Cir', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'TalkStNmFd2Talk02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_03Ama', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_04Cir', 2, , , 0, false);
    EndConversation(true);
    ResetGoals(1, 'WaitS1');
    End();
OutSideConversatioSecondVariant:
    Log("P_01_Panama_Outside*****************************(Label)*******OutSideConversatioSecondVariant");
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'ConvStNmTB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_05Cir', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'ConvStNmTA2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_06Ama', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'TalkStNmFd2_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_07Cir', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'TalkStNmFd2Talk02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_08Ama', 1, , , 0, false);
    EndConversation(true);
    ResetGoals(1, 'WaitS1');
    End();
OutSideConversatioThirdVariant:
    Log("P_01_Panama_Outside*****************************(Label)*******OutSideConversatioTheirdVariant");
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 1.0, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_09Cir', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'TalkStNmFd2Talk02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_10Ama', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '666', 9, , , , , 'ConvStNmTB2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_000_11Cir', 2, , , 0, false);
    EndConversation(true);
    ResetGoals(1, 'WaitS1');
    End();
WaitAfterTalk:
    Log("P_01_Panama_Outside*****************************(Label)*******WaitAfterTalk");
    End();
PEDEnd:
    End();
}

