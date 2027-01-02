//=============================================================================
// P_04_GCS_ConvHydroTunnel
//=============================================================================
class P_04_GCS_ConvHydroTunnel extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_54GSC.uax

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
        if (P.name == 'ENorthKoreanSoldier8')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier6')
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
HydroTunConversation:
    Log("This is a conversation between 2 Npc near the first bomb.");
VariantA:
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Wait, '666', 9, Vect(-5899.600586, -5675.405762, 40.000000), , 'ChatPointB', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 9, Vect(-6021.758789, -5644.421875, 44.000000), , 'ChatPointA', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_01Chi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_02Pon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_03Chi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_04Pon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_05Chi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_06Pon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_07Chi', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'firstbombcheck');
    Goal_Set(2, GOAL_MoveTo, '666', 9, Vect(-6014.718262, -5803.480469, 59.000000), 'DetonatorFocus', 'LookAtLaser', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , 'DetonatorFocus', , , 'FixxStTrCr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , 'DetonatorFocus', , , 'FixxCrNmAA0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    End();
VariantB:
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, 2, , , , true, false);
    Goal_Set(1, GOAL_Wait, '666', 9, Vect(-5899.600586, -5675.405762, 40.000000), , 'ChatPointB', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 9, Vect(-6021.758789, -5644.421875, 44.000000), , 'ChatPointA', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_08Chi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_09Pon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_10Chi', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_11Pon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_020_12Chi', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'firstbombcheck');
    Goal_Set(2, GOAL_MoveTo, '666', 9, Vect(-6027.243164, -5638.231934, 44.099998), , 'EInfoPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , 'DetonatorFocus', , , 'FixxStTrCr0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , 'DetonatorFocus', , , 'FixxCrNmAA0', false, , , , , false, true, , false, , , , None, 0, , 0.2, , , false);
    End();
PEDEnd:
    End();
}

