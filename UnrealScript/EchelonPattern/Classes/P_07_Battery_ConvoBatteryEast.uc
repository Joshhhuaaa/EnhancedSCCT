//=============================================================================
// P_07_Battery_ConvoBatteryEast
//=============================================================================
class P_07_Battery_ConvoBatteryEast extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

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
        if (P.name == 'ENorthKoreanSoldier11')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier10')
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
ConvoBatteryEast:
    Log("This pattern controls the diologues for the East Battery. ");
FirstTargetCycle:
    CheckAlertLevel(3, 'EndThisPattern');
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(5363.889648, -12319.445313, -868.000000), , 'BinocularBoy', , 'LC07StNmNt0_Binoculars', , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(5182.957031, -12328.640625, -879.000000), , 'EastBatterySitsHere', , 'OrdiSiPsBB0', , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , '');
    WaitForGoal(GOAL_Wait, 2, , '');
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_01Seu', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), , , , 'LC07StNmNt0_Binoculars', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(5182.957031, -12328.640625, -879.000000), , 'EastBatterySitsHere', , 'OrdiSiPsBB0', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_05Wen', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_06Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_07Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_08Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_09Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_10Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_12Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_13Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_14Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_18Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_19Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_20Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_21Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_22Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_23Wen', 2, , , 0, false);
    EndConversation(false);
SecondTargetCycle:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_02Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_05Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_06Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_07Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_08Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_09Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_10Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_12Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_13Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_15Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_18Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_19Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_20Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_21Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_22Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_23Wen', 2, , , 0, false);
    EndConversation(false);
ThirdTargetCycle:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_03Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_05Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_06Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_07Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_08Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_09Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_10Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_12Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_13Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_16Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_18Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_19Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_20Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_21Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_22Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_23Wen', 2, , , 0, false);
    EndConversation(false);
FourthTargetCycle:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_04Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_05Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_06Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_07Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_08Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_09Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_10Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_11Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_12Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_13Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_17Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_18Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_19Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_20Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_21Wen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_22Seu', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_050_23Wen', 2, , , 0, false);
    EndConversation(false);
    Jump('FirstTargetCycle');
EndThisPattern:
    End();
PEDEnd:
    End();
}

