//=============================================================================
// P_03_Bank_PresOffLaserMic
//=============================================================================
class P_03_Bank_PresOffLaserMic extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_03Bank.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FanSaid;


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

    strOutput = strOutput @ "FanSaid =" @ FanSaid $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPanamianSoldier11')
            Members[1] = P.controller;
        if (P.name == 'EPanamianColonel0')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    FanSaid = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern controls the camera room 2nd guy starting in the president office, having a laser-mikable conversation.");
MilestonePresOffLaserMic:
    Log("Beginning of the distant conversation in pres office, from outside.");
    SendUnrealEvent('AIvolPresOffB');
    SendUnrealEvent('AIvolPresOffC');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndPresOffLaserMic');
    Sleep(3 + FRand() * (4 - 3));
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Goal_Set(1, GOAL_Anim, '333', 1, , , , , 'TalkStNmFd2Talk01', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_040_01Sal', 1, , , 0, false);
    EndConversation(false);
    AddNote("Localization\\P_03_Bank", "P_03_Bank_PresOffLaserMic", "Note_0024L");
    SendUnrealEvent('PresKeypad', 'event_ShowCode');
    Jump('GoSitPresOffLaserMic');
    End();
GoSitPresOffLaserMic:
    Log("When the soldier goes back to camera room.");
    Goal_Set(1, GOAL_MoveTo, '1', 3, Vect(-4217.848145, 9101.473633, 305.100006), , 'ReachBeforeSit', , , , , MOVE_NotSpecified, , , , , , , , , 0.690000, , , , , false);
    Goal_Default(1, GOAL_Wait, '2', 2, Vect(-4111.693848, 9169.604492, 288.000000), , 'FatChair', , , , 10000, MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
    End();
MainSecRoomConversation:
    Log("Montegu talks with Salvador");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndPresOffLaserMic');
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 2, 1, , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_050_01Mon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_050_02Sal', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_050_03Mon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_050_04Sal', 1, , , 0, false);
    Goal_Set(2, GOAL_Anim, '22', 3, , , , , 'TalkSiLtBg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '22', 2, , , , , 'TalkSiLtLg0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Goal_Set(2, GOAL_Anim, '22', 1, , , , , 'TalkSiLtEd0', false, , , , , false, true, , false, , , , None, 1, , 0.2, , , false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_050_05Mon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_050_06Sal', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_050_07Mon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_050_08Sal', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_050_09Mon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_050_10Sal', 1, , , 0, false);
    EndConversation(false);
    End();
FanOffPresOffLaserMic:
    Log("When Sam shuts down the fan, soldiers below talking.");
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndPresOffLaserMic');
    CheckVariables(FanSaid, PEDOT_Equal, 1, 'TheEndPresOffLaserMic');
    ChangeVariableValue(FanSaid, 1, PEDVMT_SetTo);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , 1, 2, , , , true, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_060_01Sal', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_060_02Mon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_060_03Sal', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_060_04Mon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_060_05Sal', 1, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_060_06Mon', 2, , , 0, false);
    Talk(Sound'SCX_Voice_03Bank.Play_CNV_03_060_07Sal', 1, , , 0, false);
    EndConversation(false);
    End();
MilestoneBPresOffLaserMic:
    Log("Beginning of the distant conversation in pres office, from inside.");
    SendUnrealEvent('AIvolPresOffB');
    SendUnrealEvent('AIvolPresOffC');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 1, 'TheEndPresOffLaserMic');
    Jump('GoSitPresOffLaserMic');
    End();
TheEndPresOffLaserMic:
    Log("Ends pattern.");
    End();
PEDEnd:
    End();
}

