//=============================================================================
// P_10_Bathhouse_LaundryAChat
//=============================================================================
class P_10_Bathhouse_LaundryAChat extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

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
        if (P.name == 'EDisplaceBodyguard6')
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
StartLaundryAChatPattern:
    Log("This pattern handles the communication between the guard and the central in the Laundry_A.");
    Goal_Set(1, GOAL_MoveTo, 'DG_MoveTo_P01', 9, Vect(1218.000000, 4489.000000, -774.000000), , 'EInfoPoint_LaundryA_MoveTo_P01', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'DG_MoveTo_P01');
    Goal_Set(1, GOAL_Wait, 'DG_Wait02', 9, Vect(0.000000, 0.000000, 0.000000), , , , , , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , , , , , , true, false);
    Goal_Set(1, GOAL_Anim, 'DG_Anim02', 9, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_020_01Edw', 1, , , 0, false);
    EndConversation(false);
    Goal_Set(1, GOAL_Wait, 'WaitLight', 9, Vect(1028.846680, 4548.719727, -774.000000), , 'EInfoPoint_LaundryA_SwitchLightIntro', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_MoveTo, 1, , 'WaitLight');
    Goal_Set(1, GOAL_Anim, 'DG_Anim01', 9, , , , 'ELightSwitch_LaundryChat', 'LigtStNmOn0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'DG_Anim01');
    ResetGoals(1, '');
    SendPatternEvent('P_10_Bathhouse_LaundryGuard01', 'StartLaundryGuard01Pattern');
    End();
PEDEnd:
    End();
}

