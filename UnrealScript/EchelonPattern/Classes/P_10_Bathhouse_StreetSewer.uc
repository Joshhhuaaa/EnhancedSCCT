//=============================================================================
// P_10_Bathhouse_StreetSewer
//=============================================================================
class P_10_Bathhouse_StreetSewer extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Sam.uax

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
StartPatterns_StreetSewer:
    Log("This pattern handles the start and stop of the patterns related to the Street / Sewer area.");
    SendPatternEvent('P_10_Bathhouse_NeonSign', 'StartNeonLightsPattern');
    SendPatternEvent('P_10_Bathhouse_TechnicianRepair', 'StartTechnicianRepairPattern');
    End();
StopPatterns_StreetSewer:
    Log("This pattern handles the start and stop of the patterns related to the Street / Sewer area.");
    SendPatternEvent('P_10_Bathhouse_NeonSign', 'StopNeonSignPattern');
    SendPatternEvent('P_10_Bathhouse_TechnicianRepair', 'StopTechnicianRepairPattern');
    End();
SewerContextualSamComment:
    Log("");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Env_Stinky', 0, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

