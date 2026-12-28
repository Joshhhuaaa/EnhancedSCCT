//=============================================================================
// P_10_Bathhouse_InterroRestaurant
//=============================================================================
class P_10_Bathhouse_InterroRestaurant extends EPattern;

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
    Log("This patternr handles the interrogation of a guard in the restaurant area. It only triggers once independantly of wich guard is interrogated.");
    CheckVariables(InterrogationPlayed, PEDOT_Equal, 1, 'InterrogateGuardLoops');
    ChangeVariableValue(InterrogationPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_030_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_030_02Zre', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_030_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_030_06Zre', 1, , , 0, false);
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_InterroRestaurant", "Note_0014L");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_030_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_030_08Zre', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateGuardLoops:
    Log("");
    JumpRandom('InterrogateGuardLoopA', 0.50, 'InterrogateGuardLoopB', 1.00, , , , , ,);
InterrogateGuardLoopA:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_030_09Zre', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateGuardLoopB:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_030_10Zre', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

