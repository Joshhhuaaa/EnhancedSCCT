//=============================================================================
// P_01_Panama_ThirdFloorSecurity
//=============================================================================
class P_01_Panama_ThirdFloorSecurity extends EPattern;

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
        if (P.name == 'EPanamianSoldier0')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier1')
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
StartThirdFloorPatrol:
    Log("P_01_Panama_ThirdFloorSecurity******************************(Label)*****StartThirdFloorPatrol");
    SendUnrealEvent('ThirdFloorSecurityConvVol2');
    SendUnrealEvent('ThirdFloorSecurityConvVol1');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'SecurityCheckPointPatrol');
    End();
StartThirdFloorSecurityConversation:
    Log("P_01_Panama_ThirdFloorSecurity******************************(Label)*****StartThirdFloorSecurityConversation");
    CheckVariables(V01_Panama(Level.VarObject).AlarmBaseAlert, PEDOT_Equal, 1, 'DoNothing');
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    JumpRandom('FirstEndOfPatrol', 0.33, 'SecondEndOfPatrol', 0.67, 'ThirdEndOfPatrol', 1.00, , , ,);
FirstEndOfPatrol:
    Log("P_01_Panama_ThirdFloorSecurity******************************(Label)*****FirstEndOfPatrol");
    Goal_Set(1, GOAL_Wait, 'WaitTalkS1', 2, Vect(0.000000, 0.000000, 0.000000), 'EEliteForceCheckPoint02', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'WaitTalkS2', 1, Vect(0.000000, 0.000000, 0.000000), 'EEliteForceCheckPoint01', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_01Man', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_02Dev', 2, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_03Man', 1, , , 0, false);
    EndConversation(false);
    Sleep(2);
    ResetGoals(1, 'WaitTalkS1');
    ResetGoals(2, 'WaitTalkS2');
    Goal_Set(1, GOAL_MoveTo, '666', 2, Vect(5006.422363, -8752.597656, 1437.000000), , 'GoBackPatrolThirdFloorPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    End();
SecondEndOfPatrol:
    Log("P_01_Panama_ThirdFloorSecurity******************************(Label)*****SecondEndOfPatrol");
    Goal_Set(1, GOAL_Wait, 'WaitTalk2', 2, Vect(0.000000, 0.000000, 0.000000), 'EEliteForceCheckPoint02', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'WaitTalkS2', 1, Vect(0.000000, 0.000000, 0.000000), 'EEliteForceCheckPoint01', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_04Man', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_05Dev', 2, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_06Man', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_07Dev', 2, , , 0, false);
    EndConversation(false);
    Sleep(2);
    ResetGoals(1, 'WaitTalk2');
    ResetGoals(2, 'WaitTalkS2');
    Goal_Set(1, GOAL_MoveTo, '666', 2, Vect(5006.422363, -8752.597656, 1437.000000), , 'GoBackPatrolThirdFloorPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    End();
ThirdEndOfPatrol:
    Log("P_01_Panama_ThirdFloorSecurity******************************(Label)*****ThirdEndOfPatrol");
    Goal_Set(1, GOAL_Wait, 'WaitTalk3', 2, Vect(0.000000, 0.000000, 0.000000), 'EEliteForceCheckPoint02', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'WaitTalkS2', 1, Vect(0.000000, 0.000000, 0.000000), 'EEliteForceCheckPoint01', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_08Man', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_09Dev', 2, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_10Man', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_11Dev', 2, , , 0, false);
    EndConversation(false);
    Sleep(2);
    ResetGoals(1, 'WaitTalk3');
    ResetGoals(2, 'WaitTalkS2');
    Goal_Set(1, GOAL_MoveTo, '666', 2, Vect(5006.422363, -8752.597656, 1437.000000), , 'GoBackPatrolThirdFloorPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    End();
FourthEndOfPatrol:
    Log("P_01_Panama_ThirdFloorSecurity******************************(Label)*****FourthEndOfPatrol");
    Goal_Set(1, GOAL_Wait, 'WaitTalk4', 2, Vect(0.000000, 0.000000, 0.000000), 'EEliteForceCheckPoint02', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, 'WaitTalkS2', 1, Vect(0.000000, 0.000000, 0.000000), 'EEliteForceCheckPoint01', , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_12Man', 1, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_13Dev', 2, , , 0, false);
    Talk(Sound'SCX_Voice_51Panama.Play_CNV_51_040_14Man', 1, , , 0, false);
    EndConversation(false);
    Sleep(2);
    ResetGoals(1, 'WaitTalk4');
    ResetGoals(2, 'WaitTalkS2');
    Goal_Set(1, GOAL_MoveTo, '666', 2, Vect(5006.422363, -8752.597656, 1437.000000), , 'GoBackPatrolThirdFloorPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    End();
DoNothing:
    Log("P_01_Panama_ThirdFloorSecurity******************************(Label)*****DoNothing");
    End();
PEDEnd:
    End();
}

