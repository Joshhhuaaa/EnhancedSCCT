//=============================================================================
// P_04_Penthouse_Conversation_Park
//=============================================================================
class P_04_Penthouse_Conversation_Park extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_04Penthouse.uax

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
        if (P.name == 'EUSNationalGuardSoldier6')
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
    Log("This pattern deals with the dialog in the parkade");
Dial_Parkade:
    Log("***************************** Dial in the parkade is launched *********************");
    BeginConversation(TR_HEADQUARTER, 4, , , , , , , , , , , , , , true, false);
    Jump('voiture');
    Speech(Localize("P_04_Penthouse_Conversation_Park", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_CNV_04_000_04Dav', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Conversation_Park", "Speech_0004L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_CNV_04_010_01Joh', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Conversation_Park", "Speech_0005L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_CNV_04_010_02Gre', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Conversation_Park", "Speech_0006L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_CNV_04_010_03Joh', 1, 0, , 0, false);
voiture:
    Log("");
    Speech(Localize("P_04_Penthouse_Conversation_Park", "Speech_0007L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_CNV_04_010_04Gre', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Conversation_Park", "Speech_0008L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_CNV_04_010_05Joh', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Conversation_Park", "Speech_0009L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_CNV_04_010_07Joh', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_Conversation_Park", "Speech_0010L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_CNV_04_010_08Gre', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

