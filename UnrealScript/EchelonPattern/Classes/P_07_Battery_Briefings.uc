//=============================================================================
// P_07_Battery_Briefings
//=============================================================================
class P_07_Battery_Briefings extends EPattern;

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
        if (P.name == 'ELambert0')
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
    Log("BRIEFINGS");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_07_Battery_Briefings", "Speech_0001L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_BRF_07_000_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Briefings", "Speech_0002L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_BRF_07_000_02Gri', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Briefings", "Speech_0003L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_BRF_07_000_03Red', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Briefings", "Speech_0004L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_BRF_07_000_04Mas', 1, 0, , 0, false);
    Speech(Localize("P_07_Battery_Briefings", "Speech_0005L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_BRF_07_000_05Oto', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

