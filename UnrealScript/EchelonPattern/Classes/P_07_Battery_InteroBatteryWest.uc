//=============================================================================
// P_07_Battery_InteroBatteryWest
//=============================================================================
class P_07_Battery_InteroBatteryWest extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_Silence.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeBatteryWest;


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

    strOutput = strOutput @ "AlreadySpokeBatteryWest =" @ AlreadySpokeBatteryWest $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EAIGenericNPC7')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeBatteryWest = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
PEDEnd:
    End();
}

