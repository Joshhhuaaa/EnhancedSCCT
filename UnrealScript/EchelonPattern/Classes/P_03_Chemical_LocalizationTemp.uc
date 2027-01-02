//=============================================================================
// P_03_Chemical_LocalizationTemp
//=============================================================================
class P_03_Chemical_LocalizationTemp extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_53Chemical.uax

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
LocalizationTempText:
    Log("");
PlayerNotes:
    Log("Player notes");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0001L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0002L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0003L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0004L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0005L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0006L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0007L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0008L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0009L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0010L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0011L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0012L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0013L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0014L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0015L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0016L");
    AddNote("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "Note_0017L");
MissileBoatChat:
    Log("MissileBoatChat");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_LocalizationTemp", "Speech_0018L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_CNV_53_040_01Ho', 1, 0, , 0, false);
    Speech(Localize("P_03_Chemical_LocalizationTemp", "Speech_0019L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_CNV_53_040_02Zan', 1, 0, , 0, false);
    Speech(Localize("P_03_Chemical_LocalizationTemp", "Speech_0020L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_CNV_53_040_03Ho', 1, 0, , 0, false);
    Speech(Localize("P_03_Chemical_LocalizationTemp", "Speech_0021L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_CNV_53_040_04Zan', 1, 0, , 0, false);
    EndConversation(false);
    End();
Briefings:
    Log("Briefings");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_LocalizationTemp", "Speech_0022L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_BRF_53_000_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
News_01:
    Log("News_01");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_LocalizationTemp", "Speech_0023L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_BRF_53_000_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
News_02:
    Log("News_02");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_03_Chemical_LocalizationTemp", "Speech_0024L", "Localization\\P_03_ChemBunker"), Sound'SCX_Voice_53Chemical.Play_BRF_53_000_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("");
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "POPUPMESSAGE_0026", false, true);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "POPUPMESSAGE_0027", false, true);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "POPUPMESSAGE_0028", false, true);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "POPUPMESSAGE_0029", false, true);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "POPUPMESSAGE_0030", false, true);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "POPUPMESSAGE_0031", false, true);
    PopUpMessage("Localization\\P_03_ChemBunker", "P_03_Chemical_LocalizationTemp", "POPUPMESSAGE_0032", false, true);
    End();
PEDEnd:
    End();
}

