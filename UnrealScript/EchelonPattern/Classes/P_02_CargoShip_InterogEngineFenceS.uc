//=============================================================================
// P_02_CargoShip_InterogEngineFenceS
//=============================================================================
class P_02_CargoShip_InterogEngineFenceS extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int InterogationFinished;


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

    strOutput = strOutput @ "InterogationFinished =" @ InterogationFinished $ "LINE_BREAK";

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
    InterogationFinished = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("P_InterogEngineFenceS*************************(Comment)**Start Engine Fence Soldier Interogation");
    CheckVariables(InterogationFinished, PEDOT_Equal, 1, 'JumpRandomSentences');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_050_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_050_02Iag', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_050_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_050_04Iag', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_050_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_050_06Iag', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_050_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_050_08Iag', 1, , , 0, false);
    EndConversation(false);
    Log("P_InterogEngineFenceS*************************(Comment)**Set Flag Interogation Finished To TRUE");
    ChangeVariableValue(InterogationFinished, 1, PEDVMT_SetTo);
    End();
JumpRandomSentences:
    Log("P_InterogEngineFenceS*************************(Label)**JumpRandomSentences");
    JumpRandom('FirstRandomSentence', 0.50, 'SecondRandomSentence', 1.00, , , , , ,);
    End();
FirstRandomSentence:
    Log("FirstRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_050_09Iag', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentence:
    Log("SecondRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_050_10Iag', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

