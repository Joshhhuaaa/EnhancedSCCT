//=============================================================================
// P_07_Battery_InteroOffice_01
//=============================================================================
class P_07_Battery_InteroOffice_01 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeOffice_01;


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

    strOutput = strOutput @ "AlreadySpokeOffice_01 =" @ AlreadySpokeOffice_01 $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier2')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeOffice_01 = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroOffice_01:
    Log("This pattern handles the interogation of the guy working on the computer in the office area.");
    CheckVariables(AlreadySpokeOffice_01, PEDOT_Equal, 1, 'RandomBarkInteroOffice_01');
    ChangeVariableValue(AlreadySpokeOffice_01, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_02Bae', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_04Bae', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_06Bae', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_08Bae', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_10Bae', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_11Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_12Bae', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_13Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarkInteroOffice_01:
    JumpRandom('FirstRandomBarkInteroOffice_01', 0.00, 'SecondRandomBarkInteroOffice_01', 0.50, 'ThirdRandomBarkInteroOffice_01', 1.00, , , ,);
    End();
SecondRandomBarkInteroOffice_01:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_14Bae', 1, , , 0, false);
    EndConversation(false);
    End();
ThirdRandomBarkInteroOffice_01:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_080_15Bae', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

