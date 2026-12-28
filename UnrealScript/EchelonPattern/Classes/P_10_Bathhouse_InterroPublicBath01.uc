//=============================================================================
// P_10_Bathhouse_InterroPublicBath01
//=============================================================================
class P_10_Bathhouse_InterroPublicBath01 extends EPattern;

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
StartInterrogateDisplaceGuard:
    Log("Triggered when Sam grabs the guard in the main public bath.");
    CheckVariables(InterrogationPlayed, PEDOT_Equal, 1, 'InterrogateDisplaceGuardLoops');
    ChangeVariableValue(InterrogationPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_090_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_090_02Igo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_090_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_090_04Igo', 1, , , 0, false);
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_InterroPublicBath01", "Note_0014L");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_090_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_090_06Igo', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_090_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_090_08Igo', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateDisplaceGuardLoops:
    Log("");
    JumpRandom('InterrogateDisplaceGuardLoopA', 0.50, 'InterrogateDisplaceGuardLoopB', 1.00, , , , , ,);
InterrogateDisplaceGuardLoopA:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_090_09Igo', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateDisplaceGuardLoopB:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_090_10Igo', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

