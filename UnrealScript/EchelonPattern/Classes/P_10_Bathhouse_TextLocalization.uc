//=============================================================================
// P_10_Bathhouse_TextLocalization
//=============================================================================
class P_10_Bathhouse_TextLocalization extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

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
TextLocalization:
    Log("This pattern contains some of the text that are not in the map already.");
SideRoutineConversations:
    Log("Side Routine Conversations");
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0002L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_010_01Jor', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0003L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_010_02Laz', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0004L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_010_03Jor', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0005L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_010_04Laz', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0006L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_010_05Jor', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0007L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_010_06Laz', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0008L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_010_07Jor', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0009L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_010_08Laz', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0010L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_010_09Jor', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0011L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_010_10Laz', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0012L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_030_01Sla', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0013L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_030_02Pet', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0014L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_030_03Sla', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0015L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_030_04Pet', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0016L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_030_05Sla', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0017L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_030_06Pet', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0018L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_030_07Sla', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0019L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_030_08Pet', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0020L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_040_01Pet', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0021L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_040_02Sla', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0022L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_040_03Pet', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0023L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_040_04Sla', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0024L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_040_05Pet', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0025L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_040_06Sla', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0026L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_040_07Pet', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0027L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_040_08Sla', 0, 0, , 0, false);
    Speech(Localize("P_10_Bathhouse_TextLocalization", "Speech_0028L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_SRC_10_040_09Pet', 0, 0, , 0, false);
RoofSequences:
    Log("Roof sequence");
ShetlandFight:
    Log("");
PlayerNotes:
    Log("Player note.");
    End();
PEDEnd:
    End();
}

