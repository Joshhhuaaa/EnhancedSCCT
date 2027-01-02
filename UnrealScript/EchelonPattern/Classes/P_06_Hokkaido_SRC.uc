//=============================================================================
// P_06_Hokkaido_SRC
//=============================================================================
class P_06_Hokkaido_SRC extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax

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
    Log("This pattern handles all of the SRCs in the map");
SRC_06_000:
    Log("Two guards have a conversation about their stock portfolios.");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0001L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_01Wen', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0002L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_02Ana', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0003L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_03Wen', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0004L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_04Ana', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0005L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_05Wen', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0006L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_06Ana', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0007L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_07Wen', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0008L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_08Ana', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0009L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_09Wen', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0010L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_10Ana', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0011L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_000_11Wen', 1, 0, , 0, false);
    EndConversation(false);
    End();
SRC_06_010:
    Log("Two guards have a conversation about baseball");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0012L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_010_01Zar', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0013L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_010_02Pau', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0014L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_010_03Zar', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0015L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_010_04Pau', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0016L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_010_05Zar', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0017L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_010_06Pau', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0018L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_010_07Zar', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0019L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_010_08Pau', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0020L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_010_09Zar', 1, 0, , 0, false);
    EndConversation(false);
    End();
SRC_06_020:
    Log("Two guards have a conversation about the astronauts");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0021L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_020_01Jas', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0022L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_020_02Max', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0023L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_020_03Jas', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0024L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_020_04Max', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0025L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_020_05Jas', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0026L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_020_06Max', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0027L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_020_07Jas', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0028L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_020_08Max', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0029L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_020_09Jas', 1, 0, , 0, false);
    Speech(Localize("P_06_Hokkaido_SRC", "Speech_0030L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SRC_06_020_10Max', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

