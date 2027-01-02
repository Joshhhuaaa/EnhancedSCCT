//=============================================================================
// P_04_GCS_ChuBodyGuard
//=============================================================================
class P_04_GCS_ChuBodyGuard extends EPattern;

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
        if (P.name == 'ENorthKoreanElite9')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanColonel0')
            Members[2] = P.controller;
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
EscortChu:
    Log("This controls the escort service.");
    Sleep(2);
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(10385.540039, -14555.691406, 1258.000000), 'DoorCasier', 'BodyguardMoveHere', , , , , MOVE_StandWalkSlow, , MOVE_NotSpecified, 0.2);
    End();
StartCheckGrabLeChu:
    Log("P_ChuBodyGuard*******************************(Label)****StartCheckGrabLeChu");
    CheckNPCState(2, 'GrabLeChu', NPCState_Grabbed);
    Sleep(1);
    Jump('StartCheckGrabLeChu');
    End();
GrabLeChu:
    Log("P_ChuBodyGuard*******************************(Label)****GrabLeChu");
    CheckVariables(V04_GCS(Level.VarObject).ChuHangedUpPhone, PEDOT_Equal, 1, 'OkToGrabLeChu');
    SendPatternEvent('P_04_GCS_Communications', 'YouKilledChuComm');
    End();
OkToGrabLeChu:
    Log("P_ChuBodyGuard*******************************(Label)****OkToGrabLeChu");
    End();
PEDEnd:
    End();
}

