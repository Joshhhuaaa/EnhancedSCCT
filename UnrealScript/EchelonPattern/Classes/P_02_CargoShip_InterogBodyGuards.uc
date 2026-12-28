//=============================================================================
// P_02_CargoShip_InterogBodyGuards
//=============================================================================
class P_02_CargoShip_InterogBodyGuards extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int intergFinished;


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

    strOutput = strOutput @ "intergFinished =" @ intergFinished $ "LINE_BREAK";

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
    intergFinished = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("P_InterogBodyGuards************************(Comment) Start BodyGuard Interogation");
    CheckVariables(intergFinished, PEDOT_Equal, 1, 'RandomSentenceBodyGuard');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_020_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_020_02Dam', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_020_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_020_04Dam', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_020_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_020_06Dam', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_020_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_020_08Dam', 1, , , 0, false);
    EndConversation(false);
    Log("P_InterogBodyGuards*************************(Comment)**Set Flag Interogation Finished To TRUE");
    ChangeVariableValue(intergFinished, 1, PEDVMT_SetTo);
    End();
RandomSentenceBodyGuard:
    Log("P_InterogBodyGuards************************(Label)**RandomSentenceBodyGuard");
    JumpRandom('FirstRandomSentence', 0.50, 'SecondRandomSentence', 1.00, , , , , ,);
    End();
FirstRandomSentence:
    Log("P_InterogBodyGuards************************(Label)**FirstRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_020_09Dam', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentence:
    Log("P_InterogBodyGuards************************(Label)**SecondRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_020_10Dam', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

