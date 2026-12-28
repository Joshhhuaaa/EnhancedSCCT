//=============================================================================
// P_01_Panama_VPOffice
//=============================================================================
class P_01_Panama_VPOffice extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_51Panama.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FirstPartDone;
var int IfAllKnowFirstPartDone;
var int PlayerAlreadyKnowAllInfo;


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

    strOutput = strOutput @ "FirstPartDone =" @ FirstPartDone $ "LINE_BREAK";
    strOutput = strOutput @ "IfAllKnowFirstPartDone =" @ IfAllKnowFirstPartDone $ "LINE_BREAK";
    strOutput = strOutput @ "PlayerAlreadyKnowAllInfo =" @ PlayerAlreadyKnowAllInfo $ "LINE_BREAK";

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
    FirstPartDone = 0;
    IfAllKnowFirstPartDone = 0;
    PlayerAlreadyKnowAllInfo = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
VPInterrogation:
    Log("P_VPOffice*********************************(Label)******VPInterrogation");
    CheckVariables(FirstPartDone, PEDOT_Equal, 1, 'JumpRandomSentences');
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_INT_51_000_04VP', 1, , , 0, false);
    SendPatternEvent('P_01_Panama_MeetingRoom', 'InteogatVpNotes');
    ChangeVariableValue(FirstPartDone, 1, PEDVMT_SetTo);
    EndConversation(false);
    End();
JumpRandomSentences:
    Log("P_VPOffice*********************************(Label)******JumpRandomSentences");
    JumpRandom('FirstRandomSentence', 0.50, 'FirstRandomSentence', 1.00, , , , , ,);
    End();
FirstRandomSentence:
    Log("P_VPOffice*********************************(Label)******FirstRandomSentence");
    Talk(Sound'SCX_Voice_51Panama.Play_INT_51_000_05VP', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentence:
    Log("P_VPOffice*********************************(Label)******SecondRandomSentence");
    Talk(Sound'SCX_Voice_51Panama.Play_INT_51_000_06VP', 1, , , 0, false);
    EndConversation(false);
    End();
IfAllKnowInterogateVP:
    Log("P_VPOffice*********************************(Label)******IfAllKnowInterogateVP");
    CheckVariables(IfAllKnowFirstPartDone, PEDOT_Equal, 1, 'IfAllKnowJumpRandomSentences');
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_51Panama.Play_INT_51_000_01VP', 1, , , 0, false);
    ChangeVariableValue(IfAllKnowFirstPartDone, 1, PEDVMT_SetTo);
    EndConversation(false);
    End();
IfAllKnowJumpRandomSentences:
    Log("P_VPOffice*********************************(Label)******IfAllKnowJumpRandomSentences");
    JumpRandom('IfAllKnowFirstRandomSentence', 0.50, 'IfAllKnowSecondRandomSentence', 1.00, , , , , ,);
    End();
IfAllKnowFirstRandomSentence:
    Log("P_VPOffice*********************************(Label)******IfAllKnowFirstRandomSentence");
    Talk(Sound'SCX_Voice_51Panama.Play_INT_51_000_02VP', 1, , , 0, false);
    EndConversation(false);
    End();
IfAllKnowSecondRandomSentence:
    Log("P_VPOffice*********************************(Label)******IfAllKnowSecondRandomSentence");
    Talk(Sound'SCX_Voice_51Panama.Play_INT_51_000_03VP', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

