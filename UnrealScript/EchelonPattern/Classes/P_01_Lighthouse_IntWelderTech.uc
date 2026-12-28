//=============================================================================
// P_01_Lighthouse_IntWelderTech
//=============================================================================
class P_01_Lighthouse_IntWelderTech extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int IntWelderTechPlayed;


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

    strOutput = strOutput @ "IntWelderTechPlayed =" @ IntWelderTechPlayed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceSoldier7')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    IntWelderTechPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
WelderTechInt:
    Log("Handles the interrogation of the welder technician.");
    CheckVariables(IntWelderTechPlayed, PEDOT_Equal, 1, 'IntWelderTechLoop');
    ChangeVariableValue(IntWelderTechPlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_02Lea', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_03Fis', 0, , , 0, false);
    CheckVariables(V01_Lighthouse(Level.VarObject).gLeandroGateOpen, PEDOT_Equal, 1, 'GateOpenUnfinished');
GateNotOpen:
    Log("Leandro hasn't opened the gate.");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_04Lea', 1, , , 0, false);
    Jump('ConvergeHere');
GateOpenUnfinished:
    Log("Leandro has opened the gate, but hasn't finished.");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_05Lea', 1, , , 0, false);
    Jump('ConvergeHere');
FinishedLeaving:
    Log("Leandro has finished working and is leaving.  ** Not implemented yet **");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_06Lea', 1, , , 0, false);
    Jump('ConvergeHere');
ConvergeHere:
    Log("Middle Part");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_08Lea', 1, , , 0, false);
    CheckVariables(V01_Lighthouse(Level.VarObject).gServerObjectiveComplete, PEDOT_Equal, 0, 'SamForgotServer');
ServerObjectiveComplete:
    Log("If Sam has finished his tasks with the server.");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_10Lea', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_11Fis', 0, , , 0, false);
    End();
SamForgotServer:
    Log("If Sam has bypassed the server.");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_12Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_13Lea', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_14Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_15Lea', 1, , , 0, false);
    End();
IntWelderTechLoop:
    Log("Loops");
    JumpRandom('IntWelderTechLoop1', 0.50, 'IntWelderTechLoop2', 1.00, , , , , ,);
IntWelderTechLoop1:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_16Lea', 1, , , 0, false);
    EndConversation(false);
    End();
IntWelderTechLoop2:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_070_17Lea', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

