//=============================================================================
// P_06_Hokkaido_MemorableInterrupted
//=============================================================================
class P_06_Hokkaido_MemorableInterrupted extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Gun.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadyTriggered;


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

    strOutput = strOutput @ "AlreadyTriggered =" @ AlreadyTriggered $ "LINE_BREAK";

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
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject52')
            SoundActors[0] = A;
        if (A.name == 'EShetland0')
            SoundActors[1] = A;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadyTriggered = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
Interrupted:
    Log("If Sam disturbs the guard at the front door");
    CheckVariables(AlreadyTriggered, PEDOT_Equal, 1, 'DontTrigger');
    ChangeVariableValue(AlreadyTriggered, 1, PEDVMT_SetTo);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).MemorableMomentFinished, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 2, , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_GEN_06_100_01Ant', 2, , , 0, false);
    EndConversation(false);
    SendPatternEvent('MemorableMoment', 'StopMemorable');
    SendUnrealEvent('MMInterrupted');
    SendUnrealEvent('TeahouseSwitch');
    AttachObjectToBone(2, 'Katana', '', true);
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Anim, 'Shooting', 9, , 'Zherkezhi', 'DesertEagle', , 'Lc10StGUFd_ShetGunWait', false, , , , , false, true, , true, , , , None, 0, , 0.2, , , false);
    Log("Shot1");
    SendUnrealEvent('TeahouseSwitch');
	SoundActors[1].PlaySound(Sound'SCX_Gun.Play_Switch_Mp7_Sin', SLOT_SFX);
    Sleep(0.1);
    SendUnrealEvent('TeahouseSwitch');
    Sleep(0.2);
    Log("Shot2");
    SendUnrealEvent('TeahouseSwitch');
	SoundActors[1].PlaySound(Sound'SCX_Gun.Play_Switch_Mp7_Sin', SLOT_SFX);
    Sleep(0.1);
    SendUnrealEvent('TeahouseSwitch');
    Sleep(0.5);
    Log("Shot3");
    SendPatternEvent('comms', 'ZherkezhiFalls');
    SendUnrealEvent('TeahouseSwitch');
	SoundActors[1].PlaySound(Sound'SCX_Gun.Play_Switch_Mp7_Sin', SLOT_SFX);
    Sleep(0.1);
    SendUnrealEvent('TeahouseSwitch');
    Sleep(0.5);
    Log("Shots done");
    KillNPC('Zherkezhi',);
    Teleport(2, 'ShetlandTeleport', true, true,);
    KillNPC('Shetland',);
    Log("************************** DOOR OPEN **************************");
    SendUnrealEvent('ESlidingDoor_teahouse', 'ToggleUse');
    SendUnrealEvent('DoorHack', 'ToggleUse');
    SendUnrealEvent('ESlidingDoor_teahouse_1', 'ToggleUse');
    SendUnrealEvent('ESlidingDoor_teahouse_2', 'ToggleUse');
    TriggerDynamicEvent('Teahouse');
    Sleep(2);
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.Play_Sfx_06Helico_Start_1', SLOT_SFXNoOcc, 0.0f, FADE_LINEAR, 60.0f, true);
    Sleep(6);
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.StopNGo_06Helico_Idle', SLOT_SFXNoOcc, 0.0f, FADE_LINEAR, 80.0f, true);
DontTrigger:
    End();
PEDEnd:
    End();
}

