//=============================================================================
// P_07_Battery_InteroLookout
//=============================================================================
class P_07_Battery_InteroLookout extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeLookout;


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

    strOutput = strOutput @ "AlreadySpokeLookout =" @ AlreadySpokeLookout $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EAIGenericNPC19')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeLookout = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroLookout:
    Log("This pattern handles the interogation of the guy in the lookout looking through the binoculars.");
    CheckVariables(AlreadySpokeLookout, PEDOT_Equal, 1, 'RandomBarkLookout');
    ChangeVariableValue(AlreadySpokeLookout, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_150_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_150_02Jin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_150_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_150_04Jin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_150_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_150_06Jin', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_150_07Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarkLookout:
    JumpRandom('FirstRandomBarkLookout', 0.30, 'SecondRandomBarkLookout', 0.60, 'ThirdRandomBarkLookout', 1.00, , , ,);
    End();
FirstRandomBarkLookout:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_150_08Jin', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomBarkLookout:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_150_09Jin', 1, , , 0, false);
    EndConversation(false);
    End();
ThirdRandomBarkLookout:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_150_09Jin', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

