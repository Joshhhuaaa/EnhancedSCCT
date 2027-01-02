//=============================================================================
// P_04_Penthouse_SRC_NG1
//=============================================================================
class P_04_Penthouse_SRC_NG1 extends EPattern;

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
        if (P.name == 'EUSNationalGuardSoldier3')
            Members[1] = P.controller;
        if (P.name == 'EUSNationalGuardSoldier2')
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
    Log("This pattern deals with a side routine conversation between 2 National guards");
SRC_astronaut:
    Log("************************** SRC about astraunots is launched ********************");
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_04_Penthouse_SRC_NG1", "Speech_0001L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_010_01Jor', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_NG1", "Speech_0002L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_010_02Laz', 2, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_NG1", "Speech_0003L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_010_03Jor', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_NG1", "Speech_0004L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_010_04Laz', 2, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_NG1", "Speech_0005L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_010_05Jor', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_NG1", "Speech_0006L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_010_06Laz', 2, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_NG1", "Speech_0007L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_010_07Jor', 1, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_NG1", "Speech_0008L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_010_08Laz', 2, 0, , 0, false);
    Speech(Localize("P_04_Penthouse_SRC_NG1", "Speech_0009L", "Localization\\P_04_Penthouse"), Sound'SCX_Voice_04Penthouse.Play_SRC_04_010_09Jor', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

