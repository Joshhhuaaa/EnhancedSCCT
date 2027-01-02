//=============================================================================
// P_03_Chemical_InterroGuard
//=============================================================================
class P_03_Chemical_InterroGuard extends EPattern;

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
InterroGuard:
    Log("Triggered when they interrogate the operation room guard");
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
INT_53_010_01:
    Talk(Sound'SCX_Voice_53Chemical.Play_INT_53_010_01Fua', 1, , , 0, false);
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_InterroGuard", "Note_0003L");
    SendUnrealEvent('EKeyPad_MainLab', 'EVENT_ShowCode');
    EndConversation(false);
    End();
PEDEnd:
    End();
}

