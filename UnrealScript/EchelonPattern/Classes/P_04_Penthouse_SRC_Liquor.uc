//=============================================================================
// P_04_Penthouse_SRC_Liquor
//=============================================================================
class P_04_Penthouse_SRC_Liquor extends EPattern;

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
        if (P.name == 'EDisplaceSoldier3')
            Members[1] = P.controller;
        if (P.name == 'EAIGenericNPC16')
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
    Log("This pattern deals with a side routine conversation between 2 Displace guards");
Dial_Liquor:
    Log("*********************** Dial about liquor is launched *****************");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_SRC_Liquor", "Speech_0001L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_030_01Pet', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_Liquor", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_030_02Sla', 2, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_Liquor", "Speech_0003L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_030_03Pet', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_Liquor", "Speech_0004L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_030_04Sla', 2, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_Liquor", "Speech_0005L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_030_05Pet', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

