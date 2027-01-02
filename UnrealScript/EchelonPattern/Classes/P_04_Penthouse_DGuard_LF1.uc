//=============================================================================
// P_04_Penthouse_DGuard_LF1
//=============================================================================
class P_04_Penthouse_DGuard_LF1 extends EPattern;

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
        if (P.name == 'EDisplaceSoldier0')
            Members[1] = P.controller;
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
    Log("This label deals with the special events sent to the displace guard on the balcony of the area in work.");
Teleport:
    Log("***************** Displace guard teleported *********************");
    Teleport(1, 'EInfoPoint_teleport', false, false,);
    End();
PEDEnd:
    End();
}

