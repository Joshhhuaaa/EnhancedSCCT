//=============================================================================
// P_06_Hokkaido_Helico
//=============================================================================
class P_06_Hokkaido_Helico extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Sequence_done;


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

    strOutput = strOutput @ "Sequence_done =" @ Sequence_done $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EAIGenericNPC15')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EGameplayObject52')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    Sequence_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This Pattern deals with the Helico ");
HelicopterTakeOff:
    Log("**************** Triggered as Sam sees the helicopter take off *********************");
    CheckVariables(Sequence_done, PEDOT_Equal, 1, 'End');
    SendUnrealEvent('HelicopterTakeOff', 'DeActivate');
    SendPatternEvent('Obj', 'CancelShetland');
    ChangeVariableValue(V06_Hokkaido(Level.VarObject).HelicopterTookOff, 1, PEDVMT_SetTo);
    ChangeVariableValue(Sequence_done, 1, PEDVMT_SetTo);
    Sleep(5);
    Log("************* Helico ****************");
    SendUnrealEvent('Chopper');
    SendUnrealEvent('Helico', 'UnHide');
    Sleep(2);
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.StopNGo_06Helico_Escape', SLOT_SFXNoOcc, 0.0f, FADE_LINEAR, 80.0f, true);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Helico", "Speech_0001L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_060_99Lam', 1, -1, , , , , 1, , , , , true, false);
    Sleep(2);
    Speech(Localize("P_06_Hokkaido_Helico", "Speech_0002L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_060_01Lam', 1, 0, , 0, false);
    EndConversation(false);
Check_Primaries:
    CheckVariables(V06_Hokkaido(Level.VarObject).CanExfiltrate, PEDOT_Equal, 1, 'AllPrimariesCompleted');
    End();
HelicopterTakeOffB:
    Log("These summaries replace the above comms if Sam has killed civilians");
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Helico", "Speech_0003L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_060_89Lam', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Helico", "Speech_0004L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_BRF_06_000_02Gri', 1, 0, , 0, false);
    EndConversation(false);
    CheckVariables(V06_Hokkaido(Level.VarObject).CanExfiltrate, PEDOT_Equal, 1, 'AllPrimariesCompleted');
    End();
AllPrimariesCompleted:
    Log("Triggered once Sam completes his primaries");
    Sleep(5);
    BeginConversation(TR_HEADQUARTER, 1, Localize("P_06_Hokkaido_Helico", "Speech_0005L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_98Red', 1, -1, , , , , 1, , , , , true, false);
    Speech(Localize("P_06_Hokkaido_Helico", "Speech_0006L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_03Red', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_Helico", "Speech_0007L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_04Fis', 0, 0, , 0, false);
    EndConversation(false);
End:
    End();
PEDEnd:
    End();
}

