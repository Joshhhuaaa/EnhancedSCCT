//=============================================================================
// P_01_Lighthouse_CnvWelderTech
//=============================================================================
class P_01_Lighthouse_CnvWelderTech extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int LeandroSentFor;
var int WelderCnvProgress;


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

    strOutput = strOutput @ "LeandroSentFor =" @ LeandroSentFor $ "LINE_BREAK";
    strOutput = strOutput @ "WelderCnvProgress =" @ WelderCnvProgress $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceTechnician0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    LeandroSentFor = 0;
    WelderCnvProgress = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles the welder technician talking to himself.  (Note: Uses longest version)");
SendForLeandro:
    Log("** For Backwards Compatibility (Leandro already at his welding spot now, doesn't need to go to it) **");
WelderTechConv:
    Log("Handles the Welder technician doing his welding and talking to himself.");
    ChangeVariableValue(WelderCnvProgress, 1, PEDVMT_SetTo);
    SendUnrealEvent('BlowtorchLightController', 'Deactivate');
    CheckNPCState(1, 'SkipAllODis', NPCState_Dead);
    CheckNPCState(1, 'SkipAllODis', NPCState_Unconscious);
    CheckNPCState(1, 'SkipAllODis', NPCState_Grabbed);
    CheckNPCState(1, 'SkipAllODis', NPCState_InAttack);
    CheckNPCState(1, 'SkipAllODis', NPCState_InSearch);
    CheckNPCState(1, 'SkipAllODis', NPCState_Stressed);
    Goal_Set(1, GOAL_MoveTo, 'gettogate', 2, Vect(0.000000, 0.000000, 0.000000), , 'GateWelderPoint', , , , , MOVE_StandWalk, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(1, GOAL_Wait, 'GotoGate', 1, Vect(0.000000, 0.000000, 0.000000), , 'GateWelderPoint', , , , 2, MOVE_StandWalk, , MOVE_StandWalk, , , , , , , , , , , 0.2, , 0.0);
    WaitForGoal(GOAL_Wait, 1, 'SkipAllODis', 'GotoGate');
    CheckNPCState(1, 'SkipAllODis', NPCState_Dead);
    CheckNPCState(1, 'SkipAllODis', NPCState_Unconscious);
    CheckNPCState(1, 'SkipAllODis', NPCState_Grabbed);
    CheckNPCState(1, 'SkipAllODis', NPCState_InAttack);
    CheckNPCState(1, 'SkipAllODis', NPCState_InSearch);
    CheckNPCState(1, 'SkipAllODis', NPCState_Stressed);
    SendPatternEvent('NPCControl2', 'WelderAnims1');
    ChangeVariableValue(WelderCnvProgress, 2, PEDVMT_SetTo);
    Sleep(4);
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_070_01Lea', 1, , , 0, false);
    EndConversation(false);
    Sleep(9);
    CheckNPCState(1, 'SkipAllODis', NPCState_Dead);
    CheckNPCState(1, 'SkipAllODis', NPCState_Unconscious);
    CheckNPCState(1, 'SkipAllODis', NPCState_Grabbed);
    CheckNPCState(1, 'SkipAllODis', NPCState_InAttack);
    CheckNPCState(1, 'SkipAllODis', NPCState_InSearch);
    CheckNPCState(1, 'SkipAllODis', NPCState_Stressed);
    SendPatternEvent('NPCControl2', 'WelderAnims2');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_CNV_01_070_02Lea', 1, , , 0, false);
    EndConversation(false);
    CheckNPCState(1, 'SkipAllODis', NPCState_Dead);
    CheckNPCState(1, 'SkipAllODis', NPCState_Unconscious);
    CheckNPCState(1, 'SkipAllODis', NPCState_Grabbed);
    CheckNPCState(1, 'SkipAllODis', NPCState_InAttack);
    CheckNPCState(1, 'SkipAllODis', NPCState_InSearch);
    CheckNPCState(1, 'SkipAllODis', NPCState_Stressed);
    WaitForGoal(GOAL_Anim, 1, 'SkipAllODis', 'StandUp');
    ResetGoals(1, '');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gLeandroGateOpen, 1, PEDVMT_SetTo);
    End();
    Log("Short version below.");
    Speech(Localize("P_01_Lighthouse_CnvWelderTech", "Speech_0005L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_CNV_01_070_01Lea', 1, 0, , 0, false);
WelderPostSearchAttack:
    Log("Checks to see if he can go back to his work.  If the progress flag is 0, skip everything (the player will trigger the Welder Himself).  Progress=1, trigger the scene.  Progress=2, or he's stressed, he goes back to Patrol.");
    CheckNPCState(1, 'ResetWelder', NPCState_Stressed);
    CheckVariables(WelderCnvProgress, PEDOT_Equal, 0, 'SkipAllODis');
    CheckVariables(WelderCnvProgress, PEDOT_Equal, 1, 'WelderTechConv');
ResetWelder:
    ResetGoals(1, '');
    End();
SkipAllODis:
    Log("Welder pattern exited.  Skipping...");
    End();
PEDEnd:
    End();
}

