//=============================================================================
// P_05_Displace01_Emitters
//=============================================================================
class P_05_Displace01_Emitters extends EPattern;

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
City:
    Log("P_Emitter******************************(Label)**City******");
    SendUnrealEvent('Tour1_0');
    Sleep(0.5);
    SendUnrealEvent('Tour1_1');
    SendUnrealEvent('Tour2_0');
    Sleep(0.5);
    SendUnrealEvent('Tour1_2');
    SendUnrealEvent('Tour3_0');
    Sleep(0.5);
    SendUnrealEvent('Tour1_3');
    SendUnrealEvent('Tour4_0');
    Sleep(0.5);
    SendUnrealEvent('Tour1_4');
    SendUnrealEvent('Tour3_1');
    Sleep(0.5);
    SendUnrealEvent('Tour1_5');
    SendUnrealEvent('Tour2_1');
    Sleep(0.5);
    SendUnrealEvent('Tour1_6');
    Sleep(0.5);
    SendUnrealEvent('Tour1_7');
    SendUnrealEvent('Tour3_2');
    Sleep(0.5);
    SendUnrealEvent('Tour1_8');
    SendUnrealEvent('Tour4_1');
    Sleep(0.5);
    SendUnrealEvent('Tour1_9');
    SendUnrealEvent('Tour2_2');
    Sleep(0.5);
    SendUnrealEvent('Tour1_10');
    SendUnrealEvent('Tour3_3');
    Sleep(0.5);
    SendUnrealEvent('Tour1_11');
    SendUnrealEvent('Tour4_2');
    Sleep(0.5);
    SendUnrealEvent('Tour1_12');
    SendUnrealEvent('Tour3_4');
    Sleep(0.5);
    SendUnrealEvent('Tour1_13');
    SendUnrealEvent('Tour2_3');
    Sleep(0.5);
    SendUnrealEvent('Tour1_14');
    SendUnrealEvent('Tour4_3');
    Sleep(0.5);
    SendUnrealEvent('Tour4_4');
    End();
PEDEnd:
    End();
}

