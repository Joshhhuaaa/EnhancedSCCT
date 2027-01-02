//=============================================================================
// P_04_GCS_ConvEnding
//=============================================================================
class P_04_GCS_ConvEnding extends EPattern;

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
        if (P.name == 'ENorthKoreanElite7')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanElite6')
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
EndingConversation:
    Log("2 Npc talk at the end of the map.");
    JumpRandom('VariantA', 0.50, 'VariantB', 1.00, , , , , ,);
VariantA:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_040_01Wen', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_040_02Yua', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_040_03Wen', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_040_04Yua', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_040_05Wen', 1, , , 0, false);
    EndConversation(false);
    End();
VariantB:
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_040_06Wen', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_040_07Yua', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_040_08Wen', 1, , , 0, false);
    Talk(Sound'SCX_Voice_54GSC.Play_CNV_54_040_09Yua', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

