//=============================================================================
// P_07_Battery_InteroDorm_01
//=============================================================================
class P_07_Battery_InteroDorm_01 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_Silence.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeDorm_01;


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

    strOutput = strOutput @ "AlreadySpokeDorm_01 =" @ AlreadySpokeDorm_01 $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EAIGenericNPC15')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeDorm_01 = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroDorm_01:
    Log("This pattern controls the interogation of the guy watching TV in the cafeteria.");
    CheckVariables(AlreadySpokeDorm_01, PEDOT_Equal, 1, 'RandomBarkDorm_01');
    ChangeVariableValue(AlreadySpokeDorm_01, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_090_02Che', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_090_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_090_04Che', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_090_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_090_06Che', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_090_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarkDorm_01:
    JumpRandom('FirstRandomBarkDorm_01', 0.50, 'SecondRandomBarkDorm_01', 1.00, , , , , ,);
    End();
FirstRandomBarkDorm_01:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_090_08Che', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomBarkDorm_01:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_090_09Che', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

