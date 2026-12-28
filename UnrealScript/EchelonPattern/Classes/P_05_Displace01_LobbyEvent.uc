//=============================================================================
// P_05_Displace01_LobbyEvent
//=============================================================================
class P_05_Displace01_LobbyEvent extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int LobbyExecPolConvoNPC;
var int LobbyExecPolConvoSam;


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

    strOutput = strOutput @ "LobbyExecPolConvoNPC =" @ LobbyExecPolConvoNPC $ "LINE_BREAK";
    strOutput = strOutput @ "LobbyExecPolConvoSam =" @ LobbyExecPolConvoSam $ "LINE_BREAK";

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
    LobbyExecPolConvoNPC = 0;
    LobbyExecPolConvoSam = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern will manage any events that take place in the Lobby area.");
LobbyExecPolMezzPause:
    Log("The executive and politician have reache dthe pause point on the mezzanine");
    ChangeObjectiveBeaconStatus("LaptopLocation", true, 2, "", false);
    SendUnrealEvent('LobbyExecPolMezzPauseTrig', 'Deactivate');
    ResetGoals(1, '');
    ResetGoals(2, '');
    ChangeVariableValue(LobbyExecPolConvoNPC, 1, PEDVMT_SetTo);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(-2595.350830, -4607.187012, -1008.000000), , 'LobbyMezzPause', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    Goal_Default(2, GOAL_Wait, '666', 1, Vect(-2420.402832, -4607.985352, -1011.979492), , 'PolPausePointMezz', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, LobbyExecPolConvoNPC, LobbyExecPolConvoSam, 0, 0, 1, 1, 0, 0, 'LobbyMezzExecPolConvo');
    End();
LobbyExecPolConvoSamArrived:
    Log("The player is near the pause point on the mezzanine where the executive and politician have a convo");
    ChangeVariableValue(LobbyExecPolConvoSam, 1, PEDVMT_SetTo);
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, LobbyExecPolConvoNPC, LobbyExecPolConvoSam, 0, 0, 1, 1, 0, 0, 'LobbyMezzExecPolConvo');
    End();
LobbyMezzExecPolConvo:
    Log("The executive and politician have a conversation as Sam approaches them on the mezzanine.");
    SendPatternEvent('LobbyMezzConvo', 'LobbyMezzExecPolConvo');
    End();
BreakGlassA:
    Log("Glass A has been broken. GE is disabled");
    TriggerDynamicEvent('EGlassA');
    End();
BreakGlassB:
    Log("Glass B has been broken. GE is disabled");
    TriggerDynamicEvent('EGlassB');
    End();
BreakGlassC:
    Log("Glass C has been broken. GE is disabled");
    TriggerDynamicEvent('EGlassC');
    End();
PEDEnd:
    End();
}

