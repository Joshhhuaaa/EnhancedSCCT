//=============================================================================
// P_08_SeoulOne_Briefings_Texts
//=============================================================================
class P_08_SeoulOne_Briefings_Texts extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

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
    Log("This is all mission briefings texts");
Lambert_briefing:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_Briefings_Texts", "Speech_0001L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_BRF_08_000_01Lam', 1, 0, , 0, false);
    EndConversation(false);
Grimsdottir_briefing:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_Briefings_Texts", "Speech_0002L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_BRF_08_000_02Gri', 1, 0, , 0, false);
    EndConversation(false);
Redding_briefing:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_Briefings_Texts", "Speech_0003L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_BRF_08_000_03Red', 1, 0, , 0, false);
    EndConversation(false);
Secretary_Mason_briefing:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_Briefings_Texts", "Speech_0004L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_BRF_08_000_04Mas', 1, 0, , 0, false);
    EndConversation(false);
THE_END_Briefings_Texts:
    End();
PEDEnd:
    End();
}

