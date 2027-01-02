//=============================================================================
// P_03_Chemical_InterroTech
//=============================================================================
class P_03_Chemical_InterroTech extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_53Chemical.uax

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

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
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
InterroTech:
    Log("Interrogation of the monkey tech");
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
INT_53_000_01:
    Talk(Sound'SCX_Voice_53Chemical.Play_INT_53_000_01Pwa', 1, , , 0, false);
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_InterroTech", "Note_0003L");
    SendUnrealEvent('EKeyPad_MiniLab', 'EVENT_ShowCode');
    EndConversation(false);
    End();
PEDEnd:
    End();
}

