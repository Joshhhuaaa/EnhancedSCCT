//=============================================================================
// P_07_Battery_InteroColonel
//=============================================================================
class P_07_Battery_InteroColonel extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeColonel;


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

    strOutput = strOutput @ "AlreadySpokeColonel =" @ AlreadySpokeColonel $ "LINE_BREAK";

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
    AlreadySpokeColonel = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroColonel:
    Log("This interogation will complete Sam secondary objective.");
    CheckVariables(AlreadySpokeColonel, PEDOT_Equal, 1, 'RandomBarkColonel');
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    ChangeVariableValue(AlreadySpokeColonel, 1, PEDVMT_SetTo);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_02Kwa', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_04Kwa', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_06Kwa', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_08Kwa', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_10Kwa', 1, , , 0, false);
    EndConversation(false);
    RemoveObjectiveFromMission("2", PSOS_Completed);
    SendPatternEvent('Communications', 'AfterInteroColonel');
    Sleep(1);
    End();
    Log("RANDOM BARKS");
RandomBarkColonel:
    JumpRandom('FirstRandomBarkColonel', 0.50, 'SecondRandomBarkColonel', 1.00, , , , , ,);
    End();
FirstRandomBarkColonel:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_11Kwa', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomBarkColonel:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_000_12Kwa', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

