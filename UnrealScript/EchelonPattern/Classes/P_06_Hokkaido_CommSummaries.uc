//=============================================================================
// P_06_Hokkaido_CommSummaries
//=============================================================================
class P_06_Hokkaido_CommSummaries extends EPattern;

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
        if (P.name == 'EAIGenericNPC15')
            Members[1] = P.controller;
        if (P.name == 'EJapaneseServant0')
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
    Log("All of the in-game summaries");
    Log("Briefings Starts");
Lambert:
    Log("Lambert");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0022L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_BRF_06_000_01Lam', 1, 0, , 0, false);
    End();
Grimsdottir:
    Log("Grimsdottir");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0023L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_BRF_06_000_02Gri', 1, 0, , 0, false);
    End();
Redding:
    Log("Redding");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0024L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_BRF_06_000_03Red', 1, 0, , 0, false);
    End();
Otomo:
    Log("Otomo");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0025L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_BRF_06_000_04Oto', 1, 0, , 0, false);
    End();
OdelA:
    Log("Odel first speech on TV");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0026L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SPC_06_000_01ODe', 1, 0, , 0, false);
    End();
OdelB:
    Log("Odel second speech on TV");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0027L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_SPC_06_000_03ODe', 1, 0, , 0, false);
    End();
    Log("Briefings Ends / Summaries Starts");
StartOBJ:
    Log("Lambert tells Sam about his starting objectives");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0001L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_010_99LAM', 1, 0, , 0, false);
    End();
Civilians:
    Log("Lambert warns Sam about the presence of civilians");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0002L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_020_99Lam', 1, 0, , 0, false);
    End();
CivilianKillA:
    Log("Lambert warns Sam about killing civilians");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0003L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_030_98Lam', 1, 0, , 0, false);
    End();
CivilianKillB:
    Log("Lambert warns Sam about killing civilians");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0004L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_030_99Lam', 1, 0, , 0, false);
    End();
BaseAlert_NOCIVS:
    Log("These summaries replace the comms if Sam has NOT killed civilians");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0006L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_040_99Lam', 1, 0, , 0, false);
    End();
KillShetland_CIVS:
    Log("Lambert tells Fisher to kill Shetland");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0007L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_050_89Lam', 1, 0, , 0, false);
    End();
KillShetland_NOCIVS:
    Log("Lambert tells Fisher to kill Shetland");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0008L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_050_99Lam', 1, 0, , 0, false);
    End();
ShetlandEscape_CIVS:
    Log("Lambert acknowledges Shetland's escape if Sam has killed civilians");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0009L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_040_99Lam', 1, 0, , 0, false);
    End();
ShetlandEscape_NOCIVS:
    Log("Lambert acknowledges Shetland's escape if Sam has NOT killed civilians");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0010L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_060_99Lam', 1, 0, , 0, false);
    End();
NedichDiedA:
    Log("Triggered when Sam kills Nedich at the helipad");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0011L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_98Lam', 1, 0, , 0, false);
    End();
NedichDiedB:
    Log("Triggered when Sam kills Nedich if NEITHER line CNV_06_000_05 or INT_06_000_30 has played");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0012L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_070_99Lam', 1, 0, , 0, false);
    End();
TeahouseApproach:
    Log("Triggered as Sam approaches the teahouse");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0013L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_080_99Lam', 1, 0, , 0, false);
    End();
MicCompleted:
    Log("Grimsdottir tells Sam he got all the mics.");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0014L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_100_99Gri', 1, 0, , 0, false);
    End();
ZherkezhiDies:
    Log("Grimsdottir talks to Sam after Zherkezhi dies.");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0015L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_BRF_06_000_02Gri', 1, 0, , 0, false);
    End();
LicencePlates_CIVS:
    Log("Redding tells Fisher how to ID Nedich if Sam has killed civilians");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0016L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_89Red', 1, 0, , 0, false);
    End();
LicencePlates_NOCIVS:
    Log("Redding tells Fisher how to ID Nedich if Sam has NOT killed civilians");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0017L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_98Red', 1, 0, , 0, false);
    End();
LicencePlatesDone:
    Log("Triggered once Sam scans the two license plates.");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0018L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_200_99Red', 1, 0, , 0, false);
    End();
AllPrimariesCompleted:
    Log("Triggered once Sam completes his primaries");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0019L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_98Red', 1, 0, , 0, false);
    End();
Extract_NotCompleted:
    Log("Triggered if Sam tries to extract before completing his objectives");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0020L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_COM_06_210_99Red', 1, 0, , 0, false);
    End();
OtomoBugs:
    Log("Otomo asks Fisher to recover bugs");
    Speech(Localize("P_06_Hokkaido_CommSummaries", "Speech_0021L", "Localization\\P_06_Hokkaido"), Sound'SCX_Voice_06Hokkaido.Play_BRF_06_000_02Gri', 1, 0, , 0, false);
    End();
blabla:
    Log("test");
    Goal_Set(2, GOAL_MoveTo, '666', 9, Vect(1258.227417, -3219.324219, 841.000000), , 'KataA', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'KataStNmBg0', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'KataStNmMd0', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'LastMove', 6, , , , , 'KataStNmEd0', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'LastMove');
    Goal_Set(2, GOAL_MoveTo, '666', 9, Vect(1490.898438, -3216.780762, 809.000000), , 'KataB', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , , , , 'KataStNmBg0', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '666', 7, , , , , 'KataStNmMd0', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, 'LastMove', 6, , , , , 'KataStNmEd0', true, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    WaitForGoal(GOAL_Anim, 2, , 'LastMove');
    Jump('Test');
    End();
PEDEnd:
    End();
}

