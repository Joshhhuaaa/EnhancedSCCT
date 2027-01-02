//=============================================================================
// P_04_Penthouse_SRC_blackout
//=============================================================================
class P_04_Penthouse_SRC_blackout extends EPattern;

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
        if (P.name == 'EUSNationalGuardTechnician1')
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
    Log("This pattern deals with a side routine conversation between 2 national guards");
SRC_blackout:
    Log("************************* SRC about the blackout is launched *****************");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_SRC_blackout", "Speech_0003L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_020_01Ale', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_blackout", "Speech_0013L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_020_02Cas', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_blackout", "Speech_0007L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_020_03Ale', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_blackout", "Speech_0008L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_020_04Cas', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_blackout", "Speech_0010L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_020_05Ale', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_blackout", "Speech_0011L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_020_06Cas', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_blackout", "Speech_0012L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_020_07Ale', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

