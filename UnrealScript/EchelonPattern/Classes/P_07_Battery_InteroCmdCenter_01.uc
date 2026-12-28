//=============================================================================
// P_07_Battery_InteroCmdCenter_01
//=============================================================================
class P_07_Battery_InteroCmdCenter_01 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeCmdCenter_01;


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

    strOutput = strOutput @ "AlreadySpokeCmdCenter_01 =" @ AlreadySpokeCmdCenter_01 $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier17')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeCmdCenter_01 = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroCmdCenter_01:
    Log("This pattern controls the interogation of the guard in the command center.");
    CheckVariables(AlreadySpokeCmdCenter_01, PEDOT_Equal, 1, 'RandomBarkCmdCenter_01');
    ChangeVariableValue(AlreadySpokeCmdCenter_01, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_02Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_04Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_06Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_08Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_10Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_11Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_12Jun', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_13Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarkCmdCenter_01:
    JumpRandom('FirstRandomBarkCmdCenter_01', 0.50, 'SecondRandomBarkCmdCenter_01', 1.00, , , , , ,);
    End();
FirstRandomBarkCmdCenter_01:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_14Jun', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomBarkCmdCenter_01:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_140_15Jun', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

