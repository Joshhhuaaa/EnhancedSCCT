//=============================================================================
// P_04_GCS_MainHallChu
//=============================================================================
class P_04_GCS_MainHallChu extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ChuAlreadyDead;
var int ChuSeeYou;
var int DeadChu;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('ChuGetsKilled');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "ChuAlreadyDead =" @ ChuAlreadyDead $ "LINE_BREAK";
    strOutput = strOutput @ "ChuSeeYou =" @ ChuSeeYou $ "LINE_BREAK";
    strOutput = strOutput @ "DeadChu =" @ DeadChu $ "LINE_BREAK";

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
    ChuAlreadyDead = 0;
    ChuSeeYou = 0;
    DeadChu = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
ChuGetsKilled:
    Log("This pattern verify game logic when Gets killed or Knocked out");
    CheckVariables(V04_GCS(Level.VarObject).ChuHangedUpPhone, PEDOT_Equal, 0, 'DeadChuNotOk');
    CheckVariables(V04_GCS(Level.VarObject).ChuHangedUpPhone, PEDOT_Equal, 1, 'DeadChuOk');
    End();
DeadChuOk:
    Log("This pattern says it s ok to kill Chu");
    CheckVariables(ChuAlreadyDead, PEDOT_Equal, 1, 'StopPattern');
    ChangeVariableValue(ChuAlreadyDead, 1, PEDVMT_SetTo);
    SendPatternEvent('P_04_GCS_Communications', 'GotAntiVirus');
    SendUnrealEvent('LockerRoomKeypad', 'Interaction_Activate');
    End();
DeadChuNotOk:
    Log("Triggers another pattern to put a mission failed when chu gets killed.");
    SendPatternEvent('P_04_GCS_Communications', 'YouKilledChuComm');
    End();
ChuCanDieNow:
    Log("This pattern alows the players to kill or KO Chu from now on in the mission.");
    ChangeVariableValue(DeadChu, 1, PEDVMT_SetTo);
    Jump('ChuCanAttack');
    End();
ChuCanAttack:
    Log("This Pattern allows Chu can attack the players and vice versa.");
    ChangeVariableValue(ChuSeeYou, 1, PEDVMT_SetTo);
    End();
ChuSawYou:
    Log("This pattern checks the mission condition if Chu sees the players and prepares to engage them.");
    CheckVariables(V04_GCS(Level.VarObject).ChuHangedUpPhone, PEDOT_Equal, 0, 'ChuSeeNotOk');
    CheckVariables(V04_GCS(Level.VarObject).ChuHangedUpPhone, PEDOT_Equal, 1, 'ChuSeeOk');
    End();
ChuSeeOk:
    Log("It is now ok if Chu spots the players in the mission");
    End();
ChuSeeNotOk:
    Log("It s not Ok if Chu sees you at this point to the mission.");
    SendPatternEvent('P_04_GCS_Communications', 'DetectedByChuComm');
StopPattern:
    End();
PEDEnd:
    End();
}

