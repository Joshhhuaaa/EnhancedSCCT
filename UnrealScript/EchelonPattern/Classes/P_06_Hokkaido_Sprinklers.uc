//=============================================================================
// P_06_Hokkaido_Sprinklers
//=============================================================================
class P_06_Hokkaido_Sprinklers extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Water.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int sound;
var int SprinklerC_ON;
var int SprinklerGardenTimeTriggered;
var int SprinklersAB_ON;
var int WindowsOpen;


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

    strOutput = strOutput @ "sound =" @ sound $ "LINE_BREAK";
    strOutput = strOutput @ "SprinklerC_ON =" @ SprinklerC_ON $ "LINE_BREAK";
    strOutput = strOutput @ "SprinklerGardenTimeTriggered =" @ SprinklerGardenTimeTriggered $ "LINE_BREAK";
    strOutput = strOutput @ "SprinklersAB_ON =" @ SprinklersAB_ON $ "LINE_BREAK";
    strOutput = strOutput @ "WindowsOpen =" @ WindowsOpen $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier15')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier11')
            Members[2] = P.controller;
        if (P.name == 'EJapaneseServant0')
            Members[3] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESprinkler3')
            SoundActors[0] = A;
        if (A.name == 'ESprinkler4')
            SoundActors[1] = A;
        if (A.name == 'ESprinkler5')
            SoundActors[2] = A;
        if (A.name == 'ESprinkler1')
            SoundActors[3] = A;
    }

    if (!bInit)
    {
		bInit = true;
    sound = 0;
    SprinklerC_ON = 0;
    SprinklerGardenTimeTriggered = 0;
    SprinklersAB_ON = 0;
    WindowsOpen = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles the windows and switches the sprinkler's state accordingly");
    Log("New Pattern for the middle shoin Sprinklers");
Valve:
    Log("*************************** Sam uses a Valve ************************");
    CheckVariables(WindowsOpen, PEDOT_Equal, 0, 'WindowsClosed');
    CheckVariables(SprinklersAB_ON, PEDOT_Equal, 1, 'SprinklersAB_OFF');
WindowsOpen:
    ChangeVariableValue(SprinklersAB_ON, 1, PEDVMT_SetTo);
    SendUnrealEvent('SprinklerA', 'Activate');
    SendUnrealEvent('SprinklerB', 'Activate');
    SendUnrealEvent('SprinklerC', 'DeActivate');
    End();
SprinklersAB_OFF:
    Log("");
    ChangeVariableValue(SprinklersAB_ON, 0, PEDVMT_SetTo);
    SendUnrealEvent('SprinklerA', 'DeActivate');
    SendUnrealEvent('SprinklerB', 'DeActivate');
    End();
WindowsClosed:
    Log("");
    ChangeVariableValue(SprinklerC_ON, 1, PEDVMT_SetTo);
    SendUnrealEvent('SprinklerC', 'Activate');
    SendUnrealEvent('SprinklerA', 'DeActivate');
    SendUnrealEvent('SprinklerB', 'DeActivate');
    End();
SprinklerC_OFF:
    Log("");
    ChangeVariableValue(SprinklerC_ON, 0, PEDVMT_SetTo);
    SendUnrealEvent('SprinklerC', 'DeActivate');
    End();
    Log("");
SwitchWindows:
    Log("Switches the windows");
    CheckVariables(WindowsOpen, PEDOT_Equal, 1, 'WindowClosed');
    SendUnrealEvent('WindowA');
    ChangeVariableValue(WindowsOpen, 1, PEDVMT_SetTo);
    CheckVariables(SprinklersAB_ON, PEDOT_Equal, 1, 'End');
    CheckVariables(SprinklerC_ON, PEDOT_Equal, 0, 'End');
    Jump('WindowsOpen');
    End();
WindowClosed:
    Log("If windows were already opened");
    SendUnrealEvent('WindowA');
    ChangeVariableValue(WindowsOpen, 0, PEDVMT_SetTo);
    CheckVariables(SprinklerC_ON, PEDOT_Equal, 1, 'End');
    CheckVariables(SprinklersAB_ON, PEDOT_Equal, 0, 'End');
    Jump('WindowsClosed');
End:
    End();
    Log("");
    Log("");
SwitchForSprinklers:
    Log("Switches the sprinklers");
    CheckVariables(sound, PEDOT_Equal, 1, 'Cancel');
    SendPatternEvent('SprinklersTimer', 'CheckTimer');
    CheckVariables(V06_Hokkaido(Level.VarObject).Sprinklers, PEDOT_Equal, 1, 'SwitchSprinklerOFFA');
    CheckVariables(V06_Hokkaido(Level.VarObject).Sprinklers, PEDOT_Equal, 2, 'SwitchSprinklerOFFB');
    CheckVariables(WindowsOpen, PEDOT_Equal, 0, 'SwitchSprinklerBON');
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).Sprinklers, 2, PEDVMT_SetTo);
    SendUnrealEvent('SprinklerA', 'Activate');
	SoundActors[0].PlaySound(Sound'SCX_Water.Play_SFX_SplinklerOn', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Jump('NPCReacts');
    End();
SwitchSprinklerA:
    Log("Switches sprinkler A OFF");
    Sleep(1);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).Sprinklers, 1, PEDVMT_SetTo);
    SendUnrealEvent('SprinklerA', 'Deactivate');
    End();
SwitchSprinklerB:
    Log("Switches sprinkler B OFF");
    Sleep(1);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).Sprinklers, 0, PEDVMT_SetTo);
    End();
SwitchSprinklerAON:
    Log("Switches sprinkler A ON");
    Sleep(1);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).Sprinklers, 2, PEDVMT_SetTo);
    SendUnrealEvent('SprinklerA', 'Activate');
    Jump('NPCReacts');
    End();
SwitchSprinklerBON:
    Log("Switches sprinkler B ON");
    Sleep(1);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).Sprinklers, 1, PEDVMT_SetTo);
    End();
SwitchSprinklerOFFA:
    Log("Switches all sprinklers OFF (Triggers just the small one)");
    Sleep(1);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).Sprinklers, 0, PEDVMT_SetTo);
    ChangeVariableValue(sound, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_Water.StopNgo_SplinklerOff', SLOT_SFX);
	SoundActors[3].PlaySound(Sound'SCX_Water.StopNgo_SplinklerOff', SLOT_SFX);
    End();
SwitchSprinklerOFFB:
    Log("Switches all sprinklers OFF (Triggers both the big and the small one)");
    Sleep(1);
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).Sprinklers, 0, PEDVMT_SetTo);
    SendUnrealEvent('SprinklerA', 'Deactivate');
	SoundActors[0].PlaySound(Sound'SCX_Water.StopNgo_SplinklerOff', SLOT_SFX);
	SoundActors[3].PlaySound(Sound'SCX_Water.StopNgo_SplinklerOff', SLOT_SFX);
    ChangeVariableValue(sound, 1, PEDVMT_SetTo);
    End();
NPCReacts:
    Log("When the NPC reacts to the sprinklers");
    Goal_Set(1, GOAL_Anim, 'Reac', 9, , , , , 'ReacStNmFd2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 1, , 'Reac');
    Goal_Set(1, GOAL_MoveTo, 'Move', 8, Vect(-1298.259766, -2271.834717, 925.000000), , 'SprinklerSwitchNPC', , , , , MOVE_NotSpecified, , , , , , , , , 0.810000, , , , , false);
    WaitForGoal(GOAL_MoveTo, 1, , 'Move');
    Goal_Set(1, GOAL_Anim, '666', 7, , 'Windows', , , 'KPadStNmBg2', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(1, GOAL_Anim, 'CloseWindows', 6, , 'Windows', , , 'KpadStNmNt0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Water.Play_SFX_SplinklerOn', 1, , , 0, false);
    EndConversation(false);
    WaitForGoal(GOAL_Anim, 1, 'DontReturn', 'CloseWindows');
    CheckVariables(WindowsOpen, PEDOT_Equal, 0, 'DontReturn');
    SendUnrealEvent('Windows');
    End();
    Log("Sprinklers in the garden");
SprinklersGarden:
    Log("Switches the sprinklers in the garden");
    ChangeVariableValue(SprinklerGardenTimeTriggered, 1, PEDVMT_IncreaseBy);
    CheckVariables(V06_Hokkaido(Level.VarObject).SprinklersGarden, PEDOT_Equal, 1, 'SprinklersGardenDeactivate');
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).SprinklersGarden, 1, PEDVMT_SetTo);
    SendUnrealEvent('SprinklerGardenA', 'Activate');
    SendUnrealEvent('SprinklerGardenB', 'Activate');
	SoundActors[1].PlaySound(Sound'SCX_Water.Play_Sfx_Gsplinkler_Idle_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Sleep(2);
	SoundActors[2].PlaySound(Sound'SCX_Water.Play_Sfx_Gsplinkler_Idle_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    Sleep(1);
    ResetGoals(3, '');
    Goal_Set(3, GOAL_Wait, 'WaitSprinklerB', 9, Vect(508.414886, -2993.048340, 820.000000), , 'SprinklerHidePointA', , , , 15, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    CheckVariables(V06_Hokkaido(Level.VarObject).MilanChatInAction, PEDOT_Equal, 1, 'SkipWendellReset');
    CheckVariables(SprinklerGardenTimeTriggered, PEDOT_GreaterThenOrEqual, 5, 'DontReturn');
    ResetGoals(2, '');
    Goal_Set(2, GOAL_Wait, 'WaitSprinklerA', 9, Vect(1799.677979, -4024.431396, 939.000000), , 'SprinklerHidePointB', , , , 15, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
SkipWendellReset:
    Log("Skips the reset goal of Wendell if he's in a conversation and the sprinklers starts");
    WaitForGoal(GOAL_Wait, 3, , 'WaitSprinklerB');
    Jump('SprinklersGardenDeactivate');
    End();
SprinklersGardenDeactivate:
    Log("Deactivate the sprinklers");
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).SprinklersGarden, 0, PEDVMT_SetTo);
    SendUnrealEvent('SprinklerGardenA', 'Deactivate');
    SendUnrealEvent('SprinklerGardenB', 'Deactivate');
	SoundActors[2].PlaySound(Sound'SCX_Water.Stop_Sfx_Gsplinkler_Idle_1', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(2);
	SoundActors[1].PlaySound(Sound'SCX_Water.Stop_Sfx_Gsplinkler_Idle_1', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    End();
DontReturn:
    Log("If the player triggers the sprinklers too many times");
    Goal_Default(2, GOAL_Wait, '', 9, Vect(1799.677979, -4024.431396, 939.000000), , 'SprinklerHidePointB', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
Cancel:
    End();
PEDEnd:
    End();
}

