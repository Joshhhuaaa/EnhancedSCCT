//=============================================================================
// P_10_Bathhouse_InterroPrivateBath01
//=============================================================================
class P_10_Bathhouse_InterroPrivateBath01 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int InterrogationPlayed;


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

    strOutput = strOutput @ "InterrogationPlayed =" @ InterrogationPlayed $ "LINE_BREAK";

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
    InterrogationPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartInterrogateCivilian01:
    Log("This pattern handles the interrogation of the civilian in the first private bath.");
    CheckVariables(InterrogationPlayed, PEDOT_Equal, 1, 'InterrogateCivilian01Loops');
    ChangeVariableValue(InterrogationPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_02Yos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_04Yos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_06Yos', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_08Yos', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateCivilian01Loops:
    Log("Loops randomly when Sam keeps interrogating the civilian.");
    JumpRandom('InterrogateCivilian01LoopA', 0.34, 'InterrogateCivilian01LoopB', 0.67, 'InterrogateCivilian01LoopC', 1.00, , , ,);
InterrogateCivilian01LoopA:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_09Yos', 1, , , 0, false);
    EndConversation(false);
InterrogateCivilian01LoopB:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_10Yos', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateCivilian01LoopC:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_130_10Yos', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

