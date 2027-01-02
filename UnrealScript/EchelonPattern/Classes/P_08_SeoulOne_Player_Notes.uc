//=============================================================================
// P_08_SeoulOne_Player_Notes
//=============================================================================
class P_08_SeoulOne_Player_Notes extends EPattern;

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
    Log("Seoul One Player Notes");
Note01:
    Log("(Player_Notes) => GDN_08_000_10: The data drives are located in the switching room of the NDT building.");
    Log("In HQcom, after Lambert first speech");
    AddNote("Localization\\P_08_SeoulOne", "P_08_SeoulOne_Player_Notes", "Note_0001L");
    End();
Note02:
    Log("(Player_Notes) => GDN_08_000_12: Watch out for innocent looking booby traps");
    Log("In HQcom, after Redding first speech");
    AddNote("Localization\\P_08_SeoulOne", "P_08_SeoulOne_Player_Notes", "Note_0002L");
    End();
Note03:
    Log("(Player_Notes) => GDN_08_000_13: Medical supplies are located in the washroom of the NDT building");
    Log("NOT IMPLEMENTED");
    AddNote("Localization\\P_08_SeoulOne", "P_08_SeoulOne_Player_Notes", "Note_0003L");
    End();
Note04:
    Log("(Player_Notes) => GDN_08_000_14: The only way to the roof of the building is via the elevator");
    Log("In HQcom, after Grimsdottir's speech");
    AddNote("Localization\\P_08_SeoulOne", "P_08_SeoulOne_Player_Notes", "Note_0004L");
    End();
Note05:
    Log("(Player_Notes) => GDN_08_000_15: The key code for the switching room doors is 0815");
    Log("NOT IMPLEMENTED. Surely useless since the door, once hacked, stay open.");
    AddNote("Localization\\P_08_SeoulOne", "P_08_SeoulOne_Player_Notes", "Note_0005L");
    End();
PEDEnd:
    End();
}

