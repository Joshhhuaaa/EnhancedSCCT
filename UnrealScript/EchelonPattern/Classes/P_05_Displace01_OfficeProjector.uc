//=============================================================================
// P_05_Displace01_OfficeProjector
//=============================================================================
class P_05_Displace01_OfficeProjector extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int OfficeProjectorProgress;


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

    strOutput = strOutput @ "OfficeProjectorProgress =" @ OfficeProjectorProgress $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EProjectorScreen0')
            SoundActors[0] = A;
        if (A.name == 'EGameplayObject40')
            SoundActors[1] = A;
    }

    if (!bInit)
    {
		bInit = true;
    OfficeProjectorProgress = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern will manage the projector screen in the office meeting room");
    Log("This section manages the projector in the meeting room.");
ProjectorBroke:
    Log("This checks if the projector was broken....if so..no presentation.");
    ChangeVariableValue(OfficeProjectorProgress, 99, PEDVMT_SetTo);
BrokenProjector:
    End();
OfficeProjector:
    Log("Player interacts with the meeting room projector.");
    DisableMessages(false, true);
    CheckVariables(OfficeProjectorProgress, PEDOT_Equal, 99, 'BrokenProjector');
    CheckVariables(OfficeProjectorProgress, PEDOT_Equal, 1, 'GEN_05_110_02');
    CheckVariables(OfficeProjectorProgress, PEDOT_Equal, 2, 'GEN_05_110_03');
    CheckVariables(OfficeProjectorProgress, PEDOT_Equal, 3, 'GEN_05_110_04');
    CheckVariables(OfficeProjectorProgress, PEDOT_Equal, 4, 'GEN_05_110_05');
    CheckVariables(OfficeProjectorProgress, PEDOT_Equal, 5, 'GEN_05_110_06');
    CheckVariables(OfficeProjectorProgress, PEDOT_Equal, 6, 'GEN_05_110_07');
    CheckVariables(OfficeProjectorProgress, PEDOT_Equal, 7, 'Blank');
GEN_05_110_01:
    ChangeVariableValue(OfficeProjectorProgress, 1, PEDVMT_SetTo);
    SendUnrealEvent('OfficeProjector', 'Toggle');
	LatentPlaySound(1, Sound'SCX_Voice_05Displace.Play_GEN_05_110_01Nar', SLOT_SFX);
    DisableMessages(false, false);
    End();
GEN_05_110_02:
    ChangeVariableValue(OfficeProjectorProgress, 2, PEDVMT_SetTo);
    SendUnrealEvent('OfficeProjector', 'Toggle');
	LatentPlaySound(1, Sound'SCX_Voice_05Displace.Play_GEN_05_110_02Nar', SLOT_SFX);
    DisableMessages(false, false);
    End();
GEN_05_110_03:
    ChangeVariableValue(OfficeProjectorProgress, 3, PEDVMT_SetTo);
    SendUnrealEvent('OfficeProjector', 'Toggle');
	LatentPlaySound(1, Sound'SCX_Voice_05Displace.Play_GEN_05_110_03Nar', SLOT_SFX);
    DisableMessages(false, false);
    End();
GEN_05_110_04:
    ChangeVariableValue(OfficeProjectorProgress, 4, PEDVMT_SetTo);
	LatentPlaySound(1, Sound'SCX_Voice_05Displace.Play_GEN_05_110_04Nar', SLOT_SFX);
    DisableMessages(false, false);
    End();
GEN_05_110_05:
    ChangeVariableValue(OfficeProjectorProgress, 5, PEDVMT_SetTo);
    SendUnrealEvent('OfficeProjector', 'Toggle');
	LatentPlaySound(1, Sound'SCX_Voice_05Displace.Play_GEN_05_110_05Nar', SLOT_SFX);
    DisableMessages(false, false);
    End();
GEN_05_110_06:
    ChangeVariableValue(OfficeProjectorProgress, 6, PEDVMT_SetTo);
	LatentPlaySound(1, Sound'SCX_Voice_05Displace.Play_GEN_05_110_06Nar', SLOT_SFX);
    DisableMessages(false, false);
    End();
GEN_05_110_07:
    ChangeVariableValue(OfficeProjectorProgress, 7, PEDVMT_SetTo);
    SendUnrealEvent('OfficeProjector', 'Toggle');
	LatentPlaySound(1, Sound'SCX_Voice_05Displace.Play_GEN_05_110_07Nar', SLOT_SFX);
    DisableMessages(false, false);
    End();
Blank:
    SendUnrealEvent('OfficeProjector', 'Toggle');
    SendUnrealEvent('OfficeProjector', 'Toggle');
    ChangeVariableValue(OfficeProjectorProgress, 0, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

