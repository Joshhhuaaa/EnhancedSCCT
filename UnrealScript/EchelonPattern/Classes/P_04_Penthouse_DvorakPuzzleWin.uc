//=============================================================================
// P_04_Penthouse_DvorakPuzzleWin
//=============================================================================
class P_04_Penthouse_DvorakPuzzleWin extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Mover.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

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
        if (A.name == 'SM_Server02_PTH_16')
            SoundActors[0] = A;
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
    Log("This pattern is launched when Sam solves the puzzle");
Win:
    Log("***************** Sam wins **********************");
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Sam_wins, 1, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).Gnome_killed, PEDOT_Equal, 1, 'Win_alone');
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_help_1, PEDOT_Equal, 1, 'Win_with_help');
Win_alone:
    Log("*************** Sam wins alone ****************");
    CheckVariables(V04_Penthouse(Level.VarObject).gnome_dial_4, PEDOT_Equal, 1, 'Win_Alone_2');
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Sam_seer, 1, PEDVMT_SetTo);
Win_Alone_2:
    SendUnrealEvent('Output_1');
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx3', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    Sleep(0.25);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx4', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('Output_2');
    Sleep(0.25);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx4', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('Output_3');
    Sleep(0.25);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx4', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('Output_4');
    Sleep(0.25);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx4', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('Output_5');
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx5', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('ECustomObjectiveInteraction_Outputs', 'Interaction_Activate');
    End();
Win_with_help:
    Log("**************** Sam wins with Gnome's Help *************");
Congrats:
    Log("*********************** outputs should be ready *********************");
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx3', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('Output_1');
    Sleep(0.25);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx4', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('Output_2');
    Sleep(0.25);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx4', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('Output_3');
    Sleep(0.25);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx4', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('Output_4');
    Sleep(0.25);
	SoundActors[0].PlaySound(Sound'SCX_Mover.Play_Sfx_05_Displace_Server_fx5', SLOT_SFX, 0.0f, FADE_LINEAR, 40.0f, true);
    SendUnrealEvent('Output_5');
    SendUnrealEvent('ECustomObjectiveInteraction_Outputs', 'Interaction_Activate');
    BeginConversation(TR_GNOME, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_04Penthouse.Play_SPC_04_010_45Gno', 1, , , 0, false);
    EndConversation(false);
End:
    End();
PEDEnd:
    End();
}

