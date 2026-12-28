//=============================================================================
// P_03_Bank_VaultAccess
//=============================================================================
class P_03_Bank_VaultAccess extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int PresOffHack;
var int SecOffHack;
var int VPOffHack;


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

    strOutput = strOutput @ "PresOffHack =" @ PresOffHack $ "LINE_BREAK";
    strOutput = strOutput @ "SecOffHack =" @ SecOffHack $ "LINE_BREAK";
    strOutput = strOutput @ "VPOffHack =" @ VPOffHack $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    if (!bInit)
    {
		bInit = true;
    PresOffHack = 0;
    SecOffHack = 0;
    VPOffHack = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with the three necessary hacks the player needs to perform before being granted access to the vault area.");
EnablePanelsVaultAccess:
    Log("Enables tellockpicks");
    SendUnrealEvent('RightDual', 'Activate');
    SendUnrealEvent('LeftDual', 'Activate');
    SendUnrealEvent('VaultFrontAIVol');
    End();
DisablePanelsVaultAccess:
    Log("Disables tellockpicks");
    SendUnrealEvent('RightDual', 'Deactivate');
    SendUnrealEvent('LeftDual', 'Deactivate');
    End();
PresidentOfficeVaultAccess:
    Log("Jumps here when Sam plants one of the three hacks inside the president's office.");
    CheckVariables(PresOffHack, PEDOT_Equal, 1, 'TheEndVaultAccess');
    ChangeVariableValue(PresOffHack, 1, PEDVMT_SetTo);
    ChangeObjectiveBeaconStatus("AuthorizeB", false, , "", false);
    Jump('PresOffHackCheckup');
    End();
PresOffHackCheckup:
    Log("Where patterns are sent after accessing the pres off cpu to check on flags.");
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, SecOffHack, VPOffHack, 0, 0, 1, 1, 0, 0, 'AllThreeDoneVaultAccess');
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, SecOffHack, VPOffHack, 0, 0, 1, 0, 0, 0, 'PresOffHackSenderA');
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, SecOffHack, VPOffHack, 0, 0, 0, 1, 0, 0, 'PresOffHackSenderB');
    SendPatternEvent('Comm', 'PresHackDoneCommunications');
    End();
PresOffHackSenderA:
    Log("Where patterns are sent to get sent to the comm pattern - AA");
    SendPatternEvent('Comm', 'TwoHackDoneVPCommunications');
    End();
PresOffHackSenderB:
    Log("Where patterns are sent to get sent to the comm pattern - AB");
    SendPatternEvent('Comm', 'TwoHackDoneSecCommunications');
    End();
VPOfficeVaultAccess:
    Log("Jumps here when Sam plants one of the three hacks inside the VP's office.");
    CheckVariables(VPOffHack, PEDOT_Equal, 1, 'TheEndVaultAccess');
    ChangeVariableValue(VPOffHack, 1, PEDVMT_SetTo);
    ChangeObjectiveBeaconStatus("AuthorizeC", false, , "", false);
    Jump('VPOffHackCheckup');
    End();
VPOffHackCheckup:
    Log("Where patterns are sent after accessing the VP off cpu to check on flags.");
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, PresOffHack, SecOffHack, 0, 0, 1, 1, 0, 0, 'AllThreeDoneVaultAccess');
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, PresOffHack, SecOffHack, 0, 0, 1, 0, 0, 0, 'VPOffHackSenderA');
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, PresOffHack, SecOffHack, 0, 0, 0, 1, 0, 0, 'VPOffHackSenderB');
    SendPatternEvent('Comm', 'VPHackDoneCommunications');
    End();
VPOffHackSenderA:
    Log("Where patterns are sent to get sent to the comm pattern - BA");
    SendPatternEvent('Comm', 'TwoHackDoneSecCommunications');
    End();
VPOffHackSenderB:
    Log("Where patterns are sent to get sent to the comm pattern - BB");
    SendPatternEvent('Comm', 'TwoHackDonePresCommunications');
    End();
SecretaryOfficeVaultAccess:
    Log("Jumps here when Sam plants one of the three hacks inside the main security's office.");
    CheckVariables(SecOffHack, PEDOT_Equal, 1, 'TheEndVaultAccess');
    ChangeVariableValue(SecOffHack, 1, PEDVMT_SetTo);
    ChangeObjectiveBeaconStatus("AuthorizeA", false, , "", false);
    Jump('SecOffHackCheckup');
    End();
SecOffHackCheckup:
    Log("Where patterns are sent after accessing the Sec off cpu to check on flags.");
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, PresOffHack, VPOffHack, 0, 0, 1, 1, 0, 0, 'AllThreeDoneVaultAccess');
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, PresOffHack, VPOffHack, 0, 0, 0, 1, 0, 0, 'SecOffHackSenderA');
    MultipleCheck(2, 2, 0, 0, 2, 2, 0, 0, PresOffHack, VPOffHack, 0, 0, 1, 0, 0, 0, 'SecOffHackSenderB');
    SendPatternEvent('Comm', 'SecHackDoneCommunications');
    End();
SecOffHackSenderA:
    Log("Where patterns are sent to get sent to the comm pattern - CA");
    SendPatternEvent('Comm', 'TwoHackDonePresCommunications');
    End();
SecOffHackSenderB:
    Log("Where patterns are sent to get sent to the comm pattern - CB");
    SendPatternEvent('Comm', 'TwoHackDoneVPCommunications');
    End();
AllThreeDoneVaultAccess:
    Log("Jumps here when all three hacks have been planted, the door leading underground being unlocked.");
    ChangeVariableValue(V03_Bank(Level.VarObject).AccessGranted, 1, PEDVMT_SetTo);
    SendUnrealEvent('VaultAccessGlassDoor');
    SendUnrealEvent('VaultEntryLiteSwitcss', 'Toggle');
    TriggerDynamicEvent('VaultArea');
    SendPatternEvent('Obj', 'AuthorizeDoneObjectives');
    CheckVariables(V03_Bank(Level.VarObject).BaseAlert, PEDOT_Equal, 0, 'TheEndVaultAccess');
    SendUnrealEvent('ChargingVaultBarr', 'Toggle');
    End();
TheEndVaultAccess:
    Log("Where pattern lands to end when a flag is missing.");
    End();
PEDEnd:
    End();
}

