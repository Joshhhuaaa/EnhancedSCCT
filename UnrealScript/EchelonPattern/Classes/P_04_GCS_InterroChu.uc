//=============================================================================
// P_04_GCS_InterroChu
//=============================================================================
class P_04_GCS_InterroChu extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_54GSC.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ChuInterro;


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

    strOutput = strOutput @ "ChuInterro =" @ ChuInterro $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanColonel0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    ChuInterro = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
CaughtChu:
    Log("Chu gets interrogated.");
    CheckVariables(ChuInterro, PEDOT_Equal, 0, 'ChuSayOne');
    CheckVariables(ChuInterro, PEDOT_Equal, 1, 'ChuSayTwo');
    CheckVariables(ChuInterro, PEDOT_Equal, 2, 'ChuSayNoMore');
ChuSayOne:
    Log("Chu FIRST Interro");
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_54GSC.Play_INT_54_000_01Chu', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(ChuInterro, 1, PEDVMT_SetTo);
    End();
ChuSayTwo:
    Log("ChuSayTwo");
    Talk(Sound'SCX_Voice_54GSC.Play_INT_54_000_02Chu', 1, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(ChuInterro, 2, PEDVMT_SetTo);
    AddNote("Localization\\P_04_GCS", "P_04_GCS_InterroChu", "Note_0006L");
    SendUnrealEvent('LockerRoomKeypad', 'EVENT_ShowCode');
    SendPatternEvent('P_04_GCS_Communications', 'InterroCHUDone');
ChuSayNoMore:
    End();
PEDEnd:
    End();
}

