//=============================================================================
// P_02_CargoShip_InterogateCaptain
//=============================================================================
class P_02_CargoShip_InterogateCaptain extends EPattern;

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
    Log("P_InterogateCaptain********************************(Comment)*Start the Captain's Interogation");
    CheckVariables(InterogationFinished, PEDOT_Equal, 1, 'RandomSentencesAfterInerog');
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_02Die', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_03Fis', 0, , , 0, false);
    CheckVariables(V02_CargoShip(Level.VarObject).FindLacerdaObjDone, PEDOT_Equal, 1, 'RandomSentencesAfterInerog');
    SendPatternEvent('CaptainCheckGrab', 'CheckIfCaptainStillGrab');
    SendPatternEvent('Obj', 'FindLacerdaObjCompletedInterog');
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_04Die', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_06Die', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_08Die', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_10Die', 1, , , 0, false);
    EndConversation(false);
    Log("P_InterogateCaptain*************************(Comment)**Set Flag Interogation Finished To TRUE");
    ChangeVariableValue(InterogationFinished, 1, PEDVMT_SetTo);
    End();
RandomSentencesAfterInerog:
    Log("P_InterogateCaptain********************************(Label)*RandomSentencesAfterInerog");
    JumpRandom('FirstRandomSentence', 0.50, 'SecondRandomSentence', 1.00, , , , , ,);
    End();
FirstRandomSentence:
    Log("P_InterogateCaptain********************************(Label)*FirstRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_11Die', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentence:
    Log("P_InterogateCaptain********************************(Label)*SecondRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_000_12Die', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

