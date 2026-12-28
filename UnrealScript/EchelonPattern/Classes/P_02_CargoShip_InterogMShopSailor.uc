//=============================================================================
// P_02_CargoShip_InterogMShopSailor
//=============================================================================
class P_02_CargoShip_InterogMShopSailor extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FirstInterogationDone;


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

    strOutput = strOutput @ "FirstInterogationDone =" @ FirstInterogationDone $ "LINE_BREAK";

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
    FirstInterogationDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("P_IntrogMShopSailor**************(Label)*****Start Sailor Interogation*******************");
    CheckVariables(FirstInterogationDone, PEDOT_Equal, 1, 'JumpRandomInterogSpeech');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_090_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_090_02Rub', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_090_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_090_04Rub', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_090_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_090_06Rub', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_090_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_090_08Rub', 1, , , 0, false);
    EndConversation(false);
    Log("*************************(Comment)**Set Flag Interogation Finished To TRUE");
    ChangeVariableValue(FirstInterogationDone, 1, PEDVMT_SetTo);
    End();
JumpRandomInterogSpeech:
    Log("P_IntrogMShopSailor**************(Label)*****JumpRandomInterogSpeech*******");
    JumpRandom('FirstRandomInerogation', 0.50, 'SecondRandomInerogation', 1.00, , , , , ,);
    End();
FirstRandomInerogation:
    Log("P_IntrogMShopSailor****************(Label)***********FirstRandomInerogation");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_090_09Rub', 1, , , 0, false);
    EndConversation(false);
SecondRandomInerogation:
    Log("P_IntrogMShopSailor****************(Label)***********SecondRandomInerogation");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_090_10Rub', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

