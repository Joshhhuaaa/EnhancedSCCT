//=============================================================================
// P_09_SeoulTwo_Imprison
//=============================================================================
class P_09_SeoulTwo_Imprison extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int seung_out;
var int yeung_out;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[2])
                EventJump('seung_out');
            else if (TriggerActor == Members[1])
                EventJump('yueng_out');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[2])
                EventJump('seung_out');
            else if (TriggerActor == Members[1])
                EventJump('yueng_out');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "seung_out =" @ seung_out $ "LINE_BREAK";
    strOutput = strOutput @ "yeung_out =" @ yeung_out $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier13')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier12')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier11')
            Members[3] = P.controller;
        if (P.name == 'ESouthKoreanSoldier5')
            Members[4] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    seung_out = 0;
    yeung_out = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("this manages the prisoner scene");
prisoner_start:
    Log("starts prisoner sequence");
THeEndObjectives:
    Log("where patterns come to die. ");
    End();
PEDEnd:
    End();
}

