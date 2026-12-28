//=============================================================================
// P_02_Seoulthree_Jongcheck
//=============================================================================
class P_02_Seoulthree_Jongcheck extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int jongknocklampspeech;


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

    strOutput = strOutput @ "jongknocklampspeech =" @ jongknocklampspeech $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPolitician1')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    jongknocklampspeech = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
reactivvolume:
    Log("We reactivate Jong's game over volume");
    CheckVariables(V02_seoulthree(Level.VarObject).escape_jong_lamb_speech, PEDOT_Equal, 1, 'checkboatdisable');
    SendUnrealEvent('jong_escape_lambert_speech');
checkboatdisable:
    CheckVariables(V02_seoulthree(Level.VarObject).jong_boat_disabled, PEDOT_Equal, 1, 'noneedtoreactivate');
    ChangeVariableValue(V02_seoulthree(Level.VarObject).jong_volume_go_deact, 0, PEDVMT_SetTo);
    SendUnrealEvent('jong_boat_gameover');
noneedtoreactivate:
    Log("");
checkdeaduncon:
    Log("We check if jong is dead or unconscious( loop1 )");
    CheckNPCState(1, 'jongdead', NPCState_Dead);
    CheckNPCState(1, 'jonguncon', NPCState_Unconscious);
    CheckNPCState(1, 'jonguncon', NPCState_Grabbed);
    Sleep(0.5);
    Jump('checkdeaduncon');
    End();
jonguncon:
    Log("Jong is unconscious");
    CheckVariables(V02_seoulthree(Level.VarObject).jong_boat_disabled, PEDOT_Equal, 1, 'checklambknock');
    ChangeVariableValue(V02_seoulthree(Level.VarObject).jong_volume_go_deact, 1, PEDVMT_SetTo);
    SendUnrealEvent('jong_boat_gameover');
checklambknock:
    CheckVariables(jongknocklampspeech, PEDOT_Equal, 1, 'checkotherspeech');
    SendPatternEvent('LambertComms', 'jongknock');
    ChangeVariableValue(jongknocklampspeech, 1, PEDVMT_SetTo);
checkotherspeech:
    CheckVariables(V02_seoulthree(Level.VarObject).escape_jong_lamb_speech, PEDOT_Equal, 1, 'loop2');
    SendUnrealEvent('jong_escape_lambert_speech');
loop2:
    Log("loop 2");
    CheckNPCState(1, 'jongdead', NPCState_Dead);
    CheckNPCState(1, 'reactivvolume', NPCState_Default);
    Sleep(0.5);
    Jump('loop2');
    End();
jongdead:
    Log("Jong is dead");
    SendPatternEvent('LambertComms', 'jongdead');
    End();
PEDEnd:
    End();
}

