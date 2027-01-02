//=============================================================================
// P_06_Hokkaido_MemorableMoment
//=============================================================================
class P_06_Hokkaido_MemorableMoment extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax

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
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EZherkezhi0')
            Members[1] = P.controller;
        if (P.name == 'EShetland0')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceSoldier20')
            Members[3] = P.controller;
        if (P.name == 'EDisplaceSoldier21')
            Members[4] = P.controller;
        if (P.name == 'EDisplaceSoldier22')
            Members[5] = P.controller;
        if (P.name == 'EDisplaceSoldier23')
            Members[6] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EChineseSoldier31')
            SoundActors[0] = A;
        if (A.name == 'EGameplayObject52')
            SoundActors[1] = A;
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
    Log("This pattern handles the meeting between Shetland and Zherkezhi at the end of the mission");
SoldierOnDuty:
    Log("A soldier comes out of the teahouse to guard the entrance");
    SendUnrealEvent('ESpeechDispatcher_creek', 'DeActivate');
    SendUnrealEvent('ESpeechDispatcher_garden', 'DeActivate');
    SendPatternEvent('Mumblings', 'StopMumbling');
    SendPatternEvent('MeetingPalace', 'End');
    SendUnrealEvent('EAIVolume_2ndPAth_Jeeps', 'Activate');
    SendUnrealEvent('HelicopterTakeOff', 'Activate');
MemorableMoment:
    Log("Shetland kills Zherkezhi in the teahouse");
    SendUnrealEvent('Zherkezhi', 'NoHearing');
    SendUnrealEvent('Shetland', 'NoHearing');
    SendUnrealEvent('Zherkezhi', 'EyesClosed');
    SendUnrealEvent('Shetland', 'EyesClosed');
    SendUnrealEvent('GardenDoorA');
    SendUnrealEvent('BackingOFF');
    Log("");
    Goal_Set(1, GOAL_Anim, 'YesDouglas', 9, , , , , 'LC_CNV_06_010_Zhe_01', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'YesDouglas_w', 1, , , , , 'LC_CNV_06_010_Zhe_01a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'YesDouglas_listen', 9, , , , , 'LC_CNV_06_010_Shet_01', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'YesDouglas_listen_w', 1, , , , , 'LC_CNV_06_010_Shet_01a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_01Zhe', 1, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'YesDouglas_listen');
    Log("");
    Goal_Set(1, GOAL_Anim, 'What_listen', 9, , , , , 'LC_CNV_06_010_Zhe_02', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'What_listen_w', 1, , , , , 'LC_CNV_06_010_Zhe_02a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'What', 9, , , , , 'LC_CNV_06_010_Shet_02', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'What_w', 1, , , , , 'LC_CNV_06_010_Shet_02a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_02She', 2, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'What');
    Log("");
    Goal_Set(1, GOAL_Anim, 'TheKoreans', 9, , , , , 'LC_CNV_06_010_Zhe_03', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TheKoreans_w', 1, , , , , 'LC_CNV_06_010_Zhe_03a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TheKoreans_listen', 9, , , , , 'LC_CNV_06_010_Shet_03', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TheKoreans_listen_w', 1, , , , , 'LC_CNV_06_010_Shet_03a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, '666', 8, , , , , 'LookStNmBk2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(3, GOAL_Anim, '666', 7, , , , , 'LookStNmUp2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Default(3, GOAL_Wait, '666', 9, Vect(3006.924072, -458.947083, 977.000000), , 'MilanGuard', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    SendPatternEvent('P_06_Hokkaido_WaitAnims_Pierre', 'Anim_Pierre');
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_03Zhe', 1, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'TheKoreans_listen');
    Log("");
    Goal_Set(1, GOAL_Anim, 'TheTruth_listen', 9, , , , , 'LC_CNV_06_010_Zhe_04', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'TheTruth_listen_w', 1, , , , , 'LC_CNV_06_010_Zhe_04a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TheTruth', 9, , , , , 'LC_CNV_06_010_Shet_04', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'TheTruth_w', 1, , , , , 'LC_CNV_06_010_Shet_04a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_04She', 2, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'TheTruth');
    Log("");
    Goal_Set(1, GOAL_Anim, 'What', 9, , , , , 'LC_CNV_06_010_Zhe_05', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'What_w', 1, , , , , 'LC_CNV_06_010_Zhe_05a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'What_listen', 9, , , , , 'LC_CNV_06_010_Shet_05', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'What_listen_w', 1, , , , , 'LC_CNV_06_010_Shet_05a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_05Zhe', 1, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'What_listen');
    Log("");
    Goal_Set(1, GOAL_Anim, 'Proof_listen', 9, , , , , 'LC_CNV_06_010_Zhe_06', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Proof_listen_w', 1, , , , , 'LC_CNV_06_010_Zhe_06a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Proof', 9, , , , , 'LC_CNV_06_010_Shet_06', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Proof_w', 1, , , , , 'LC_CNV_06_010_Shet_06a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_06She', 2, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'Proof');
    Log("");
    Goal_Set(1, GOAL_Anim, 'YouMean', 9, , , , , 'LC_CNV_06_010_Zhe_07', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'YouMean_w', 1, , , , , 'LC_CNV_06_010_Zhe_07a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'YouMean_listen', 9, , , , , 'LC_CNV_06_010_Shet_07', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'YouMean_listen_w', 1, , , , , 'LC_CNV_06_010_Shet_07a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_07Zhe', 1, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'YouMean_listen');
    Log("");
    Goal_Set(1, GOAL_Anim, 'Peace_listen', 9, , , , , 'LC_CNV_06_010_Zhe_08', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Peace_listen_w', 1, , , , , 'LC_CNV_06_010_Zhe_08a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Peace', 9, , , , , 'LC_CNV_06_010_Shet_08', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Peace_w', 1, , , , , 'LC_CNV_06_010_Shet_08a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_08She', 2, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'Peace');
    Log("");
    Goal_Set(1, GOAL_Anim, 'Gun', 9, , , , , 'LC_CNV_06_010_Zhe_09', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'Gun_w', 1, , , , , 'LC_CNV_06_010_Zhe_09a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Gun_listen', 9, , , , , 'LC_CNV_06_010_Shet_09', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'Gun_listen_w', 1, , , , , 'LC_CNV_06_010_Shet_09a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_09Zhe', 1, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'Gun_listen');
    Log("");
    Goal_Set(1, GOAL_Anim, 'ThatsRight_listen', 9, , , , , 'LC_CNV_06_010_Zhe_10', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'ThatsRight_listen_w', 1, , , , , 'LC_CNV_06_010_Zhe_10a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'ThatsRight', 9, , , , , 'LC_CNV_06_010_Shet_10', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'ThatsRight_w', 1, , , , , 'LC_CNV_06_010_Shet_10a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_10She', 2, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'ThatsRight');
    Log("");
    Goal_Set(1, GOAL_Anim, 'OhMy', 9, , , , , 'LC_CNV_06_010_Zhe_11', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'OhMy_w', 1, , , , , 'LC_CNV_06_010_Zhe_11a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'OhMy_listen', 9, , , , , 'LC_CNV_06_010_Shet_11', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'OhMy_listen_w', 1, , , , , 'LC_CNV_06_010_Shet_11a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_11Zhe', 1, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , 'OhMy_listen');
    Log("");
    Goal_Set(1, GOAL_Anim, 'AndWe_listen', 9, , , , , 'LC_CNV_06_010_Zhe_12', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'AndWe_listen_w', 1, , , , , 'LC_CNV_06_010_Zhe_12a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'AndWe', 9, , , 'Katana', , 'LC_CNV_06_010_Shet_12', true, , , , , false, false, , true, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'AndWe_w', 1, , , , , 'LC_CNV_06_010_Shet_12a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_12She', 2, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 2, , '');
    Log("");
    Goal_Set(1, GOAL_Anim, 'WhatWhat', 9, , , , , 'LC_CNV_06_010_Zhe_13', true, , , , , false, false, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'WhatWhat_w', 1, , , , , 'LC_CNV_06_010_Zhe_13a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WhatWhat_listen', 9, , , 'Katana', , 'LC_CNV_06_010_Shet_13', true, , , , , false, false, , true, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'WhatWhat_listen_w', 1, , , , , 'LC_CNV_06_010_Shet_13a', true, , , , , false, false, , false, , , , None, 0, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, , , , , false, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_010_13Zhe', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).MemorableMomentFinished, 1, PEDVMT_SetTo);
    SendPatternEvent('Comms', 'ZherkezhiFalls');
    SendPatternEvent('Obj', 'CancelZherkezhi');
    WaitForGoal(GOAL_Anim, 1, , 'WhatWhat');
    KillNPC('Zherkezhi',);
    WaitForGoal(GOAL_Anim, 2, , 'WhatWhat_listen');
    Log("");
    Log("********************************* TELEPORT ***********************");
    Teleport(2, 'ShetlandTeleport', true, true,);
    KillNPC('Shetland',);
    Log("********************************* OPEN DOOR ***********************");
    SendUnrealEvent('ESlidingDoor_teahouse', 'ToggleUse');
    SendUnrealEvent('DoorHack', 'ToggleUse');
    SendUnrealEvent('ESlidingDoor_teahouse_1', 'ToggleUse');
    SendUnrealEvent('ESlidingDoor_teahouse_2', 'ToggleUse');
    TriggerDynamicEvent('Teahouse');
    Sleep(2);
	SoundActors[1].PlaySound(Sound'SCX_Vehicules.Play_Sfx_06Helico_Start_1', SLOT_SFXNoOcc, 0.0f, FADE_LINEAR, 60.0f, true);
    Sleep(6);
	SoundActors[1].PlaySound(Sound'SCX_Vehicules.StopNGo_06Helico_Idle', SLOT_SFXNoOcc, 0.0f, FADE_LINEAR, 80.0f, true);
StopMemorable:
    End();
PEDEnd:
    End();
}

