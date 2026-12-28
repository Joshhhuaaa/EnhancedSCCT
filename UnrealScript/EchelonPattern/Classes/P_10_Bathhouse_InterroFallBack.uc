//=============================================================================
// P_10_Bathhouse_InterroFallBack
//=============================================================================
class P_10_Bathhouse_InterroFallBack extends EPattern;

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
    Log("This pattern handles the interrogation of the guard patrolling in the private baths.");
    CheckVariables(InterrogationPlayed, PEDOT_Equal, 1, 'InterrogateGuardLoops');
    ChangeVariableValue(InterrogationPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_02Jor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_04Jor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_06Jor', 1, , , 0, false);
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_InterroFallBack", "Note_0013L");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_08Jor', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateGuardLoops:
    Log("Loops randomly when Sam keeps interrogating the guard.");
    JumpRandom('InterrogateCivilian01LoopA', 0.34, 'InterrogateCivilian01LoopB', 0.67, 'InterrogateCivilian01LoopC', 1.00, , , ,);
InterrogateGuardLoopA:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_09Jor', 1, , , 0, false);
    EndConversation(false);
InterrogateGuardLoopB:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_10Jor', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateGuardLoopC:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_100_11Jor', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

