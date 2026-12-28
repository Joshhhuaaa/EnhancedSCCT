//=============================================================================
// P_04_Penthouse_Conversation_Tech
//=============================================================================
class P_04_Penthouse_Conversation_Tech extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_OrganicInexperience.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int guard_disturbed;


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

    strOutput = strOutput @ "guard_disturbed =" @ guard_disturbed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier1')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier2')
            Members[2] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EDisplaceSoldier3')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    guard_disturbed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with a conversation between 2 displace men : A Displace guard bugs a tech about the elevator ");
Dial_Tech:
    Log("*********************** the argue beginns ******************");
    Log("**************** le garde a cote des plans est endormi ********************");
    SendUnrealEvent('garde_plans', 'GoToSleep');
	SoundActors[0].PlaySound(Sound'SCX_Barks_OrganicInexperience.Play_random_INU_Org_Sno', SLOT_SFX);
    Sleep(10 + FRand() * (15 - 10));
    CheckVariables(guard_disturbed, PEDOT_Equal, 1, 'End');
    CheckNPCState(1, 'Repairing', NPCState_Dead);
    CheckNPCState(1, 'Repairing', NPCState_Unconscious);
    Goal_Set(1, GOAL_MoveTo, '1', 1, Vect(4947.670898, 231.246094, 4382.000000), 'Rolf', 'Dial_AscPTH', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '1');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(4947.670898, 231.246094, 4382.000000), 'Rolf', 'Dial_AscPTH', , , , 10000, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_MoveTo, '2', 1, Vect(5000.000000, 326.000000, 4372.000000), 'Rolf', 'EInfoPoint_DialRolph', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , '2');
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(5000.000000, 326.000000, 4372.000000), 'Rolf', 'EInfoPoint_DialRolph', , 'waitStNmFd2', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Log("");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(4947.670898, 231.246094, 4382.000000), 'Rolf', 'Dial_AscPTH', , , , 10000, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Log("");
    Goal_Set(1, GOAL_Anim, '666', 1, , 'Rolf', , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 1, , 'Gerald', , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_050_01Ger', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '666', 3, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 2, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_050_02Rol', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '666', 3, , , , , 'TalkStNmFd2_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 2, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_050_03Ger', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '666', 4, , , , , 'TalkStNmFd1_TkEg01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 3, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_050_04Rol', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '666', 4, , , , , 'TalkStNmFd201', false, , , , , false, true, , false, , , , None, 0, , 0.5, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_050_05Ger', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_050_06Rol', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '666', 6, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 0.5, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_050_07Ger', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '666', 5, , , , , 'TalkStNmFd1_TkEg03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 4, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_050_08Rol', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, '666', 9, , , , , 'TalkStNmFd2_TkNo', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, '666', 7, , , , , 'waitStNmFd2', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_050_09Ger', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 5, , , , , 'WaitStNmFd1', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_050_10Rol', 2, , , 0, false);
    Log("");
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
Repairing:
    Sleep(20 + FRand() * (30 - 20));
    CheckNPCState(2, 'End', NPCState_Dead);
    CheckNPCState(2, 'End', NPCState_Unconscious);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).elevator_repaired, 1, PEDVMT_SetTo);
    Log("********************* Elevator has been repaired ***************");
ascenseur2:
    Log("elevator2 activation (in the penthouse)");
    SendUnrealEvent('portes2');
    SendUnrealEvent('Event1', 'Interaction_Activate');
    SendUnrealEvent('Event2', 'Interaction_Activate');
    SendUnrealEvent('Event3', 'Interaction_Activate');
    SendUnrealEvent('Event4', 'Interaction_Activate');
    Goal_Set(2, GOAL_MoveTo, 'GoToLean', 1, Vect(0.000000, 0.000000, 0.000000), , 'Rob_Rest', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_PlaceWallMine, 2, , 'GoToLean');
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(4811.000000, -285.000000, 4362.000000), 'Rob_focus', 'Rob_Rest', , 'LeanStNmAA1', , 0, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Disturbed:
    Log("******************** Rolf or/and gerald have been disturbed  *****************************");
    ChangeVariableValue(guard_disturbed, 1, PEDVMT_SetTo);
Rolf_PostSearch:
    Log("");
    Goal_Set(2, GOAL_MoveTo, 'First_check', 1, Vect(5012.356934, -229.622879, 4377.000000), , 'Rolf_Check1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , 'First_check');
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(5012.356934, -229.622879, 4377.000000), , 'Rolf_Check1', , , , 4, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_MoveTo, 'second_check', 1, Vect(4291.367676, 393.437134, 4373.000000), , 'rolf_check2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , 'Second_check');
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(4291.367676, 393.437134, 4373.000000), , 'rolf_check2', , , , 4, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
End:
    End();
PEDEnd:
    End();
}

