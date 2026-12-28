//=============================================================================
// P_01_Lighthouse_IntThunder
//=============================================================================
class P_01_Lighthouse_IntThunder extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int IntThunderPlayed;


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

    strOutput = strOutput @ "IntThunderPlayed =" @ IntThunderPlayed $ "LINE_BREAK";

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
    IntThunderPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
BeginThunderInt:
    Log("Handles the interrogation of the guard afraid of thunder.");
    CheckVariables(IntThunderPlayed, PEDOT_Equal, 1, 'IntThunderLoop');
    SetFlags(IntThunderPlayed, true);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_02Hec', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_04Hec', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_06Hec', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_08Hec', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_10Hec', 1, , , 0, false);
    EndConversation(false);
    End();
IntThunderLoop:
    Log("Loops");
    JumpRandom('IntThunderLoop1', 0.50, 'IntThunderLoop2', 1.00, , , , , ,);
IntThunderLoop1:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_11Hec', 1, , , 0, false);
    EndConversation(false);
    End();
IntThunderLoop2:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_060_12Hec', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

