//=============================================================================
// P_07_Battery_ConvoGarage
//=============================================================================
class P_07_Battery_ConvoGarage extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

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
        if (P.name == 'ENorthKoreanTechnician1')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanTechnician0')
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
ConvoGarage:
    Log("This is a coversation between the two guards doing inventory in the garage.");
    CheckAlertLevel(0, 'EndHere');
    CheckAlertLevel(1, 'EndHere');
    CheckAlertLevel(2, 'EndHere');
    CheckAlertLevel(3, 'EndHere');
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_060_01Ho', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_060_02Fen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_060_03Ho', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_060_04Fen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_060_05Ho', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_060_06Fen', 2, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_CNV_07_060_07Ho', 1, , , 0, false);
    EndConversation(false);
EndHere:
    End();
PEDEnd:
    End();
}

