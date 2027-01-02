//=============================================================================
// P_10_Bathhouse_ComSummaries
//=============================================================================
class P_10_Bathhouse_ComSummaries extends EPattern;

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
    Log("This pattern contains all the communication summaries.");
Sum_BathhouseInfiltration:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0001L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_99Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_KillFirstCivilian:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0002L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_98Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_KillSecondCivilian:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0003L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_000_97Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_DisplaceBodyguards:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0004L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_010_99Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_ManagerOffice:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0005L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_99Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_LockerRoom_OBJ_10_P_10_NO:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0006L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_98Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_PrivateBaths_SpyingRoomNotFound:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0007L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_97Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_PrivateBaths_NoSpyingRoom_K:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0017L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_97Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_SpyingRoom_OBJ_10_P_10_YES:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0008L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_96Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_SpyingRoom_OBJ_10_P_10_YES_K:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0009L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_88Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_SpyingRoom_OBJ_10_P_10_NO:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0010L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_95Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_SpyingRoom_OBJ_10_P_10_NO_K:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0011L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_020_87Lam', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_HackOwnerCompSpiesFound:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0012L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_99Gri', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_HackOwnerCompSpiesFound_K:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0013L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_89Gri', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_HackOwnerCompSpiesNotFound:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0014L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_98Gri', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_HackOwnerCompSpiesNotFound_K:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0015L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_100_88Gri', 0, 0, , 0, false);
    EndConversation(false);
    End();
Sum_HackShetlandLaptop:
    Log("");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_10_Bathhouse_ComSummaries", "Speech_0016L", "Localization\\P_10_Bathhouse"), Sound'SCX_Voice_10Bathhouse.Play_COM_10_110_99Gri', 0, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

