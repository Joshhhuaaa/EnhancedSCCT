//=============================================================================
// P_07_Battery_VirtualAlertZones
//=============================================================================
class P_07_Battery_VirtualAlertZones extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int IsBedroomStressed;
var int IsOfficeStressed;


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

    strOutput = strOutput @ "IsBedroomStressed =" @ IsBedroomStressed $ "LINE_BREAK";
    strOutput = strOutput @ "IsOfficeStressed =" @ IsOfficeStressed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier9')
            Members[1] = P.controller;
        if (P.name == 'ENorthKoreanSoldier2')
            Members[2] = P.controller;
        if (P.name == 'ENorthKoreanSoldier3')
            Members[3] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    IsBedroomStressed = 0;
    IsOfficeStressed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("These patterns are a temporary fix to illogical situations of alert in the game.");
StressBedroom:
    ChangeVariableValue(IsBedroomStressed, 1, PEDVMT_SetTo);
    Log("STRESS BEDROOM PRE ATTACK");
    End();
IsBedroomStressed:
    Log("STRESS BEDROOM CHK FLAG");
    CheckVariables(IsBedroomStressed, PEDOT_Equal, 0, 'EndThisPattern');
    Log("STRESS BEDROOM EXECUTE STRESS");
    SendPatternEvent('StressLevel', 'Bedroom_01_Stressed');
    Sleep(0.5);
    SendPatternEvent('StressLevel', 'Bedroom_02_Stressed');
    End();
    Log("OFFICE");
StressOffice:
    ChangeVariableValue(IsOfficeStressed, 1, PEDVMT_SetTo);
    End();
IsOfficeStressed:
    CheckVariables(IsOfficeStressed, PEDOT_Equal, 0, 'EndThisPattern');
FreakOutOffice:
    SendPatternEvent('StressLevel', 'Office_01_Stressed');
    SendPatternEvent('StressLevel', 'Office_03_Stressed');
    End();
    Log("MISSILE BAY");
MoveToComputer:
    CheckVariables(V07_Battery(Level.VarObject).BIOSObjectiveComplete, PEDOT_Equal, 0, 'EndThisPattern');
    ResetGoals(1, '');
    SendUnrealEvent('MoveToComputerVol', 'Deactivate');
    Goal_Default(1, GOAL_Wait, '666', 1, Vect(1471.997192, -9518.002930, -255.000000), , 'MissileCtrlSitHere', , , , , MOVE_NotSpecified, , MOVE_NotSpecified, 0.2);
EndThisPattern:
    End();
PEDEnd:
    End();
}

