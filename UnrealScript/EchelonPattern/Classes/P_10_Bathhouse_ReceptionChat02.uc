//=============================================================================
// P_10_Bathhouse_ReceptionChat02
//=============================================================================
class P_10_Bathhouse_ReceptionChat02 extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_10Bathhouse.uax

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
        if (P.name == 'EDisplaceBodyguard2')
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
StartReceptionChat02Pattern:
    Log("This pattern handles the communication that occurs when the player gets back at the Bathhouse's reception after getting the info on the Shetland's contact.");
    CheckVariables(V10_Bathhouse(Level.VarObject).OBJ_10_P_10, PEDOT_Equal, 0, 'StopReceptionChat02Pattern');
    SendUnrealEvent('EAIVolume_Reception_ShetlandContactFound_FromStreet');
    SendUnrealEvent('EAIVolume_Reception_ShetlandContactFound_FromRooms');
    BeginConversation(TR_CONVERSATION, 2, , , , , , , , , , , , , , true, false);
    Goal_Set(1, GOAL_Anim, 'DG_Anim01', 9, , , , , 'TalkStNmFd1List03', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_10Bathhouse.Play_CNV_10_030_10Sta', 1, , , 0, false);
    EndConversation(false);
StopReceptionChat02Pattern:
    Log("");
    End();
PEDEnd:
    End();
}

