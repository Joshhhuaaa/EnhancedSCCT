//=============================================================================
// P_05_Displace01_VIPLaserMic
//=============================================================================
class P_05_Displace01_VIPLaserMic extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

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
        if (P.name == 'EDisplaceExecutive2')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier4')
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
    Log("This pattern manages the laser mic sequence on the VIP floor.");
LaserMicedConvo:
    Log("The player laser mike's the conversation between 2 employees in the smokers lounge");
    CheckAlertLevel(3, 'BaseAlert');
    BeginConversation(TR_CONVERSATION, 2, , , , , true, 75, 'SamIsNearby', 'LaserMicJump', 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, 'Sorry', 4, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'SorryB', 3, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'SorryC', 2, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitSorry', 2, , 'EPawnVIPExecutiveSmokeLoungeKarol', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_040_01:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_040_01Kar', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, 'Zherkezhi', 3, , 'EPawnVIPExecutiveSmokeLoungeKarol', , , 'TalkStNmFd2_TkCm02', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_040_02:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_040_02Ger', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Well', 6, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WellB', 5, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WaitSorry', 4, , 'EPawnVIPExecutiveSmokeLoungeKarol', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_040_03:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_040_03Kar', 1, , , 100, false);
    Goal_Set(1, GOAL_Anim, 'WaitWho', 8, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WaitWhoB', 7, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Who', 6, , 'EPawnVIPExecutiveSmokeLoungeKarol', , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WhoB', 5, , 'EPawnVIPExecutiveSmokeLoungeKarol', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_040_04:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_040_04Ger', 2, , , 0, false);
CNV_05_040_05:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_040_05Kar', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitOkay', 9, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WhoB', 7, , 'EPawnVIPExecutiveSmokeLoungeKarol', , , 'TalkStNmFd2_TkCm03', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_040_06:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_040_06Ger', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Anim, 'Well', 3, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WellB', 2, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WhoB', 2, , 'EPawnVIPExecutiveSmokeLoungeKarol', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_040_07:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_040_07Kar', 1, , , 0, false);
CNV_05_040_08:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_040_08Ger', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Good', 5, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1_TkCm02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'GoodB', 4, , 'EPawnVIPSoldierSmokeLoungeGerald', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WhoB', 3, , 'EPawnVIPExecutiveSmokeLoungeKarol', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_040_09:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_040_09Kar', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, 'WhoB', 4, , 'EPawnVIPExecutiveSmokeLoungeKarol', , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
CNV_05_040_10:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_040_10Ger', 2, , , 0, false);
    EndConversation(true);
LaserMicJump:
    ResetGoals(1, '');
    ResetGoals(2, '');
    Log("Default behavior is added");
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-3109.215576, -2759.627197, 16.000000), , 'VIPChairGerald', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
KarolRead:
    Goal_Set(1, GOAL_Wait, 'MachineWait', 9, Vect(-2747.305420, -3740.422607, 10.000000), , 'VIPLoungeReadPoint', , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'MachineWait');
    Goal_Set(1, GOAL_Anim, 'Think', 7, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Think');
    Goal_Default(1, GOAL_Wait, 'MachineWait', 1, Vect(-2747.305420, -3740.422607, 10.000000), , 'VIPLoungeReadPoint', , 'MappStNrNt0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
BaseAlert:
    End();
SamIsNearby:
    Log("TEMP: This launches if Sam was within range of the convo that IDs Milan. Will be replaced when laser micing works");
    ResetGoals(1, '');
    ResetGoals(2, '');
    SendPatternEvent('Obj', 'MilanSecondaryRemove');
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-2676.000000, -3367.999512, 16.000000), , 'VIPLoungeChair', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Wait, 'MachineWait', 9, Vect(-2747.305420, -3740.422607, 10.000000), , 'VIPLoungeReadPoint', , , , 2, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'MachineWait');
    Goal_Set(1, GOAL_Anim, 'Think', 7, , , , , 'MappStNrBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Wait, 1, , 'Think');
    Goal_Default(1, GOAL_Wait, 'MachineWait', 1, Vect(-2747.305420, -3740.422607, 10.000000), , 'VIPLoungeReadPoint', , 'MappStNrNt0', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
PEDEnd:
    End();
}

