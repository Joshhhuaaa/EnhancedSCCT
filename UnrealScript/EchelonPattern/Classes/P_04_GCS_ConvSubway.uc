//=============================================================================
// P_04_GCS_ConvSubway
//=============================================================================
class P_04_GCS_ConvSubway extends EPattern;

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
        if (P.name == 'ENorthKoreanSoldier14')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier15')
            Members[2] = P.controller;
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
SubwayConversation:
    Log("2 Npc talk in the subway station.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_030_01Jin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_030_02Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_030_03Jin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_030_04Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_030_05Jin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_030_06Jun', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

