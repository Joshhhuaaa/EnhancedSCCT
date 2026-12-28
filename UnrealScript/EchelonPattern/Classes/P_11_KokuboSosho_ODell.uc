//=============================================================================
// P_11_KokuboSosho_ODell
//=============================================================================
class P_11_KokuboSosho_ODell extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int PlayedOnce;
var int PlayedTwice;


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

    strOutput = strOutput @ "PlayedOnce =" @ PlayedOnce $ "LINE_BREAK";
    strOutput = strOutput @ "PlayedTwice =" @ PlayedTwice $ "LINE_BREAK";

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
        if (A.name == 'ESwitchObject1')
            SoundActors[0] = A;
        if (A.name == 'ESwitchObject2')
            SoundActors[1] = A;
    }

    if (!bInit)
    {
		bInit = true;
    PlayedOnce = 0;
    PlayedTwice = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern launches the radio ODell waves");
MilestoneAODell:
    Log("First ODell speech");
    CheckVariables(PlayedOnce, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(PlayedOnce, 1, PEDVMT_SetTo);
	SoundActors[0].PlaySound(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_000_01ODe', SLOT_SFX);
    End();
MilestoneBODell:
    Log("Second ODell speech");
    CheckVariables(PlayedTwice, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(PlayedTwice, 1, PEDVMT_SetTo);
	SoundActors[1].PlaySound(Sound'SCX_Voice_11KokuboSosho.Play_SPC_11_000_03ODe', SLOT_SFX);
    End();
TheEnd:
    Log("TheEnd");
    End();
PEDEnd:
    End();
}

