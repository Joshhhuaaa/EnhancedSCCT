//=============================================================================
// P_04_Penthouse_TVLoop
//=============================================================================
class P_04_Penthouse_TVLoop extends EPattern;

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
    Log("TV or radio broadcasts");
Loop1:
    Log("**************** First TV or Radio loop *********************");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_TVLoop", "Speech_0001L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_000_01ODe', 0, 0, , 0, false);
    EndConversation(false);
    End();
Loop2:
    Log("***************** 2nd TV or Radio Loop *******************");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_TVLoop", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SPC_04_000_03ODe', 0, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

