//=============================================================================
// P_05_Displace01_SRC
//=============================================================================
class P_05_Displace01_SRC extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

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
    Log("This pattern manages the various SRC conversations of Displace.");
SRC_05_000:
    Log("Two guards talk about the Zherkezhi detail");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , , , , , , true, false);
SRC_05_000_01:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_01Jor', 0, , , 0, false);
SRC_05_000_02:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_02Laz', 0, , , 0, false);
SRC_05_000_03:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_03Jor', 0, , , 0, false);
SRC_05_000_04:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_04Laz', 0, , , 0, false);
SRC_05_000_05:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_05Jor', 0, , , 0, false);
SRC_05_000_06:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_06Laz', 0, , , 0, false);
SRC_05_000_07:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_07Jor', 0, , , 0, false);
SRC_05_000_08:
    Talk(Sound'SCX_Voice_05Displace.Play_SRC_05_000_08Laz', 0, , , 0, false);
    EndConversation(false);
    End();
VIPNear:
    Log("Sam near VIP convo");
    ChangeVariableValue(V05_Displace01(Level.VarObject).VIPProximity, 1, PEDVMT_SetTo);
    End();
VIPFar:
    Log("Sam not near VIP convo");
    ChangeVariableValue(V05_Displace01(Level.VarObject).VIPProximity, 0, PEDVMT_SetTo);
    End();
PEDEnd:
    End();
}

