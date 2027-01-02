//=============================================================================
// P_01_Panama_Lounge
//=============================================================================
class P_01_Panama_Lounge extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_CHANGED_MALFUNCTIONING:
            if (TriggerActor == Members[1])
                EventJump('BodyGuardInterrogation');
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
        if (P.name == 'EPanamianSoldier11')
            Members[1] = P.controller;
        if (P.name == 'EPanamianSoldier8')
            Members[2] = P.controller;
        if (P.name == 'EPanamianSoldier9')
            Members[3] = P.controller;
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
DesactivateLasersFishRoom:
    Log("P_01_Panama_Lounge****************************(Label)*******DesactivateLasersFishRoom");
    Sleep(20);
    End();
PEDEnd:
    End();
}

