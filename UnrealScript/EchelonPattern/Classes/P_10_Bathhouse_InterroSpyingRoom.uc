//=============================================================================
// P_10_Bathhouse_InterroSpyingRoom
//=============================================================================
class P_10_Bathhouse_InterroSpyingRoom extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int InterrogationPlayed;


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

    strOutput = strOutput @ "InterrogationPlayed =" @ InterrogationPlayed $ "LINE_BREAK";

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
    InterrogationPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartInterrogateGuard:
    Log("This pattern handles the interrogation of one of the ISDF soldier located in the spying room.");
    CheckVariables(InterrogationPlayed, PEDOT_Equal, 1, 'InterrogateISDFLoops');
    ChangeVariableValue(InterrogationPlayed, 1, PEDVMT_SetTo);
    SendPatternEvent('P_10_Bathhouse_Objectives', 'SecondaryObjectiveCompleted');
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_060_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_060_02Hir', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_060_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_060_04Hir', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_060_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_060_06Hir', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_060_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
InterrogateISDFLoops:
    Log("");
    JumpRandom('InterrogateISDFLoopA', 0.50, 'InterrogateISDFLoopB', 1.00, , , , , ,);
InterrogateISDFLoopA:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_060_08Hir', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateISDFLoopB:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_060_09Hir', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

