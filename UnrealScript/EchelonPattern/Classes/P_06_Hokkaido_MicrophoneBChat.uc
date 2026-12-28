//=============================================================================
// P_06_Hokkaido_MicrophoneBChat
//=============================================================================
class P_06_Hokkaido_MicrophoneBChat extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadyPissed;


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

    strOutput = strOutput @ "AlreadyPissed =" @ AlreadyPissed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier8')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier9')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadyPissed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles the conversation about the microphones in the Old Shoin ");
MicChat:
    Log("Trigger the conversation about the microphones in the Old Shoin");
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_01Ric', 2, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_02Fre', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_03Ric', 2, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_04Fre', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_05Ric', 2, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_06Fre', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_07Ric', 2, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_08Fre', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_09Ric', 2, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_10Fre', 1, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_11Ric', 2, , , 0, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_060_12Fre', 1, , , 0, false);
    EndConversation(false);
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'OS_Exterior_Corridor');
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'MicrophoneGuyB');
    AttachObjectToBone(2, 'BugDetectorB', 'BugDetectorBone', false);
    End();
GuardPee:
    Log("When the guard goes to the toilet");
    CheckVariables(AlreadyPissed, PEDOT_Equal, 1, 'DontPiss');
    ChangeVariableValue(AlreadyPissed, 1, PEDVMT_SetTo);
    Goal_Set(2, GOAL_MoveTo, '666', 9, Vect(2601.000000, -4057.000000, 932.000000), , 'PissPoint', , , , , MOVE_NotSpecified, , , , , , , , , 0.600000, , , , , false);
    Goal_Set(2, GOAL_Anim, '666', 8, , 'ToiletFocus', , , 'PissStNmBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Wait, '666', 7, Vect(2601.000000, -4057.000000, 932.000000), 'ToiletFocus', 'PissPoint', , 'PissStNmNt0', , 45, MOVE_NotSpecified, , MOVE_NotSpecified, , , , , , , , , , , 0.2, , 0.0);
    Goal_Set(2, GOAL_Anim, '666', 6, , , , , 'PissStNmEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
DontPiss:
    End();
PEDEnd:
    End();
}

