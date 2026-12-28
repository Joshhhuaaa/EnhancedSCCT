//=============================================================================
// P_10_Bathhouse_InterroBackAlley
//=============================================================================
class P_10_Bathhouse_InterroBackAlley extends EPattern;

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
StartInterrogateTechnician:
    Log("This pattern handles the interrogation of the Displace technician in the back alley.");
    CheckVariables(InterrogationPlayed, PEDOT_Equal, 1, 'InterrogateTechnicianLoops');
    ChangeVariableValue(InterrogationPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_000_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_000_02Lut', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_000_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_000_04Lut', 1, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_000_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_000_06Lut', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateTechnicianLoops:
    Log("");
    JumpRandom('InterrogateTechnicianLoopA', 0.50, 'InterrogateTechnicianLoopB', 1.00, , , , , ,);
InterrogateTechnicianLoopA:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_000_07Lut', 1, , , 0, false);
    EndConversation(false);
    End();
InterrogateTechnicianLoopB:
    Log("");
    Talk(Sound'SCX_Voice_10Bathhouse.Play_INT_10_000_08Lut', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

