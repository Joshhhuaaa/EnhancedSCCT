//=============================================================================
// P_07_Battery_GPlayCmdCenter
//=============================================================================
class P_07_Battery_GPlayCmdCenter extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int PlayedOnce;
var int SamHearCriticalSpeech;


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

    strOutput = strOutput @ "PlayedOnce =" @ PlayedOnce $ "LINE_BREAK";
    strOutput = strOutput @ "SamHearCriticalSpeech =" @ SamHearCriticalSpeech $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanColonel0')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanTechnician6')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanTechnician7')
            Members[3] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    PlayedOnce = 0;
    SamHearCriticalSpeech = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartSpeech:
    Log("This pattern starts the critical speech that Sam needs to hear.");
    SendUnrealEvent('MissileBayInterro', 'Deactivate');
    SendUnrealEvent('StartSpeechVolume', 'Deactivate');
    SendUnrealEvent('IntentionalVolume', 'Deactivate');
    CheckAlertLevel(3, 'EndSpeech');
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, 3, , , true, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(1605.000366, -7699.000000, 1216.000000), , 'ColonelSitsHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(521.519287, -7882.459473, 1066.000000), 'LookAtThisScreen', 'SamMakesNoise', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(3, GOAL_Wait, '666', 1, Vect(783.000000, -7525.000000, 1057.000000), , 'TechnicianSitsHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'ColonelVictim', , , 'LC07_000_Col_Kwan_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Fuan_Talk01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_01Fua', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'ColonelVictim', , , 'LC07_000_Col_Kwan_Talk01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Fuan_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_02Kwa', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'ColonelVictim', , , 'LC07_000_Col_Kwan_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Fuan_Talk01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_03Fua', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'ColonelVictim', , , 'LC07_000_Col_Kwan_Talk01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Fuan_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_04Kwa', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'ColonelVictim', , , 'LC07_000_Col_Kwan_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Fuan_Talk01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_05Fua', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'ColonelVictim', , , 'LC07_000_Col_Kwan_Talk01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Fuan_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_06Kwa', 1, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'ColonelVictim', , , 'LC07_000_Col_Kwan_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Fuan_Talk01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_07Fua', 2, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    ResetGoals(3, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'ColonelVictim', , , 'LC07_000_Col_Kwan_Talk01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Fuan_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_08Kwa', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(2, '');
    CheckVariables(V07_Battery(Level.VarObject).SamInsideVolume, PEDOT_Equal, 0, 'ShootTechnician');
    ChangeVariableValue(V07_Battery(Level.VarObject).SamHeardCriticalSpeech, 1, PEDVMT_SetTo);
ShootTechnician:
    Goal_Set(1, GOAL_Anim, '666', 1, , , , , 'LC07_000_Col_Kwan_Shot', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Fuan_Listen01', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Sleep(1.5);
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, '666', 1, , 'Colonel', , , 'LC07_000_Tech_Fuan_Xxxx', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Sleep(0.5);
    KillNPC('ColonelVictim', 'Colonel');
    Goal_Set(3, GOAL_Anim, '666', 1, , 'Colonel', , , 'LC07_000_Tech_Shen_Reac', false, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , '');
NPCTakePosition:
    Log("");
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'CommandCenter_01', , , 'LC07_000_Col_Kwan_Talk02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.6, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Listen02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.8, , 0.0);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 3, , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_09Kwa', 1, , , 0, false);
    Goal_Set(1, GOAL_MoveTo, '666', 1, Vect(591.000000, -7928.000000, 1057.000000), , 'CmdCenter_01', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    ResetGoals(1, '');
    ResetGoals(3, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'CommandCenter_01', , , 'LC07_000_Col_Kwan_Listen02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Talk02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_10She', 3, , , 0, false);
    ResetGoals(1, '');
    ResetGoals(3, '');
    Goal_Set(1, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'CommandCenter_01', , , 'LC07_000_Col_Kwan_Talk02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(3, GOAL_Wait, '666', 1, Vect(0.000000, 0.000000, 0.000000), 'Colonel', , , 'LC07_000_Tech_Shen_Listen02', , , MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_000_11Kwa', 1, , , 0, false);
    EndConversation(false);
    ResetGoals(1, '');
    ResetGoals(3, '');
    SendPatternEvent('GPlayGuardPost', 'BackToElevator');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(1666.000366, -7699.000000, 1216.000000), , 'ColonelSitsHere', , , , 10000000000000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    Goal_Default(3, GOAL_Wait, '666', 1, Vect(985.000000, -7525.000000, 1057.000000), , 'TechnicianSitsHere', , , , 1000000000000000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    CheckVariables(V07_Battery(Level.VarObject).SamHeardCriticalSpeech, PEDOT_Equal, 1, 'LambertComm');
EndSpeech:
    Log("ENDDDDDDDDDDDDDDDDDDDDDDDDDD");
    End();
LambertComm:
    SendPatternEvent('Objectives', 'SamHeardSpeech');
    End();
PEDEnd:
    End();
}

