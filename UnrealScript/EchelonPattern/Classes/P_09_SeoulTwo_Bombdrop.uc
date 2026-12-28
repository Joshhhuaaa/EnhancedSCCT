//=============================================================================
// P_09_SeoulTwo_Bombdrop
//=============================================================================
class P_09_SeoulTwo_Bombdrop extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int drop_played;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[3])
                EventJump('SK_Alley_Advance');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "drop_played =" @ drop_played $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier6')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier5')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier7')
            Members[3] = P.controller;
        if (P.name == 'ESouthKoreanSoldier0')
            Members[4] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    drop_played = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("this handles all events in and out of the resteraunt");
start_patrol:
    Log("this starts the bomb scene");
    CheckNPCState(2, 'TheEndObjectives', NPCState_InAttack);
    CheckNPCState(2, 'TheEndObjectives', NPCState_InSearch);
    CheckNPCState(1, 'TheEndObjectives', NPCState_InSearch);
    CheckNPCState(1, 'TheEndObjectives', NPCState_InAttack);
    Log("made it through npcstate check");
    SendUnrealEvent('NKtech_Chung', 'NoHearing');
    SendUnrealEvent('SKSol_Jin', 'NoHearing');
    SendUnrealEvent('SKSol_Jin', 'EyesClosed');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'RESTERAUNT');
    Goal_Default(2, GOAL_Wait, 'shingwait', 2, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_StandWalkSlow, , MOVE_StandWalkSlow, 0.4);
Speak:
    Log("this begins the bomb conversation");
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_01Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_02Shi', 2, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_03Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_04Shi', 2, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_05Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_06Shi', 2, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_07Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_08Shi', 2, , , 0, false);
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Wait, 'shingwaittwo', 1, Vect(-2047.190308, -97.992065, 716.000000), 'bomb_focus', 'shingpoint', , , , , MOVE_StandWalkSlow, , MOVE_StandWalkSlow, 0.2);
    Sleep(4);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_09Jun', 1, , , 0, false);
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, 'b', 8, , 'bomb_focus', , , 'FixxCrNmSh0', false, , , , , false, true, , false, , , , None, 1, , 0.7, , , false);
    Goal_Set(2, GOAL_Anim, 'c', 7, , 'bomb_focus', , , 'FixxCrNmBB0', false, , , , , false, true, , false, , , , None, 4, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'd', 6, , 'bomb_focus', , , 'FixxCrNmDi0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'e', 5, , 'bomb_focus', , , 'FixxCrNmCC0', false, , , , , false, true, , false, , , , None, 20, , 0.2, , , false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_10Shi', 2, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_11Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_12Shi', 2, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_13Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_14Shi', 2, , , 0, false);
    Talk(Sound'SCX_Voice_09Seoul2.Play_CNV_09_010_15Jun', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(2, '');
    Goal_Default(2, GOAL_Patrol, 'ShingPatrol', 6, , , , 'work_on_bomb');
    End();
Shing_Postsearch:
    Log("sends shing back to laptop in post search");
    Goal_Default(1, GOAL_Wait, 'shing_post', 1, Vect(-2136.996582, 908.359619, 722.000000), 'pc_focus', 'skgoal', , 'KbrdStNmFd2', , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
Kitchen_Wait:
    Log("sends nk into kitchen");
    Goal_Default(1, GOAL_Wait, 'marsha', 1, Vect(-2263.000000, 1170.000000, 729.000000), , 'marsha', , , , , MOVE_StandWalk, , MOVE_NotSpecified, 0.2);
    End();
SetEnemy:
    Log("sets enemies in resteraunt");
    SetEnemy(4, 'NKSol_Jung');
    SetEnemy(4, 'NKSol_Shing');
    SetEnemy(2, 'SKSol_Jin');
    SetEnemy(1, 'SKSol_Jin');
    End();
TheEndObjectives:
    Log("where patterns are sent to end");
    End();
PEDEnd:
    End();
}

