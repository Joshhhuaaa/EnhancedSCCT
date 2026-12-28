//=============================================================================
// P_01_Lighthouse_IntCaveGuard
//=============================================================================
class P_01_Lighthouse_IntCaveGuard extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int IntCaveGuardLoop;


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

    strOutput = strOutput @ "IntCaveGuardLoop =" @ IntCaveGuardLoop $ "LINE_BREAK";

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
    IntCaveGuardLoop = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("Handles an interrogation of one of the cavern guards.");
BeginCaveGuardInterrogation:
    CheckVariables(IntCaveGuardLoop, PEDOT_Equal, 1, 'CaveInterrogationLoop');
    ChangeVariableValue(IntCaveGuardLoop, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_02Ste', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_04Ste', 1, , , 0, false);
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_IntCaveGuard", "Note_0015L");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_06Ste', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_08Ste', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_09Fis', 0, , , 0, false);
    EndConversation(false);
Skip:
    End();
CaveInterrogationLoop:
    Log("Loops");
    JumpRandom('CaveInterrogationLoop1', 0.50, 'CaveInterrogationLoop2', 1.00, , , , , ,);
CaveInterrogationLoop1:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_10Ste', 1, , , 0, false);
    EndConversation(false);
    End();
CaveInterrogationLoop2:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_040_11Ste', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

