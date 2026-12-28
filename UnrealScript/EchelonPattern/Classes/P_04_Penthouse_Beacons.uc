//=============================================================================
// P_04_Penthouse_Beacons
//=============================================================================
class P_04_Penthouse_Beacons extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int Old_building_Visited;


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

    strOutput = strOutput @ "Old_building_Visited =" @ Old_building_Visited $ "LINE_BREAK";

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
    Old_building_Visited = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This Pattern deals with all the beacons of the map that will be revealed during the game");
Panic_Room:
    Log("*************** Beacon of the Panic Room  revealed *****************");
    ChangeObjectiveBeaconStatus("PanicRoom", true, , "", false);
    End();
Old_Building:
    Log("*************** Beacon of the Server Building  revealed *****************");
    CheckVariables(Old_building_Visited, PEDOT_Equal, 1, 'End');
    ChangeVariableValue(Old_building_Visited, 1, PEDVMT_SetTo);
    CheckVariables(V04_Penthouse(Level.VarObject).PO2done, PEDOT_Equal, 1, 'End');
    ChangeObjectiveBeaconStatus("Displace", true, , "", false);
    End();
Dvorak:
    Log("*************** Beacon of the Dvorak revealed *****************");
    ChangeObjectiveBeaconStatus("Find_Dvorak", true, , "", false);
End:
    End();
Door_Code:
    Log("****************** Door Code found ****************");
    SendUnrealEvent('EKeyPadServer', 'event_ShowCode');
    AddNote("Localization\\P_04_Penthouse", "P_04_Penthouse_Beacons", "Note_0001L");
    End();
PEDEnd:
    End();
}

