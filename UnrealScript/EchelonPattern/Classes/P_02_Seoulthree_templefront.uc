//=============================================================================
// P_02_Seoulthree_templefront
//=============================================================================
class P_02_Seoulthree_templefront extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_52Seoul3.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int light_flash;
var int look_tanky;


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

    strOutput = strOutput @ "light_flash =" @ light_flash $ "LINE_BREAK";
    strOutput = strOutput @ "look_tanky =" @ look_tanky $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier12')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier11')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    light_flash = 0;
    look_tanky = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
tank_conv:
    Log("When we get in the tank compound, the guards near the tank are trying to fix something while having a conversation.");
    Goal_Default(2, GOAL_Patrol, '200', 1, , , , 'tfs_tank_maintenance');
    Goal_Set(2, GOAL_Wait, '201', 2, Vect(3341.770752, 5350.535645, -898.000000), 'tanklook', 'tank_fix', , 'FixxStNmDi0', , 90, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, '101', 2, Vect(0.000000, 0.000000, 0.000000), 'tank_mecano', , , , , 90, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_MoveTo, '99', 9, Vect(3486.135498, 5460.825684, -902.000000), , 'tank_helper', , , , , MOVE_NotSpecified, , , , , , , , , 0.790000, , , , , true);
    WaitForGoal(GOAL_MoveTo, 1, 'failedmovement', '99');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(2, GOAL_Anim, '202', 3, , 'Chul', , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '102', 3, , 'tank_mecano', , , 'TalkStNmFd2_TkCm04', false, , , , , false, true, , false, , , , None, 3, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_020_01Shi', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, '203', 4, , 'Chul', , , 'TalkStNmFd1List01', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '103', 4, , 'tank_mecano', , , 'TalkStNmFd2_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_020_02Zhu', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '204', 5, , 'Chul', , , 'TalkStNmFd1_TkCm03', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '104', 5, , 'tank_mecano', , , 'TalkStNmFd2List01', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_020_03Shi', 2, , , 0, false);
    Goal_Set(2, GOAL_Anim, '205', 6, , 'Chul', , , 'TalkStNmFd1List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '105', 6, , 'tank_mecano', , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_020_04Zhu', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '206', 7, , 'Chul', , , 'TalkStNmFd1_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '106', 7, , 'tank_mecano', , , 'TalkStNmFd2List04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_020_05Shi', 2, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    End();
failedmovement:
    Log("when Chul fails the movement, we cancel the conversation");
    End();
grab_different:
    Log("The character uses the flashlight to look at the tank");
    JumpRandom('randomcheck', 0.50, 'no_grab', 1.00, , , , , ,);
randomcheck:
    Log("");
    CheckVariables(light_flash, PEDOT_Equal, 1, 'no_grab');
    ChangeVariableValue(light_flash, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Anim, '210', 9, , 'tanklook', , , 'FixxCrTkTb0', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '211', 8, , 'tanklook', 'flight', , 'FixxCrFlTk0', false, , , , , false, false, , true, , , , None, 1, 'Tag_Flashlight_NPC', 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '212', 7, , 'tanklook', 'flight', , 'FixxCrFlCy0', false, , , , , false, false, , true, , , , None, 1, 'Tag_Flashlight_NPC', 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '213', 6, , 'tanklook', 'flight', , 'FixxCrFlTk0', false, , , , , true, false, , true, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '214', 5, , 'tanklook', , , 'FixxCrTkTb0', false, , , , , true, false, , false, , , , None, 1, , 0.2, , , false);
    End();
no_grab:
    Log("When the NPC doesn't grab a flash light, he continues his patrol");
    ChangeVariableValue(light_flash, 0, PEDVMT_SetTo);
    End();
tank_look:
    Log("The NPC looks at the tank and mumbles...");
    JumpRandom('rdmcheck', 0.50, 'no_loo_tank', 1.00, , , , , ,);
rdmcheck:
    Log("");
    CheckVariables(look_tanky, PEDOT_Equal, 1, 'no_loo_tank');
    ChangeVariableValue(look_tanky, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_Anim, '220', 9, , 'tanklook', , , 'FixxStTrCr0', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '221', 8, , 'tanklook', , , 'FixxCrNmSh0', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '222', 7, , 'tanklook', , , 'FixxStTrCr0', false, , , , , true, false, , false, , , , None, 1, , 0.2, , , false);
    End();
no_loo_tank:
    Log("The npc doesn't look at the tank");
    ChangeVariableValue(look_tanky, 0, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

