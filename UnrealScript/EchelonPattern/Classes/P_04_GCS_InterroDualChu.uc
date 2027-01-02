//=============================================================================
// P_04_GCS_InterroDualChu
//=============================================================================
class P_04_GCS_InterroDualChu extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_54GSC.uax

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
        if (P.name == 'EAIGenericNPC24')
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
    Log("This Pattern is for the infected Soldier behaviors.");
NearToilet:
    Log("When player opens the bathroom door.");
    SendPatternEvent('P_04_GCS_BathroomSoldier', 'StopAll');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_050_02Min', 1, , , 0, false);
    EndConversation(false);
    SendPatternEvent('P_04_GCS_BathroomSoldier', 'StartPuking');
    End();
PlayerInToilet:
    Log("Activates when the player enters the bathroom");
    SendPatternEvent('P_04_GCS_BathroomSoldier', 'StopAll');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , 1, , , , , true, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_050_01Min', 1, , , 0, false);
    EndConversation(true);
    SendPatternEvent('P_04_GCS_BathroomSoldier', 'StartPuking');
    End();
PEDEnd:
    End();
}

