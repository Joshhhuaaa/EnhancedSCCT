//=============================================================================
// P_06_Hokkaido_LicencePlates
//=============================================================================
class P_06_Hokkaido_LicencePlates extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            EventJump('OUT');
            break;
        case AI_UNCONSCIOUS:
            EventJump('OUT');
            break;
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
        if (P.name == 'EDisplaceSoldier2')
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
    Log("This pattern deals with the licence plate that must be hidden when the guard is leaning against the truck");
IN:
    Log("");
    CheckNPCState(1, 'OUT', NPCState_Dead);
    CheckNPCState(1, 'OUT', NPCState_Unconscious);
    SendUnrealEvent('EAIVolumelicenceBlok', 'Activate');
    Sleep(2);
OUT:
    Log("");
    SendUnrealEvent('EAIVolumelicenceBlok', 'DeActivate');
    End();
PEDEnd:
    End();
}

