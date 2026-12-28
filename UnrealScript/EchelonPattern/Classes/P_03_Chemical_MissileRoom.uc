//=============================================================================
// P_03_Chemical_MissileRoom
//=============================================================================
class P_03_Chemical_MissileRoom extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int MissileRoomConversationAborted;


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

    strOutput = strOutput @ "MissileRoomConversationAborted =" @ MissileRoomConversationAborted $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanScientist5')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanScientist4')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanElite4')
            Members[3] = P.controller;
        if (P.name == 'ENorthKoreanElite3')
            Members[4] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    MissileRoomConversationAborted = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartMissileRoomPattern:
    Log("This pattern handles the events related to the missile room area.");
    SendPatternEvent('P_03_Chemical_MissileRoomSleepG', 'StartMissileRoomSleepGPattern');
    End();
SecuritySetup:
    Log("");
    Teleport(3, 'EInfoPoint_MissileRoom_NKES01_Spawn', false, false,);
    Teleport(4, 'EInfoPoint_MissileRoom_NKES02_Spawn', false, false,);
    End();
WarHeadCode:
    Log("");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_MissileRoom", "Note_0001L");
    SendUnrealEvent('EKeyPad_Missile', 'EVENT_ShowCode');
    End();
StopMissileRoomPattern:
    Log("");
    CheckVariables(MissileRoomConversationAborted, PEDOT_Equal, 1, 'Abort');
    CheckVariables(V03_ChemBunker(Level.VarObject).MiisileRoomConversationPlayed, PEDOT_Equal, 0, 'Abort');
    ChangeVariableValue(MissileRoomConversationAborted, 1, PEDVMT_SetTo);
    SendPatternEvent('P_03_Chemical_MissileRoomChat01', 'StopMissileRoomChat01Pattern');
    Teleport(1, 'EInfoPoint_MissileRoom_Technician01_Hide', true, true,);
    Teleport(2, 'EInfoPoint_MissileRoom_Technician02_Hide', true, true,);
Abort:
    End();
PEDEnd:
    End();
}

