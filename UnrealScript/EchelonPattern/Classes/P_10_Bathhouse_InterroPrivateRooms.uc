//=============================================================================
// P_10_Bathhouse_InterroPrivateRooms
//=============================================================================
class P_10_Bathhouse_InterroPrivateRooms extends EPattern;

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
StartInterrogateCleanerServant:
    Log("Triggered when Sam grab the cleaning servant upstairs in the private rooms.");
    CheckVariables(InterrogationPlayed, PEDOT_Equal, 1, 'InterrogateCleaningServantLoops');
    SendUnrealEvent('EKeyPad_PrivateRooms_OwnersOffice', 'EVENT_ShowCode');
    ChangeVariableValue(InterrogationPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_150_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_150_02Suj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_150_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_150_04Suj', 1, , , 0, false);
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_InterroPrivateRooms", "Note_0015L");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_150_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_150_06Suj', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_150_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_150_08Suj', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateCleaningServantLoops:
    Log("Loops randomly when Sam keeps interrogating the servant.");
    JumpRandom('InterrogateCleaningServantLoopA', 0.50, 'InterrogateCleaningServantLoopB', 1.00, , , , , ,);
InterrogateCleaningServantLoopA:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_150_09Suj', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateCleaningServantLoopB:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_150_10Suj', 1, , , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_10_Bathhouse", "P_10_Bathhouse_InterroPrivateRooms", "Note_0016L");
    End();
PEDEnd:
    End();
}

