//=============================================================================
// P_02_Seoulthree_backalleyconv
//=============================================================================
class P_02_Seoulthree_backalleyconv extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_52Seoul3.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int check_officer;
var int killbob;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('dead_officer');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('dead_officer');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "check_officer =" @ check_officer $ "LINE_BREAK";
    strOutput = strOutput @ "killbob =" @ killbob $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanColonel0')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier7')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier1')
            Members[3] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    check_officer = 0;
    killbob = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
backalley_conv:
    Log("When we get in the back alley, the NPCs have a conversation, the officer reprimanding the other guard.");
    Sleep(5);
    Goal_Default(1, GOAL_Wait, '100', 1, Vect(6215.085449, 3914.392334, -372.000000), , 'guard_officer_aft_conv', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(3, GOAL_Wait, '600', 1, Vect(6118.625488, 4006.621338, -372.000000), , 'afterconvgaurd', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 3, , , , true, false);
    Goal_Set(1, GOAL_Wait, '001', 1, Vect(6050.035156, 3869.299072, -372.000000), , 'conv_point_officer', , 'CNV52_010_NKColSunListen02', , 90, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '005', 1, Vect(6232.000000, 4088.000000, -372.000000), , 'conv_point_talker_PA_PS_watcher', , 'CNV52_010_NKSolBoListen', , 90, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '006', 1, Vect(5967.441406, 4038.990234, -372.000000), 'back_talker', 'conv_point_watcher', , 'CNV52_010_NKSolDongListen01', , 90, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(1, GOAL_Anim, '110', 8, , , , , 'CNV52_010_NKColSunBg', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '111', 7, , , , , 'CNV52_010_NKColSunTalk02', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_01Sun', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '210', 8, , , , , 'CNV52_010_NKSolBoBg', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '211', 7, , , , , 'CNV52_010_NKSolBoTalk', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_02Bo', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '113', 6, , , , , 'CNV52_010_NKColSunTalk02', false, , , , , false, true, , false, , , , None, 3, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_03Sun', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '212', 6, , , , , 'CNV52_010_NKSolBoTalk', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_04Bo', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '114', 5, , , , , 'CNV52_010_NKColSunTalk02', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_05Sun', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '213', 5, , , , , 'CNV52_010_NKSolBoTalk', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_06Bo', 2, , , 0, false);
    Goal_Set(1, GOAL_Anim, '115', 4, , , , , 'CNV52_010_NKColSunTalk02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_07Sun', 1, , , 0, false);
killthebastard:
    Log("Just in case the players are not stealth, the NPC will get killed anyway");
    Goal_Set(1, GOAL_Anim, '0', 9, , , , , 'CNV52_010_NKColSunShot', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(2.2);
    KillNPC('back_talker', 'backofficer');
    WaitForGoal(GOAL_Anim, 1, , '0');
    CheckVariables(killbob, PEDOT_Equal, 1, 'endkill');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_MoveTo, '666', 9, Vect(6124.000000, 3976.000000, -361.000000), 'back_watcher', 'newconvpoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , true);
    Goal_Set(1, GOAL_Wait, '1111', 2, Vect(0.000000, 0.000000, 0.000000), 'back_watcher', , , 'CNV52_010_NKColSunListen02', , 100, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '6666', 2, Vect(0.000000, 0.000000, 0.000000), 'backofficer', , , , , 100, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Anim, '109', 8, , 'back_watcher', , , 'CNV52_010_NKColSunTalk02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_08Sun', 1, , , 0, false);
    Goal_Set(3, GOAL_Anim, '310', 8, , 'backofficer', , , 'CNV52_010_NKSolDongBg', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, '311', 7, , 'backofficer', , , 'CNV52_010_NKSolDongTalk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_09Don', 3, , , 0, false);
    Goal_Set(1, GOAL_Anim, '116', 7, , 'back_watcher', , , 'CNV52_010_NKColSunTalk02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_10Sun', 1, , , 0, false);
    Goal_Set(3, GOAL_Anim, '312', 6, , 'backofficer', , , 'CNV52_010_NKSolDongTalk02', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_11Don', 3, , , 0, false);
    Goal_Set(1, GOAL_Anim, '117', 6, , 'back_watcher', , , 'CNV52_010_NKColSunTalk02', false, , , , , false, true, , false, , , , None, 2, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_12Sun', 1, , , 0, false);
    Goal_Set(3, GOAL_Anim, '313', 5, , 'backofficer', , , 'CNV52_010_NKSolDongTalk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_52Seoul3.Play_CNV_52_010_13Don', 3, , , 0, false);
    Goal_Set(3, GOAL_Anim, '314', 9, , , , , 'CNV52_010_NKSolDongEd', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '118', 9, , 'back_watcher', , , 'CNV52_010_NKColSunEd', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(3, '');
    End();
dead_officer:
    Log("We check if we killed the officer after or before the interrogation");
    ChangeVariableValue(V02_seoulthree(Level.VarObject).dead_officer, 1, PEDVMT_SetTo);
    CheckVariables(check_officer, PEDOT_Equal, 1, 'uselesss');
    ChangeVariableValue(check_officer, 1, PEDVMT_SetTo);
    CheckVariables(V02_seoulthree(Level.VarObject).interro_officer, PEDOT_Equal, 1, 'dead_useless');
    SendPatternEvent('LambertComms', 'backalley_dead_officer');
    End();
dead_useless:
    Log("When we kill the officer after interrogating him.");
    SendPatternEvent('LambertComms', 'backalley_officer_alive');
    End();
uselesss:
    Log("When we already know the officer is dead or unconscious");
    End();
convers_broke:
    Log("When the conversation is broken.");
    EndConversation(false);
    End();
killthebast:
    Log("They kill the NPC all the time");
    ChangeVariableValue(killbob, 1, PEDVMT_SetTo);
    Jump('killthebastard');
    End();
endkill:
    Log("when the npc got killed because the players were not stealth");
    End();
PEDEnd:
    End();
}

