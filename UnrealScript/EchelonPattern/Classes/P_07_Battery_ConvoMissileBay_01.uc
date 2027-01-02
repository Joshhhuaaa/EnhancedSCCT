//=============================================================================
// P_07_Battery_ConvoMissileBay_01
//=============================================================================
class P_07_Battery_ConvoMissileBay_01 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_KoreanExperienced.uax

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
        if (P.name == 'ENorthKoreanSoldier7')
            Members[1] = P.controller;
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
ActivateControlPatrol:
    SendPatternEvent('GPlayMissileCtrl', 'InventoryCheck');
InventoryCheck:
    JumpRandom('MoveToPointA', 0.50, 'MoveToPointB', 1.00, , , , , ,);
MoveToPointA:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(-834.488831, -8774.107422, -366.000000), 'MissileHead', 'PointA_MissileBay', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 1, , 'MissileHead', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
    End();
MoveToPointB:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmRst', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(-754.899475, -8643.526367, -366.000000), 'MissileTail', 'PointB_MissileBay', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 1, , 'MissileTail', , , 'InvStNmRst', false, , , , , true, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
    End();
    Log("DECIDING FACTOR");
ThinkStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    JumpRandom('InventoryCheck', 0.40, 'Stay', 1.00, , , , , ,);
Stay:
    JumpRandom('StandToCrouch', 1.00, , , , , , , ,);
    End();
    Log("CROUCH ANIMATIONS");
StandToCrouch:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvStNmCr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
ThinkCrouch:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    JumpRandom('CrouchScan', 0.20, 'WriteCrouch', 0.40, 'ThinkCrouch', 0.55, 'CrouchToStand', 0.75, 'SpeakAndWrite', 1.00);
CrouchScan:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmTh0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkCrouch');
WriteCrouch:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmWr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkCrouch');
CrouchToStand:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'InvCrNmSt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
    Jump('ThinkStand');
    Log("SAME ANIMATIONS WITH SPEECH");
SpeakAndWrite:
    JumpRandom('FirstTechnoBable', 0.30, 'SecondTechnoBable', 0.60, 'ThirdTechnoBable', 0.90, 'BoredBable', 1.00, ,);
FirstTechnoBable:
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'InvCrNmTh0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_020_01Jhi', 1, , , 0, false);
    EndConversation(false);
    Jump('ThinkCrouch');
SecondTechnoBable:
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'InvCrNmTh0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_020_02Jhi', 1, , , 0, false);
    EndConversation(false);
    Jump('ThinkCrouch');
ThirdTechnoBable:
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'InvCrNmTh0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_020_03Jhi', 1, , , 0, false);
    EndConversation(false);
    Jump('ThinkCrouch');
BoredBable:
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'InvCrNmTh0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_KoreanExperienced.Play_random_EXK_SRA_Npc_Bor_S', 1, , , 0, false);
    EndConversation(false);
    Jump('ThinkCrouch');
    End();
    Log("JUMP TO RED ALERT");
JumpToRedAlert:
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'MissileBay_03_PA');
    End();
EndThisPattern:
    End();
PEDEnd:
    End();
}

