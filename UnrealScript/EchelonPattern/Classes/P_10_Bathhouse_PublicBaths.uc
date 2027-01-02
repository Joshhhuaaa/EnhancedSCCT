//=============================================================================
// P_10_Bathhouse_PublicBaths
//=============================================================================
class P_10_Bathhouse_PublicBaths extends EPattern;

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
StartPublicBathsPattern:
    Log("");
    SendPatternEvent('P_10_Bathhouse_FlashingNeon', 'StartFlashingNeonPattern');
    End();
StopPublicBathsPattern:
    Log("");
    SendPatternEvent('P_10_Bathhouse_FlashingNeon', 'StopFlashingNeonPattern');
    End();
PEDEnd:
    End();
}

