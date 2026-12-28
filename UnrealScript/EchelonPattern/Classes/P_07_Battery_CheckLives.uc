//=============================================================================
// P_07_Battery_CheckLives
//=============================================================================
class P_07_Battery_CheckLives extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int GrimAlreadyWarnedSam;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('TechnicianDies');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('TechnicianDies');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "GrimAlreadyWarnedSam =" @ GrimAlreadyWarnedSam $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanTechnician7')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    GrimAlreadyWarnedSam = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("CHECK TECHNICIANCIAN'S LIFE");
TechnicianDies:
    CheckVariables(V07_Battery(Level.VarObject).SamHeardCriticalSpeech, PEDOT_Equal, 1, 'EndThisPattern');
    CheckVariables(GrimAlreadyWarnedSam, PEDOT_Equal, 1, 'EndThisPattern');
    ChangeVariableValue(GrimAlreadyWarnedSam, 1, PEDVMT_SetTo);
    SendPatternEvent('Communications', 'TechDies');
EndThisPattern:
    End();
PEDEnd:
    End();
}

