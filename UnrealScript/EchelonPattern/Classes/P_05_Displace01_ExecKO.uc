//=============================================================================
// P_05_Displace01_ExecKO
//=============================================================================
class P_05_Displace01_ExecKO extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int KOCommHeard;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('ExecKOd');
            else if (TriggerActor == Members[2])
                EventJump('PolGrabbed');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "KOCommHeard =" @ KOCommHeard $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceExecutive0')
            Members[1] = P.controller;
        if (P.name == 'EPolitician0')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    KOCommHeard = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern forwards to the appropriate convo if the executive is KOd");
ExecKOd:
    Log("Forward to DHackSequence pattern");
    CheckVariables(KOCommHeard, PEDOT_Equal, 1, 'KOCommHeard');
    Sleep(2);
    ChangeVariableValue(KOCommHeard, 1, PEDVMT_SetTo);
    SendPatternEvent('DHack', 'ExecKOd');
KOCommHeard:
    End();
PEDEnd:
    End();
}

