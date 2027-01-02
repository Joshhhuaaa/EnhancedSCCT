//=============================================================================
// P_04_Penthouse_DvorakMainServer
//=============================================================================
class P_04_Penthouse_DvorakMainServer extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Electronic.uax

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
        if (P.name == 'EDvorakTechnicianGnome0')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'SM_Server05_PTH_13')
            SoundActors[0] = A;
        if (A.name == 'SM_Server06_PTH_10')
            SoundActors[1] = A;
        if (A.name == 'SM_Server06_PTH_12')
            SoundActors[2] = A;
        if (A.name == 'SM_Server06_PTH_15')
            SoundActors[3] = A;
        if (A.name == 'SM_Server05_PTH_11')
            SoundActors[4] = A;
        if (A.name == 'SM_Server06_PTH_28')
            SoundActors[5] = A;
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
    Log("This pattern is launched each time the switch of the mainserver has been used");
SwitchMainServer:
    Log("**************** Switch of the main server has been triggered ******************");
    SendUnrealEvent('Interac_MainServer', 'Interaction_DeActivate');
    SendUnrealEvent('ESpeechDispatcher_Gnome', 'Activate');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).ProgramON, 1, PEDVMT_SetTo);
    Log("");
    Log("");
First_State:
    Log("********************** Interactions and emitters First State *******************");
    Log("SERVER 1");
	SoundActors[0].PlaySound(Sound'SCX_Electronic.Play_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_OFF_1');
    SendUnrealEvent('Emitter_ON_1');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Haut_Orange_1');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Bas_Orange_1');
    Log("SERVER 2");
	SoundActors[1].PlaySound(Sound'SCX_Electronic.Play_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_OFF_2');
    SendUnrealEvent('Emitter_ON_2');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Haut_Orange_2');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Bas_Orange_2');
    Log("SERVER 3");
	SoundActors[2].PlaySound(Sound'SCX_Electronic.Play_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_OFF_3');
    SendUnrealEvent('Emitter_ON_3');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Haut_Orange_3');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Bas_Orange_3');
    Log("SERVER 4");
	SoundActors[3].PlaySound(Sound'SCX_Electronic.Play_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_OFF_4');
    SendUnrealEvent('Emitter_ON_4');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Haut_Orange_4');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Bas_Orange_4');
    Log("SERVER 5");
	SoundActors[4].PlaySound(Sound'SCX_Electronic.Play_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_OFF_5');
    SendUnrealEvent('Emitter_ON_5');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Haut_Orange_5');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Bas_Orange_5');
    Log("SERVER 6");
	SoundActors[5].PlaySound(Sound'SCX_Electronic.Play_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_OFF_6');
    SendUnrealEvent('Emitter_ON_6');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Haut_Orange_6');
    Sleep(0.5);
    SendUnrealEvent('Emitter_Bas_Orange_6');
Meca:
    Log("*********************** The Puzzle Begins *******************");
    SendUnrealEvent('switch1', 'Interaction_Activate');
    SendUnrealEvent('Switch2', 'Interaction_Activate');
    SendUnrealEvent('Switch3', 'Interaction_Activate');
    SendUnrealEvent('Switch4', 'Interaction_Activate');
    SendUnrealEvent('Switch5', 'Interaction_Activate');
    SendUnrealEvent('Switch6', 'Interaction_Activate');
    SendPatternEvent('DPM', 'MainServer');
    End();
    Log("");
    Log("");
Server_Activation_1:
    Log("");
	SoundActors[0].PlaySound(Sound'SCX_Electronic.Play_Seq_ShortCut', SLOT_SFX);
    SendUnrealEvent('Emitter_Orange_1');
    SendUnrealEvent('Emitter_Smoke_1');
    SendUnrealEvent('Emitter_Glow_Fade_1');
    SendUnrealEvent('Emitter_Glow_1');
    End();
Server_Activation_2:
    Log("");
	SoundActors[0].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[0].PlaySound(Sound'SCX_Electronic.Play_Sfx_RedAlert_Beep_1', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_1');
    SendUnrealEvent('Emitter_Haut_Vert_1');
    SendUnrealEvent('Emitter_Bas_Orange_1');
    SendUnrealEvent('Emitter_Bas_Vert_1');
    SendUnrealEvent('Emitter_Smoke_1');
    SendUnrealEvent('Emitter_Glow_Fade_1');
    SendUnrealEvent('Emitter_Glow_1');
    SendUnrealEvent('Emitter_ON_1');
    SendUnrealEvent('Emitter_Good_1');
    SendUnrealEvent('Emitter_Orange_1');
    SendUnrealEvent('Emitter_Green_1');
    Log("");
	SoundActors[1].PlaySound(Sound'SCX_Electronic.Play_Seq_ShortCut', SLOT_SFX);
    SendUnrealEvent('Emitter_Orange_2');
    SendUnrealEvent('Emitter_Smoke_2');
    SendUnrealEvent('Emitter_Glow_Fade_2');
    SendUnrealEvent('Emitter_Glow_2');
    End();
Server_Activation_3:
    Log("");
	SoundActors[1].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[1].PlaySound(Sound'SCX_Electronic.Play_Sfx_RedAlert_Beep_1', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_2');
    SendUnrealEvent('Emitter_Haut_Vert_2');
    SendUnrealEvent('Emitter_Bas_Orange_2');
    SendUnrealEvent('Emitter_Bas_Vert_2');
    SendUnrealEvent('Emitter_Smoke_2');
    SendUnrealEvent('Emitter_Glow_Fade_2');
    SendUnrealEvent('Emitter_Glow_2');
    SendUnrealEvent('Emitter_ON_2');
    SendUnrealEvent('Emitter_Good_2');
    SendUnrealEvent('Emitter_Orange_2');
    SendUnrealEvent('Emitter_Green_2');
    Log("");
	SoundActors[2].PlaySound(Sound'SCX_Electronic.Play_Seq_ShortCut', SLOT_SFX);
    SendUnrealEvent('Emitter_Orange_3');
    SendUnrealEvent('Emitter_Smoke_3');
    SendUnrealEvent('Emitter_Glow_Fade');
    SendUnrealEvent('Emitter_Glow_3');
    End();
Server_Activation_4:
    Log("");
	SoundActors[2].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[2].PlaySound(Sound'SCX_Electronic.Play_Sfx_RedAlert_Beep_1', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_3');
    SendUnrealEvent('Emitter_Haut_Vert_3');
    SendUnrealEvent('Emitter_Bas_Orange_3');
    SendUnrealEvent('Emitter_Bas_Vert_3');
    SendUnrealEvent('Emitter_Smoke_3');
    SendUnrealEvent('Emitter_Glow_Fade');
    SendUnrealEvent('Emitter_Glow_3');
    SendUnrealEvent('Emitter_ON_3');
    SendUnrealEvent('Emitter_Good_3');
    SendUnrealEvent('Emitter_Orange_3');
    SendUnrealEvent('Emitter_Green_3');
    Log("");
	SoundActors[3].PlaySound(Sound'SCX_Electronic.Play_Seq_ShortCut', SLOT_SFX);
    SendUnrealEvent('Emitter_Orange_4');
    SendUnrealEvent('Emitter_Smoke_4');
    SendUnrealEvent('Emitter_Glow_Fade_4');
    SendUnrealEvent('Emitter_Glow_4');
    End();
Server_Activation_5:
    Log("");
	SoundActors[3].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[3].PlaySound(Sound'SCX_Electronic.Play_Sfx_RedAlert_Beep_1', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_4');
    SendUnrealEvent('Emitter_Haut_Vert_4');
    SendUnrealEvent('Emitter_Bas_Orange_4');
    SendUnrealEvent('Emitter_Bas_Vert_4');
    SendUnrealEvent('Emitter_Smoke_4');
    SendUnrealEvent('Emitter_Glow_Fade_4');
    SendUnrealEvent('Emitter_Glow_4');
    SendUnrealEvent('Emitter_ON_4');
    SendUnrealEvent('Emitter_Good_4');
    SendUnrealEvent('Emitter_Orange_4');
    SendUnrealEvent('Emitter_Green_4');
    Log("");
	SoundActors[4].PlaySound(Sound'SCX_Electronic.Play_Seq_ShortCut', SLOT_SFX);
    SendUnrealEvent('Emitter_Orange_5');
    SendUnrealEvent('Emitter_Smoke_5');
    SendUnrealEvent('Emitter_Glow_Fade_5');
    SendUnrealEvent('Emitter_Glow_5');
    End();
Server_Activation_6:
    Log("");
	SoundActors[4].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[4].PlaySound(Sound'SCX_Electronic.Play_Sfx_RedAlert_Beep_1', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_5');
    SendUnrealEvent('Emitter_Haut_Vert_5');
    SendUnrealEvent('Emitter_Bas_Orange_5');
    SendUnrealEvent('Emitter_Bas_Vert_5');
    SendUnrealEvent('Emitter_Smoke_5');
    SendUnrealEvent('Emitter_Glow_Fade_5');
    SendUnrealEvent('Emitter_Glow_5');
    SendUnrealEvent('Emitter_ON_5');
    SendUnrealEvent('Emitter_Good_5');
    SendUnrealEvent('Emitter_Orange_5');
    SendUnrealEvent('Emitter_Green_5');
    Log("");
	SoundActors[5].PlaySound(Sound'SCX_Electronic.Play_Seq_ShortCut', SLOT_SFX);
    SendUnrealEvent('Emitter_Orange_6');
    SendUnrealEvent('Emitter_Smoke_6');
    SendUnrealEvent('Emitter_Glow_Fade_6');
    SendUnrealEvent('Emitter_Glow_6');
    End();
Server6_Activated:
    Log("");
	SoundActors[5].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[5].PlaySound(Sound'SCX_Electronic.Play_Sfx_RedAlert_Beep_1', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_6');
    SendUnrealEvent('Emitter_Haut_Vert_6');
    SendUnrealEvent('Emitter_Bas_Orange_6');
    SendUnrealEvent('Emitter_Bas_Vert_6');
    SendUnrealEvent('Emitter_Smoke_6');
    SendUnrealEvent('Emitter_Glow_Fade_6');
    SendUnrealEvent('Emitter_Glow_6');
    SendUnrealEvent('Emitter_ON_6');
    SendUnrealEvent('Emitter_Good_6');
    SendUnrealEvent('Emitter_Orange_6');
    SendUnrealEvent('Emitter_Green_6');
    End();
    Log("");
    Log("");
Server_Crash_1:
    Log("");
	SoundActors[0].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_1', 'Activate');
    SendUnrealEvent('Emitter_OFF_1');
    SendUnrealEvent('Emitter_Haut_Vert_1');
    SendUnrealEvent('Emitter_Bas_Vert_1');
    SendUnrealEvent('Emitter_Good_1');
    SendUnrealEvent('Emitter_Green_1');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_1', 'DeActivate');
    End();
Server_Crash_2:
    Log("");
	SoundActors[1].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_2');
    SendUnrealEvent('Emitter_Haut_Vert_2');
    SendUnrealEvent('Emitter_Bas_Vert_2');
    SendUnrealEvent('Emitter_Good_2');
    SendUnrealEvent('Emitter_Green_2');
    SendUnrealEvent('Emitter_OFF_2');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_2');
    End();
Server_Crash_3:
    Log("");
	SoundActors[2].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_3');
    SendUnrealEvent('Emitter_Haut_Vert_3');
    SendUnrealEvent('Emitter_Bas_Vert_3');
    SendUnrealEvent('Emitter_Good_3');
    SendUnrealEvent('Emitter_Green_3');
    SendUnrealEvent('Emitter_OFF_3');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_3');
    End();
Server_Crash_4:
    Log("");
	SoundActors[3].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_4');
    SendUnrealEvent('Emitter_Haut_Vert_4');
    SendUnrealEvent('Emitter_Bas_Vert_4');
    SendUnrealEvent('Emitter_Good_4');
    SendUnrealEvent('Emitter_Green_4');
    SendUnrealEvent('Emitter_OFF_4');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_4');
    End();
Server_Crash_5:
    Log("");
	SoundActors[4].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_5');
    SendUnrealEvent('Emitter_Haut_Vert_5');
    SendUnrealEvent('Emitter_Bas_Vert_5');
    SendUnrealEvent('Emitter_Good_5');
    SendUnrealEvent('Emitter_Green_5');
    SendUnrealEvent('Emitter_OFF_5');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_5');
    End();
Server_Crash_6:
    Log("");
	SoundActors[5].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_6');
    SendUnrealEvent('Emitter_Haut_Vert_6');
    SendUnrealEvent('Emitter_Bas_Vert_6');
    SendUnrealEvent('Emitter_Good_6');
    SendUnrealEvent('Emitter_Green_6');
    SendUnrealEvent('Emitter_OFF_6');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_6');
    End();
    Log("");
    Log("");
Glow_Crash_1:
    Log("");
	SoundActors[0].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[0].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_1');
    SendUnrealEvent('Emitter_Haut_Orange_1');
    SendUnrealEvent('Emitter_Bas_Orange_1');
    SendUnrealEvent('Emitter_Smoke_1');
    SendUnrealEvent('Emitter_Glow_Fade_1');
    SendUnrealEvent('Emitter_Glow_1');
    SendUnrealEvent('Emitter_ON_1');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Orange_1');
    SendUnrealEvent('Emitter_OFF_1');
    SendUnrealEvent('Emitter_Lose_1');
    End();
Glow_Crash_2:
    Log("");
	SoundActors[1].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[1].PlaySound(Sound'SCX_Electronic.Play_Sfx_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_2');
    SendUnrealEvent('Emitter_Haut_Orange_2');
    SendUnrealEvent('Emitter_Bas_Orange_2');
    SendUnrealEvent('Emitter_Smoke_2');
    SendUnrealEvent('Emitter_Glow_Fade_2');
    SendUnrealEvent('Emitter_Glow_2');
    SendUnrealEvent('Emitter_ON_2');
    SendUnrealEvent('Emitter_Orange_2');
    SendUnrealEvent('Emitter_OFF_2');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_2');
    End();
Glow_Crash_3:
    Log("");
	SoundActors[2].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[2].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_3');
    SendUnrealEvent('Emitter_Haut_Orange_3');
    SendUnrealEvent('Emitter_Bas_Orange_3');
    SendUnrealEvent('Emitter_Smoke_3');
    SendUnrealEvent('Emitter_Glow_Fade');
    SendUnrealEvent('Emitter_Glow_3');
    SendUnrealEvent('Emitter_ON_3');
    SendUnrealEvent('Emitter_Orange_3');
    SendUnrealEvent('Emitter_OFF_3');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_3');
    End();
Glow_Crash_4:
    Log("");
	SoundActors[3].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[3].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_4');
    SendUnrealEvent('Emitter_Haut_Orange_4');
    SendUnrealEvent('Emitter_Bas_Orange_4');
    SendUnrealEvent('Emitter_Smoke_4');
    SendUnrealEvent('Emitter_Glow_Fade_4');
    SendUnrealEvent('Emitter_Glow_4');
    SendUnrealEvent('Emitter_ON_4');
    SendUnrealEvent('Emitter_Orange_4');
    SendUnrealEvent('Emitter_OFF_4');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_4');
    End();
Glow_Crash_5:
    Log("");
	SoundActors[4].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[4].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_5');
    SendUnrealEvent('Emitter_Haut_Orange_5');
    SendUnrealEvent('Emitter_Bas_Orange_5');
    SendUnrealEvent('Emitter_Smoke_5');
    SendUnrealEvent('Emitter_Glow_Fade_5');
    SendUnrealEvent('Emitter_Glow_5');
    SendUnrealEvent('Emitter_ON_5');
    SendUnrealEvent('Emitter_Orange_5');
    SendUnrealEvent('Emitter_OFF_5');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_5');
    End();
Glow_Crash_6:
    Log("");
	SoundActors[5].PlaySound(Sound'SCX_Electronic.Stop_Seq_ShortCut', SLOT_SFX);
	SoundActors[5].PlaySound(Sound'SCX_Electronic.Stop_Server_ShotDown', SLOT_SFX);
    SendUnrealEvent('Emitter_Lose_6');
    SendUnrealEvent('Emitter_Haut_Orange_6');
    SendUnrealEvent('Emitter_Bas_Orange_6');
    SendUnrealEvent('Emitter_Smoke_6');
    SendUnrealEvent('Emitter_Glow_Fade_6');
    SendUnrealEvent('Emitter_Glow_6');
    SendUnrealEvent('Emitter_ON_6');
    SendUnrealEvent('Emitter_Orange_6');
    SendUnrealEvent('Emitter_OFF_6');
    Sleep(0.3);
    SendUnrealEvent('Emitter_Lose_6');
    End();
    Log("");
    Log("");
Server_Reset_1:
    Log("RESET 1");
	SoundActors[0].PlaySound(Sound'SCX_Electronic.Stop_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_1');
    Sleep(0.2);
    SendUnrealEvent('Emitter_Bas_Orange_1');
    Sleep(0.2);
    SendUnrealEvent('Emitter_OFF_1');
    SendUnrealEvent('Emitter_ON_1');
    End();
Server_Reset_2:
    Log("RESET 2");
	SoundActors[1].PlaySound(Sound'SCX_Electronic.Stop_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_2');
    Sleep(0.2);
    SendUnrealEvent('Emitter_Bas_Orange_2');
    Sleep(0.2);
    SendUnrealEvent('Emitter_OFF_2');
    SendUnrealEvent('Emitter_ON_2');
    End();
Server_Reset_3:
    Log("RESET 3");
	SoundActors[2].PlaySound(Sound'SCX_Electronic.Stop_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_3');
    Sleep(0.2);
    SendUnrealEvent('Emitter_Bas_Orange_3');
    Sleep(0.2);
    SendUnrealEvent('Emitter_OFF_3');
    SendUnrealEvent('Emitter_ON_3');
    End();
Server_Reset_4:
    Log("RESET 4");
	SoundActors[3].PlaySound(Sound'SCX_Electronic.Stop_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_4');
    Sleep(0.2);
    SendUnrealEvent('Emitter_Bas_Orange_4');
    Sleep(0.2);
    SendUnrealEvent('Emitter_OFF_4');
    SendUnrealEvent('Emitter_ON_4');
    End();
Server_Reset_5:
    Log("RESET 5");
	SoundActors[4].PlaySound(Sound'SCX_Electronic.Stop_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_5');
    Sleep(0.2);
    SendUnrealEvent('Emitter_Bas_Orange_5');
    Sleep(0.2);
    SendUnrealEvent('Emitter_OFF_5');
    SendUnrealEvent('Emitter_ON_5');
    End();
Server_Reset_6:
    Log("RESET 6");
	SoundActors[5].PlaySound(Sound'SCX_Electronic.Stop_Sfx_Server_Idle_4', SLOT_SFX);
    SendUnrealEvent('Emitter_Haut_Orange_6');
    Sleep(0.2);
    SendUnrealEvent('Emitter_Bas_Orange_6');
    Sleep(0.2);
    SendUnrealEvent('Emitter_OFF_6');
    SendUnrealEvent('Emitter_ON_6');
end:
    End();
PEDEnd:
    End();
}

