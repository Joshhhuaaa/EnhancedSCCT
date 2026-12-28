//=============================================================================
// P_04_Penthouse_NGTech
//=============================================================================
class P_04_Penthouse_NGTech extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Vehicules.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Label_alreadyCalled;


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

    strOutput = strOutput @ "Label_alreadyCalled =" @ Label_alreadyCalled $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EUSNationalGuardTechnician0')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'EHelicopter0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    Label_alreadyCalled = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with the only National Guard on the roof before the helicopter landing");
Alert_Helico:
    Log("This label is sent in pre attack behavior");
    CheckVariables(Label_alreadyCalled, PEDOT_Equal, 1, 'End');
    SendUnrealEvent('ELC04_MemorableChopper', 'Toggle');
helico_took_Damage:
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Helico_alert, 1, PEDVMT_SetTo);
    ChangeVariableValue(Label_alreadyCalled, 1, PEDVMT_SetTo);
End:
    End();
    Log("");
    Log("");
    Log("");
    Log("");
    Log("This label deals with the Sound of the helico");
Stop_Helico:
    Log("********************* Arret du son de l'helico *******************");
    CheckVariables(V04_Penthouse(Level.VarObject).helico_has_landed, PEDOT_Equal, 0, 'End');
	SoundActors[0].PlaySound(Sound'SCX_Vehicules.StopAll_04Helico', SLOT_SFX);
    ChangeVariableValue(V04_Penthouse(Level.VarObject).Helico_sound_Stopped, 1, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

