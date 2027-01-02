//=============================================================================
// P_07_Battery_Emitters
//=============================================================================
class P_07_Battery_Emitters extends EPattern;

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
Missile:
    Log("*************(label)*************Missile****************");
    SendUnrealEvent('MiseaFeu3');
    SendUnrealEvent('miseafeu1');
    SendUnrealEvent('MiseaFeu2');
    Sleep(0.1);
    SendUnrealEvent('Jason', 'Deactivate');
    SendUnrealEvent('smoke_inter_Haut');
    SendUnrealEvent('smoke_inter_bas');
    SendUnrealEvent('Fire');
    SendUnrealEvent('Noyau');
    SendUnrealEvent('Emitter');
    Sleep(1);
    SendUnrealEvent('Smoke_Air');
    Sleep(2);
    SendUnrealEvent('Emitter');
    SendUnrealEvent('miseafeu4');
    SendUnrealEvent('MiseaFeu6');
    End();
PEDEnd:
    End();
}

