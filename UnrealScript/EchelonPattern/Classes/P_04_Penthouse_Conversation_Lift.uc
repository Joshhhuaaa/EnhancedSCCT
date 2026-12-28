//=============================================================================
// P_04_Penthouse_Conversation_Lift
//=============================================================================
class P_04_Penthouse_Conversation_Lift extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int conversation_done;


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

    strOutput = strOutput @ "conversation_done =" @ conversation_done $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EUSNationalGuardSoldier4')
            Members[1] = P.controller;
        if (P.name == 'EUSNationalGuardTechnician1')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    conversation_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with the conversation between 2 National Guards about the elevator");
Dial_Elevator:
    Log("*************************** Dial about the Elevator is launched *********************");
    CheckVariables(conversation_done, PEDOT_Equal, 1, 'Back_to_Normal');
    SendPatternEvent('P_04_Penthouse_Animation_Repair', 'Anim_chris');
    Sleep(20 + FRand() * (40 - 20));
    Log("*** npcs are taking position before the speech ****");
    AttachObjectToBone(2, 'Tournevis', '', true);
    CheckVariables(V04_Penthouse(Level.VarObject).Chris_Panel, PEDOT_Equal, 1, 'Chris_Panel');
    Goal_Set(1, GOAL_MoveTo, 'Point1', 2, Vect(8576.000000, 2560.000000, 26.000000), 'Chris', 'corridor1_1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'Point1');
    Goal_Set(1, GOAL_MoveTo, 'PointofConversation', 3, Vect(9078.564453, 2124.565430, 32.000000), 'Chris', 'NG_Dial_Corridor_2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, 'Chris_inspection', 'PointofConversation');
    SendPatternEvent('P_04_Penthouse_Animation_Repair', 'End');
    ResetGoals(1, '');
    Goal_Default(1, GOAL_Patrol, 'Patrouille', 1, , , , 'Corridor1');
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'Corridor_Tech_PostSearch');
    ResetGoals(2, '');
    Goal_Set(1, GOAL_Wait, '666', 2, Vect(9025.564453, 2134.565430, 32.000000), , 'NG_Dial_Corridor_2', , , , 15, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '666', 2, Vect(9165.305664, 2127.801758, 45.000000), , 'Employe_Dial_corridor_2', , , , 15, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Jump('Dial');
Chris_Panel:
    Goal_Set(1, GOAL_MoveTo, '3', 1, Vect(8576.000000, 2560.000000, 26.000000), 'Chris', 'corridor1_1', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, 'Chris_inspection', '3');
    Goal_Set(1, GOAL_MoveTo, '3', 1, Vect(9078.564453, 2124.565430, 32.000000), 'Chris', 'NG_Dial_Corridor_2', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, 'Chris_inspection', '3');
    SendPatternEvent('P_04_Penthouse_Animation_Repair', 'End');
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Patrol, 'Patrouille', 1, , , , 'Corridor1');
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'Corridor_Tech_PostSearch');
    Goal_Set(1, GOAL_Wait, '666', 2, Vect(9256.564453, 2131.565430, 32.000000), , 'NG_Dial_Corridor', , , , 15, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    Goal_Set(2, GOAL_Wait, '666', 2, Vect(9377.305664, 2147.801758, 45.000000), , 'Employe_Dial_corridor', , , , 15, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
Dial:
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_020_01Bar', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_020_02Chr', 2, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_020_03Bar', 1, , , 0, false);
    Log("");
    Talk(Sound'SCX_Voice_04Penthouse.Play_CNV_04_020_04Chr', 2, , , 0, false);
    Log("");
    EndConversation(false);
    ChangeVariableValue(conversation_done, 1, PEDVMT_SetTo);
    Jump('Back_to_Normal');
    End();
Back_to_Normal:
    Log("******************** Corridor Guards have their goals reseted *****************");
    CheckVariables(V04_Penthouse(Level.VarObject).Elevator_Street_Repaired, PEDOT_Equal, 1, 'elevator_end');
    ChangeNavigationMesh(1, 'NavMeshActor', ,);
    ChangeNavigationMesh(2, 'NavMeshActor', ,);
    ResetGoals(1, '');
    ResetGoals(2, '');
    Goal_Default(1, GOAL_Patrol, 'Patrouille', 1, , , , 'Corridor1');
    SendPatternEvent('P_04_Penthouse_Animation_Repair', 'Anim_chris');
    Sleep(10 + FRand() * (20 - 10));
elevator:
    Log("********************* Elevator repaired *******************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Elevator_Street_Repaired, 1, PEDVMT_SetTo);
    Log("***************** Doors are closing **********************");
    SendUnrealEvent('door_elevator', 'Activate');
    SendUnrealEvent('door_corridor', 'Activate');
    Sleep(2);
    Log("***************** Power box activated ****************");
    SendUnrealEvent('powerbox1', 'Activate');
    AttachObjectToBone(2, 'Tournevis', '', true);
    SendPatternEvent('P_04_Penthouse_Animation_Repair', 'End');
NewDefault:
    ResetGoals(2, '');
elevator_end:
    Goal_Default(2, GOAL_Patrol, '666', 9, , , , 'Corridor_Tech_PostSearch');
    End();
Chris_inspection:
    Log("************** Bart is dead, chris is looking for him ***************");
    Goal_Set(2, GOAL_MoveTo, '6', 1, Vect(8405.302734, 2434.969482, 10.100000), , 'Chris_inspection', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 2, , '6');
    Goal_Set(2, GOAL_Anim, '666', 1, , , , , 'LookStNmRt1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , '666');
    Jump('Dial');
End:
    End();
PEDEnd:
    End();
}

