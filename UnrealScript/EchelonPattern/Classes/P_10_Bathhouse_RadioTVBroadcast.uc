//=============================================================================
// P_10_Bathhouse_RadioTVBroadcast
//=============================================================================
class P_10_Bathhouse_RadioTVBroadcast extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_Silence.uax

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
StartTVRadioBroadcastPattern:
    Log("");
BC_HeadlinesNews:
    Log("");
    End();
PEDEnd:
    End();
}

