//=============================================================================
// P_01_Panama_ArchiveRoom
//=============================================================================
class P_01_Panama_ArchiveRoom extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadyDone;
var int UnconsciousAlreadySayed;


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

    strOutput = strOutput @ "AlreadyDone =" @ AlreadyDone $ "LINE_BREAK";
    strOutput = strOutput @ "UnconsciousAlreadySayed =" @ UnconsciousAlreadySayed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPanamianColonel0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadyDone = 0;
    UnconsciousAlreadySayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
VPCondition:
    Log("P_ArchiveRoom**************************************(Label)****VPCondition******This event will verify the condition of the VP to see what kind of message will appear when the players will found the Archive Room.");
    CheckVariables(AlreadyDone, PEDOT_Equal, 1, 'SecondTimeVPCondition');
    ChangeVariableValue(AlreadyDone, 1, PEDVMT_SetTo);
    CheckNPCState(1, 'VPGrabbed', NPCState_Grabbed);
    Sleep(1);
    CheckNPCState(1, 'VPUnconscious', NPCState_Unconscious);
    Sleep(1);
    SendPatternEvent('P_01_Panama_Communications', 'FindArchivesBeforeLocatedVP');
    End();
VPUnconscious:
    Log("P_ArchiveRoom**************************************(Label)****VPUnconscious*****This event will be use to see if the VP is Unconscious.");
    CheckVariables(UnconsciousAlreadySayed, PEDOT_Equal, 1, 'AlreadySayed');
    ChangeVariableValue(UnconsciousAlreadySayed, 1, PEDVMT_SetTo);
    SendPatternEvent('FindArchivesVPKO', 'P_01_Panama_Communications');
    End();
VPGrabbed:
    Log("P_ArchiveRoom**************************************(Label)**VPGrabbed**This event will be use to see if the VP is Grabbed.");
    SendPatternEvent('P_01_Panama_Communications', 'FindArchivesFirstTimeWithVP');
    End();
SecondTimeVPCondition:
    Log("P_ArchiveRoom**************************************(Label)****SecondTimeVPCondition******");
    CheckNPCState(1, 'SecondTimeGrab', NPCState_Grabbed);
    Sleep(1);
    CheckNPCState(1, 'VPUnconscious', NPCState_Unconscious);
    End();
SecondTimeGrab:
    Log("P_ArchiveRoom**************************************(Label)****SecondTimeGrab*********");
    SendPatternEvent('P_01_Panama_Communications', 'FindArchivesAfterFirstTimeWithVP');
    SendUnrealEvent('ActivRoomVol');
    End();
AlreadySayed:
    Log("P_ArchiveRoom**************************************(Label)**AlreadySayed");
    End();
CheckVPStat:
    Log("P_ArchiveRoom**************************************(Label)****CheckVPStat******");
    CheckNPCState(1, 'PlayerGrabVP', NPCState_Grabbed);
    Sleep(2);
    Jump('CheckVPStat');
    End();
PlayerGrabVP:
    Log("P_ArchiveRoom**************************************(Label)**PlayerGrabVP**(Comment) SendPatren Event (VPsPhoneAndIntercom) to (P_01_Panama_TheVP)");
    SendPatternEvent('P_01_Panama_TheVP', 'VPsPhoneAndIntercom');
    End();
PEDEnd:
    End();
}

