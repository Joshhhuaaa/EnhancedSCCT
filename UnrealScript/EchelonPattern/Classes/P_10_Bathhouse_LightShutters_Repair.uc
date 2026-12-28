//=============================================================================
// P_10_Bathhouse_LightShutters_Repair
//=============================================================================
class P_10_Bathhouse_LightShutters_Repair extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_MaskingSound.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int CurrentAction_OpenShutters_12;
var int CurrentAction_OpenShutters_34;
var int CurrentAction_RepairShutters_12;
var int CurrentAction_RepairShutters_34;
var int DrillState;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            EventJump('StopLightShuttersRepairPattern');
            break;
        case AI_GRABBED:
            EventJump('StopLightShuttersRepairPattern');
            break;
        case AI_UNCONSCIOUS:
            EventJump('StopLightShuttersRepairPattern');
            break;
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "CurrentAction_OpenShutters_12 =" @ CurrentAction_OpenShutters_12 $ "LINE_BREAK";
    strOutput = strOutput @ "CurrentAction_OpenShutters_34 =" @ CurrentAction_OpenShutters_34 $ "LINE_BREAK";
    strOutput = strOutput @ "CurrentAction_RepairShutters_12 =" @ CurrentAction_RepairShutters_12 $ "LINE_BREAK";
    strOutput = strOutput @ "CurrentAction_RepairShutters_34 =" @ CurrentAction_RepairShutters_34 $ "LINE_BREAK";
    strOutput = strOutput @ "DrillState =" @ DrillState $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EJapaneseServant0')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EJapaneseServant0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    CurrentAction_OpenShutters_12 = 0;
    CurrentAction_OpenShutters_34 = 0;
    CurrentAction_RepairShutters_12 = 0;
    CurrentAction_RepairShutters_34 = 0;
    DrillState = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartLightShuttersRepairPattern:
    Log("This pattern handles the behaviour of the servant repairing the shutters in the restaurant.");
    CheckVariables(V10_Bathhouse(Level.VarObject).LightShuttersPatternNumber, PEDOT_Equal, 12, 'OpenShutters_12');
    CheckVariables(V10_Bathhouse(Level.VarObject).LightShuttersPatternNumber, PEDOT_Equal, 34, 'OpenShutters_34');
    End();
CheckCurrentState:
    Log("Check the current action state of the Servant.");
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Dead);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Grabbed);
    CheckNPCState(1, 'AlertOpenShuttersCheck', NPCState_InSearch);
    CheckVariables(CurrentAction_OpenShutters_12, PEDOT_Equal, 1, 'OpenShutters_12');
    CheckVariables(CurrentAction_RepairShutters_12, PEDOT_Equal, 1, 'RepairShutters_12');
    CheckVariables(CurrentAction_OpenShutters_34, PEDOT_Equal, 1, 'OpenShutters_34');
    CheckVariables(CurrentAction_RepairShutters_34, PEDOT_Equal, 1, 'RepairShutters_34');
    End();
OpenShutters_12:
    Log("Execute the action: Got to the control panel to open the shutter 1 and 2");
    ResetGoals(1, '');
    ChangeVariableValue(CurrentAction_RepairShutters_12, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_RepairShutters_34, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_OpenShutters_34, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_OpenShutters_12, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Wait, 'MoveToPanel', 9, Vect(0.000000, 0.000000, 0.000000), , 'EInfoPoint_Restaurant_Repair_Panel', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MoveToPanel');
    Goal_Set(1, GOAL_Anim, 'PlaySwitchAnim', 8, , , , , 'LigtStNmOn1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'PlaySwitchAnim');
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Dead);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Grabbed);
    SendUnrealEvent('X10_Shutters01', 'Activate');
    SendUnrealEvent('X10_Shutters02', 'Activate');
    SendUnrealEvent('StaticMeshActor_Restaurant_Shutters12', 'Hide');
    SendPatternEvent('P_10_Bathhouse_LightShutters_Patrol', 'SetAction_Patrol_12');
    ResetGoals(1, '');
    ChangeVariableValue(CurrentAction_OpenShutters_12, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_RepairShutters_12, 1, PEDVMT_SetTo);
RepairShutters_12:
    Log("Servant repair the windows: 12");
    ResetGoals(1, '');
    ChangeVariableValue(CurrentAction_OpenShutters_12, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_RepairShutters_34, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_OpenShutters_34, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_RepairShutters_12, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Wait, 'Wait01', 9, Vect(1476.266724, 3180.992920, -182.000000), , 'EInfoPoint_Restaurant_Ladder_12_Up', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Wait01');
    Goal_Set(1, GOAL_Anim, 'Anim_01', 9, , , , , 'FixxStTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_01');
    SendUnrealEvent('EGameplayObject_RestaurantDrill01', 'UnHide');
    Goal_Set(1, GOAL_Anim, 'Anim_02', 8, , , 'EGameplayObject_RestaurantDrill01', , 'FixxStDrTk0', false, , , , , false, true, , true, , , , None, 1, 'Tag_Drill_NPC', 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_02');
    ChangeVariableValue(DrillState, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, 'Anim_03', 7, , , , , 'FixxStDrCy0', false, , , , , false, true, , false, , , , None, 4, , 0.2, , , false);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Dead);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Grabbed);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Play_Sfx_PortableDrill_On_1', SLOT_Voice, 0.0f, FADE_LINEAR, 80.0f, true);
    Sleep(1.8);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Start_PortableDrill', SLOT_Voice, 0.0f, FADE_LINEAR, 80.0f, true);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_03');
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Stop_PortableDrill', SLOT_Voice);
    ChangeVariableValue(DrillState, 0, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, 'Anim_04', 6, , , , , 'FixxStUpBB0', false, , , , , false, true, , false, , , , None, 5, , 0.5, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim_05', 5, , , , , 'FixxStUpBB0', false, , , , , false, true, , false, , , , None, 5, , 0.5, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_05');
    Goal_Set(1, GOAL_Anim, 'Anim_06', 4, , , , , 'FixxStDrCy0', false, , , , , false, true, , false, , , , None, 4, , 1, , , false);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Play_Sfx_PortableDrill_On_1', SLOT_Voice, 0.0f, FADE_LINEAR, 80.0f, true);
    ChangeVariableValue(DrillState, 1, PEDVMT_SetTo);
    Sleep(1.8);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Start_PortableDrill', SLOT_Voice, 0.0f, FADE_LINEAR, 80.0f, true);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_06');
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Stop_PortableDrill', SLOT_Voice);
    ChangeVariableValue(DrillState, 0, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, 'Anim_07', 3, , , 'EGameplayObject_RestaurantDrill01', , 'FixxStDrTk0', false, , , , , true, true, , true, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_07');
    SendUnrealEvent('EGameplayObject_RestaurantDrill01', 'Hide');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, 'Wait02', 9, Vect(1350.929199, 3203.898438, -438.000000), , 'EInfoPoint_Restaurant_Ladder_12_LookUp', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Wait02');
    Goal_Set(1, GOAL_Anim, 'Anim_01', 9, , , , , 'FixxStUpAA0', false, , , , , false, true, , false, , , , None, 10, , 0.5, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim_02', 8, , , , , 'FixxStUpBB0', false, , , , , false, true, , false, , , , None, 10, , 0.5, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim_03', 7, , , , , 'FixxStUpCC0', false, , , , , false, true, , false, , , , None, 10, , 0.5, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_03');
    ResetGoals(1, '');
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Dead);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Grabbed);
    Jump('RepairShutters_12');
    End();
OpenShutters_34:
    Log("Execute the action: Got to the control panel to open the shutter 3 and 4");
    ResetGoals(1, '');
    ChangeVariableValue(CurrentAction_OpenShutters_12, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_RepairShutters_12, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_RepairShutters_34, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_OpenShutters_34, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Wait, 'MoveToPanel', 9, Vect(0.000000, 0.000000, 0.000000), , 'EInfoPoint_Restaurant_Repair_Panel', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'MoveToPanel');
    Goal_Set(1, GOAL_Anim, 'PlaySwitchAnim', 9, , , , , 'LigtStNmOn1', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'PlaySwitchAnim');
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Dead);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Grabbed);
    SendUnrealEvent('X10_Shutters03', 'Activate');
    SendUnrealEvent('X10_Shutters04', 'Activate');
    SendUnrealEvent('StaticMeshActor_Restaurant_Shutters34', 'Hide');
    SendPatternEvent('P_10_Bathhouse_LightShutters_Patrol', 'SetAction_Patrol_34');
    ResetGoals(1, '');
    ChangeVariableValue(CurrentAction_OpenShutters_12, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_RepairShutters_12, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_OpenShutters_34, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_RepairShutters_34, 1, PEDVMT_SetTo);
RepairShutters_34:
    Log("Servant repair the windows: 34");
    ResetGoals(1, '');
    ChangeVariableValue(CurrentAction_OpenShutters_12, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_RepairShutters_12, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_OpenShutters_34, 0, PEDVMT_SetTo);
    ChangeVariableValue(CurrentAction_RepairShutters_34, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Wait, 'Wait01', 9, Vect(1518.164429, 3605.601807, -182.000000), , 'EInfoPoint_Restaurant_Ladder_23_Up', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, , 'Wait01');
    Goal_Set(1, GOAL_Anim, 'Anim_01', 9, , , , , 'FixxStTkTb0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_01');
    SendUnrealEvent('EGameplayObject_RestaurantDrill01', 'UnHide');
    Goal_Set(1, GOAL_Anim, 'Anim_02', 8, , , 'EGameplayObject_RestaurantDrill01', , 'FixxStDrTk0', false, , , , , false, true, , true, , , , None, 1, 'Tag_Drill_NPC', 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_02');
    ChangeVariableValue(DrillState, 1, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, 'Anim_03', 7, , , , , 'FixxStDrCy0', false, , , , , false, true, , false, , , , None, 4, , 0.2, , , false);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Dead);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Grabbed);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Play_Sfx_PortableDrill_On_1', SLOT_Voice, 0.0f, FADE_LINEAR, 80.0f, true);
    Sleep(1.8);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Start_PortableDrill', SLOT_Voice, 0.0f, FADE_LINEAR, 80.0f, true);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_03');
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Stop_PortableDrill', SLOT_Voice);
    ChangeVariableValue(DrillState, 0, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, 'Anim_04', 6, , , , , 'FixxStUpBB0', false, , , , , false, true, , false, , , , None, 5, , 0.5, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim_05', 5, , , , , 'FixxStUpBB0', false, , , , , false, true, , false, , , , None, 5, , 0.5, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_05');
    Goal_Set(1, GOAL_Anim, 'Anim_06', 4, , , , , 'FixxStDrCy0', false, , , , , false, true, , false, , , , None, 4, , 1, , , false);
    ChangeVariableValue(DrillState, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Play_Sfx_PortableDrill_On_1', SLOT_Voice, 0.0f, FADE_LINEAR, 80.0f, true);
    Sleep(1.8);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Start_PortableDrill', SLOT_Voice, 0.0f, FADE_LINEAR, 80.0f, true);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_06');
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Stop_PortableDrill', SLOT_Voice);
    ChangeVariableValue(DrillState, 0, PEDVMT_SetTo);
    Goal_Set(1, GOAL_Anim, 'Anim_07', 3, , , 'EGameplayObject_RestaurantDrill01', , 'FixxStDrTk0', false, , , , , true, true, , true, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_07');
    SendUnrealEvent('EGameplayObject_RestaurantDrill01', 'Hide');
    ResetGoals(1, '');
    Goal_Set(1, GOAL_Wait, 'Wait02', 9, Vect(1446.885620, 3770.885986, -438.000000), , 'EInfoPoint_Restaurant_Ladder_34_LookUp', , , , 1, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.000000);
    WaitForGoal(GOAL_Wait, 1, , 'Wait02');
    Goal_Set(1, GOAL_Anim, 'Anim_01', 9, , , , , 'FixxStUpAA0', false, , , , , false, true, , false, , , , None, 10, , 0.5, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim_02', 8, , , , , 'FixxStUpBB0', false, , , , , false, true, , false, , , , None, 10, , 0.5, , , false);
    Goal_Set(1, GOAL_Anim, 'Anim_03', 7, , , , , 'FixxStUpCC0', false, , , , , false, true, , false, , , , None, 10, , 0.5, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Anim_03');
    ResetGoals(1, '');
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Dead);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Unconscious);
    CheckNPCState(1, 'StopLightShuttersRepairPattern', NPCState_Grabbed);
    Jump('RepairShutters_34');
    End();
AlertOpenShuttersCheck:
    Log("Alert mode open all the shutters Check");
    ResetGoals(1, '');
    SendUnrealEvent('CivilianAlarmVolume', 'Activate');
    CheckVariables(DrillState, PEDOT_Equal, 0, 'DrillOff');
    ChangeVariableValue(DrillState, 0, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Stop_PortableDrill', SLOT_Voice);
    CheckNPCState(1, 'DrillOff', NPCState_Dead);
    CheckNPCState(1, 'DrillOff', NPCState_Unconscious);
    CheckNPCState(1, 'DrillOff', NPCState_Grabbed);
    End();
AlertOpenShutters:
    Log("Alert mode open all the shutters");
    ResetGoals(1, '');
    SendUnrealEvent('CivilianAlarmVolume', 'Deactivate');
    SendUnrealEvent('X10_Shutters01', 'Activate');
    SendUnrealEvent('X10_Shutters02', 'Activate');
    SendUnrealEvent('X10_Shutters03', 'Activate');
    SendUnrealEvent('X10_Shutters04', 'Activate');
    SendUnrealEvent('StaticMeshActor_Restaurant_Shutters12', 'Hide');
    SendUnrealEvent('StaticMeshActor_Restaurant_Shutters34', 'Hide');
    End();
StopLightShuttersRepairPattern:
    Log("");
    CheckVariables(DrillState, PEDOT_Equal, 0, 'DrillOff');
    ChangeVariableValue(DrillState, 0, PEDVMT_SetTo);
    SendUnrealEvent('EGameplayObject_RestaurantDrill01', 'Hide');
	SoundActors[0].PlaySound(Sound'SCX_MaskingSound.Stop_PortableDrill', SLOT_Voice);
DrillOff:
    End();
PEDEnd:
    End();
}

