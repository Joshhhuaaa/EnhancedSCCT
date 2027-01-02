//=============================================================================
// P_08_SeoulOne_HQCom_Summaries
//=============================================================================
class P_08_SeoulOne_HQCom_Summaries extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_08Seoul1.uax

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
        if (P.name == 'ELambert0')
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
    Log("Communications summaries");
    Log("===========  LAMBERT PART  ===========");
First_Street:
    Log("");
    Log("Sam gets to street level and has not disable the first speaker yet");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQCom_Summaries", "Speech_0001L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Last_Speaker:
    Log("");
    Log("Sam disabled the last speaker");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQCom_Summaries", "Speech_0002L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_000_98Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Jong_Location:
    Log("");
    Log("Sam needs to interrogate a special ops guy.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQCom_Summaries", "Speech_0003L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_010_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
NDT_Elevator_Blocked:
    Log("");
    Log("LAMBERT tells Sam to retrieve the drives before going to the roof");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQCom_Summaries", "Speech_0004L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_020_99Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("===========  GRIMSDOTTIR PART  ===========");
MCC_01_tapped:
    Log("");
    Log("Sam has tapped the MCC 01");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQCom_Summaries", "Speech_0006L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_100_98Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
Drives_taken:
    Log("");
    Log("Sam has retrieve the drives");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQCom_Summaries", "Speech_0010L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_110_99Gri', 1, 0, , 0, false);
    EndConversation(false);
    End();
    Log("===========  REDDING PART  ===========");
Booby_traps:
    Log("");
    Log("REDDING tells Sam to watch out for booby-traps");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_08_SeoulOne_HQCom_Summaries", "Speech_0011L", "Localization\\P_08_SeoulOne"), Sound'SCX_Voice_08Seoul1.Play_COM_08_200_99Red', 1, 0, , 0, false);
    EndConversation(false);
    End();
THE_END_Summaries:
    End();
PEDEnd:
    End();
}

