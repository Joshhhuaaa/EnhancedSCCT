//=============================================================================
// P_10_Bathhouse_InterroPrivateVent
//=============================================================================
class P_10_Bathhouse_InterroPrivateVent extends EPattern;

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
    Log("This pattern handles the interrogation of the guard inspecting the vent in the private baths.");
    CheckVariables(InterrogationPlayed, PEDOT_Equal, 1, 'InterrogateGuardLoops');
    ChangeVariableValue(InterrogationPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_110_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_110_02Lou', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_110_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_110_04Lou', 1, , , 0, false);
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_InterroPrivateVent", "Note_0013L");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_110_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_110_06Lou', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_110_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_110_08Lou', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateGuardLoops:
    Log("Loops randomly when Sam keeps interrogating the guard.");
    JumpRandom('InterrogateGuardLoopA', 0.50, 'InterrogateGuardLoopB', 1.00, , , , , ,);
InterrogateGuardLoopA:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_110_09Lou', 1, , , 0, false);
    EndConversation(false);
InterrogateGuardLoopB:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_110_10Lou', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

