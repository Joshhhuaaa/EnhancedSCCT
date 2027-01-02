//=============================================================================
// P_09_SeoulTwo_Imprison_Com
//=============================================================================
class P_09_SeoulTwo_Imprison_Com extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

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
        if (P.name == 'ESouthKoreanSoldier5')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier11')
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
    Log("this sets up the executions and controls all prisoner scene");
prison_speech:
    Log("this plays the speech");
    Sleep(4);
    End();
    BeginConversation(TR_CONVERSATION, 2);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0001L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_01Jhe', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0002L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_02Ho', 2, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0003L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_03Jhe', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0006L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_04Ho', 2, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0007L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_05Jhe', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0010L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_06Ho', 2, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0011L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_07Jhe', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0012L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_08Ho', 2, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0013L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_09Jhe', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0014L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_10Ho', 2, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0015L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_11Jhe', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Imprison_Com", "Speech_0016L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_CNV_09_020_12Ho', 2, 0, , 0, false);
    SendPatternEvent('Mrkt2_com', 'propaganda');
    EndConversation(false);
    End();
PEDEnd:
    End();
}

