//=============================================================================
// P_04_GCS_Timer
//=============================================================================
class P_04_GCS_Timer extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_54GSC.uax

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
        if (P.name == 'ELambert1')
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
TimerMetro:
    Log("When the agents haven't disarmed the last bomb.");
    Sleep(60);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_GCS_Timer", "Speech_0001L", "Localization\\P_04_GCS"), Sound'SCX_Voice_54GSC.Play_COM_54_010_11Lam', 1, 0, , 0, false);
    EndConversation(false);
    Sleep(60);
    SendPatternEvent('P_04_GCS_Objectives', 'BigFail');
EndThisPattern:
    End();
PEDEnd:
    End();
}

