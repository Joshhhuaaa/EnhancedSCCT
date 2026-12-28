//=============================================================================
// P_10_Bathhouse_CheckCiviliansDeath
//=============================================================================
class P_10_Bathhouse_CheckCiviliansDeath extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int DeathCounter;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            EventJump('StartCheckCiviliansDeathPattern');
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

    strOutput = strOutput @ "DeathCounter =" @ DeathCounter $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EJapaneseServant3')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseServant0')
            Members[2] = P.controller;
        if (P.name == 'EJapaneseServant2')
            Members[3] = P.controller;
        if (P.name == 'EJapaneseServant1')
            Members[4] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    DeathCounter = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartCheckCiviliansDeathPattern:
    Log("This pattern handls the checking for civilians casualties.");
IncreaseDeathCount:
    Log("");
    ChangeVariableValue(DeathCounter, 1, PEDVMT_IncreaseBy);
    CheckVariables(DeathCounter, PEDOT_Equal, 1, 'OneCivilianKilled');
    CheckVariables(DeathCounter, PEDOT_Equal, 2, 'TwoCiviliansKilled');
    CheckVariables(DeathCounter, PEDOT_GreaterThen, 2, 'StopCheckCiviliansDeathPattern');
OneCivilianKilled:
    Log("");
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_KillFirstCivilian');
    End();
TwoCiviliansKilled:
    Log("");
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).SamKiller, 1, PEDVMT_SetTo);
    ChangeVariableValue(V10_Bathhouse(Level.VarObject).ComSummaryModeActive, 1, PEDVMT_SetTo);
    SendPatternEvent('P_10_Bathhouse_Communications', 'Com_KillSecondCivilian');
    End();
StopCheckCiviliansDeathPattern:
    Log("This pattern handls the checking for civilians casualties.");
    End();
PEDEnd:
    End();
}

