//=============================================================================
// P_04_Penthouse_Conversation_Alley
//=============================================================================
class P_04_Penthouse_Conversation_Alley extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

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
                EventJump('David_Is_Out');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('David_Is_Out');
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
        if (P.name == 'EUSNationalGuardSoldier1')
            Members[1] = P.controller;
        if (P.name == 'EUSNationalGuardSoldier2')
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
    Log("This pattern deals with the conversation between two National guards in the alley");
Dial_alley:
    Log("******************************** dialog in the alley is launched ***********************");
    SendUnrealEvent('EVolume_Dial_Alley', 'deactivate');
    Sleep(2 + FRand() * (6 - 2));
    CheckNPCState(1, 'End', NPCState_Dead);
    CheckNPCState(2, 'End', NPCState_Dead);
    Goal_Set(2, GOAL_MoveTo, '1', 1, Vect(11021.039063, 196.681381, -73.000000), 'David', 'conversation_with_leon', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, 'End', '1');
    Goal_Set(2, GOAL_Wait, '666', 2, Vect(11021.039063, 196.681381, -73.000000), , 'conversation_with_leon', , , , 20, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(1, GOAL_Wait, '666', 2, Vect(10954.442383, 33.643784, -74.000000), , 'dial_david', , , , 20, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'Question', 3, , , , , 'TalkStNmFd2List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_000_01Pau', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'OKFirst', 4, , , , , 'TalkStNmFd1_TkCm01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'OK', 3, , , , , 'TalkStNmFd1_TkEg04', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_000_02Dav', 1, , , 0, false);
    Log("");
    Goal_Set(2, GOAL_Anim, 'GiveOrders', 6, , , , , 'TalkStNmFd2_TkEg02', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_000_03Pau', 2, , , 0, false);
    Log("");
    Goal_Set(1, GOAL_Anim, 'SoundsGood', 5, , , , , 'TalkStNmFd1_TkYe', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_000_04Dav', 1, , , 0, false);
    Log("");
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    SendPatternEvent('Anim_NG_Wait', 'Anim_David');
    End();
David_Is_Out:
    Log("***************** Davis has been knocked out or is dead ********************");
    ChangeNavigationMesh(2, 'NavMeshActor_Streets', ,);
    Jump('Dial_alley');
    End();
Check_David:
    Log("********************* Post attack behavior for Paul : check David's state to determine the right sub ***************************");
    CheckNPCState(1, 'No_sub', NPCState_Dead);
    CheckNPCState(1, 'No_sub', NPCState_Unconscious);
sub_3:
    ChangeNavigationMesh(2, 'NavMeshActor_Streets', 'street_3',);
    End();
No_sub:
    ChangeNavigationMesh(2, 'NavMeshActor_Streets', ,);
End:
    End();
PEDEnd:
    End();
}

