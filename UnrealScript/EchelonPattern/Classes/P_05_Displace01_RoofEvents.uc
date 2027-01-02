//=============================================================================
// P_05_Displace01_RoofEvents
//=============================================================================
class P_05_Displace01_RoofEvents extends EPattern;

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
        if (P.name == 'EDisplaceSoldier5')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceTechnician4')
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
    Log("This pattern manages the convo on the roof");
RoofSoldierToTechnician:
    Log("The soldier approaches the technician, tells him to hurry up his work on the vent system, it's cold and then proceeds to patrol.");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Anim, 'Hey', 2, , 'EPawnRoofTechRolf', , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitHey', 2, , 'EPawnRoofSoldierWalter', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_000_01:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_000_01Wal', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitWhile', 3, , 'EPawnRoofTechRolf', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'While', 3, , 'EPawnRoofSoldierWalter', , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_000_02:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_000_02Rol', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Marco', 4, , 'EPawnRoofTechRolf', , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitMarco', 4, , 'EPawnRoofSoldierWalter', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_000_03:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_000_03Wal', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'WaitWho', 5, , 'EPawnRoofTechRolf', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'Who', 6, , 'EPawnRoofSoldierWalter', , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WhoB', 5, , 'EPawnRoofSoldierWalter', , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_000_04:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_000_04Rol', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Tell', 6, , 'EPawnRoofTechRolf', , , 'TalkStNmFd2_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitTell', 7, , 'EPawnRoofSoldierWalter', , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_000_05:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_000_05Wal', 1, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Tell', 7, , 'EPawnRoofTechRolf', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitHa', 9, , 'EPawnRoofSoldierWalter', , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.4, , , true);
    Goal_Set(2, GOAL_Anim, 'WaitHaB', 8, , 'EPawnRoofSoldierWalter', , , 'TalkStNmFd1List02', false, , , , , false, true, , false, , , , None, 0, , 0.4, , , true);
CNV_05_000_06:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_000_06Rol', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, 'Boy', 8, , 'EPawnRoofTechRolf', , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.4, , , true);
CNV_05_000_07:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_000_07Wal', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, 'WaitHa', 9, , 'EPawnRoofSoldierWalter', , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.4, , , true);
CNV_05_000_08:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_000_08Rol', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'RoofPerimiterDefaultSoldier');
    SendPatternEvent('RoofTech', 'InventoryCheck');
    End();
PEDEnd:
    End();
}

