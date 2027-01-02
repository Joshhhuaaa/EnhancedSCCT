//=============================================================================
// P_11_KokuboSosho_GSDFAttacks
//=============================================================================
class P_11_KokuboSosho_GSDFAttacks extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_11KokuboSosho.uax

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
        if (P.name == 'EAIGenericNPC43')
            Members[1] = P.controller;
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
    Log("This pattern handles the overheard battle between the GSDF and the ISDF.");
MilestoneGSDFAttacks:
    Log("Start of the GSDF pattern.");
    ChangeVariableValue(V11_KokuboSosho(Level.VarObject).GSDFaccessed, 1, PEDVMT_SetTo);
    DisableMessages(true, true);
    Sleep(5);
    RemoveObjectiveFromMission("Laptop", PSOS_Completed);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_11KokuboSosho.Play_Seq_SPC_11_010', 1, , , 0, false);
    EndConversation(false);
    SendPatternEvent('War', 'MilestoneBWarRoomEvent');
    End();
SearchLightThis:
    Log("SearchLightThis");
    Sleep(1);
    Jump('SearchLightThis');
    End();
PEDEnd:
    End();
}

