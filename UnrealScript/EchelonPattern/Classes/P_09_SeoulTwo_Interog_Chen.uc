//=============================================================================
// P_09_SeoulTwo_Interog_Chen
//=============================================================================
class P_09_SeoulTwo_Interog_Chen extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_09Seoul2.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int interog_done;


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

    strOutput = strOutput @ "interog_done =" @ interog_done $ "LINE_BREAK";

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
    interog_done = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("chen interogation");
    CheckVariables(interog_done, PEDOT_Equal, 1, 'random');
    ChangeVariableValue(interog_done, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , ,);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_100_01Fis', 0, , , 0);
    Talk(Sound'SCX_Voice_09Seoul2.Play_INT_09_100_02Jhe', 1, , , 0);
    Speech(Localize("P_09_SeoulTwo_Interog_Chen", "Speech_0003L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_INT_09_100_03Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Interog_Chen", "Speech_0004L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_INT_09_100_04Jhe', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Interog_Chen", "Speech_0005L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_INT_09_100_05Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Interog_Chen", "Speech_0006L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_INT_09_100_06Jhe', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Interog_Chen", "Speech_0007L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_INT_09_100_07Fis', 0, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Interog_Chen", "Speech_0008L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_INT_09_100_08Jhe', 1, 0, , 0, false);
    Speech(Localize("P_09_SeoulTwo_Interog_Chen", "Speech_0009L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_INT_09_100_09Fis', 0, 0, , 0, false);
    EndConversation(false);
    End();
random:
    Log("");
    JumpRandom('random1', 0.33, 'random2', 0.66, 'random3', 1.00, , , ,);
    End();
random1:
    Log("");
    Speech(Localize("P_09_SeoulTwo_Interog_Chen", "Speech_0010L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_INT_09_100_10Jhe', 1, 0, , 0, false);
    EndConversation(false);
    End();
random2:
    Log("");
    Speech(Localize("P_09_SeoulTwo_Interog_Chen", "Speech_0011L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_INT_09_100_11Jhe', 1, 0, , 0, false);
    EndConversation(false);
    End();
random3:
    Log("");
    Speech(Localize("P_09_SeoulTwo_Interog_Chen", "Speech_0012L", "Localization\\P_09_SeoulTwo"), Sound'SCX_Voice_09Seoul2.Play_INT_09_100_12Jhe', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

