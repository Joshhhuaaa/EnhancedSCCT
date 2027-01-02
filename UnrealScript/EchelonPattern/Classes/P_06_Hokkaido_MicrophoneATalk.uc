//=============================================================================
// P_06_Hokkaido_MicrophoneATalk
//=============================================================================
class P_06_Hokkaido_MicrophoneATalk extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_06Hokkaido.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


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


    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier5')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern is only used for the first NPC that searches microphones. He's talking to himself");
TalkingAlone:
    Log("A NPC talks to himself");
    PopUpMessage("Localization\\P_06_Hokkaido", "P_06_Hokkaido_MicrophoneATalk", "POPUPMESSAGE_0002", false, false);
    AttachObjectToBone(1, 'BugDetector', 'BugDetectorBone', false);
    Sleep(3);
    BeginConversation(TR_CONVERSATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_06Hokkaido.Play_CNV_06_050_01Car', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

