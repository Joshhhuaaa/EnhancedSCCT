//=============================================================================
// P_07_Battery_InteroBatteryEast
//=============================================================================
class P_07_Battery_InteroBatteryEast extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeBatteryEast;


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

    strOutput = strOutput @ "AlreadySpokeBatteryEast =" @ AlreadySpokeBatteryEast $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier13')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeBatteryEast = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroBatteryEast:
    Log("This pattern controls the interrogation of the guard on in the East Battery.");
    CheckVariables(V07_Battery(Level.VarObject).MissileObjectiveComplete, PEDOT_Equal, 1, 'AfterMissileAbort');
    CheckVariables(AlreadySpokeBatteryEast, PEDOT_Equal, 1, 'RandomBarkBatteryEast');
    ChangeVariableValue(AlreadySpokeBatteryEast, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_120_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_120_02Yon', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_120_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_120_04Yon', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_120_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_120_06Yon', 1, , , 0, false);
    EndConversation(false);
AfterMissileAbort:
    End();
RandomBarkBatteryEast:
    JumpRandom('FirstRandomBarkBatteryEast', 0.40, 'SecondRandomBarkBatteryEast', 0.70, 'ThirdRandomBarkBatteryEast', 1.00, , , ,);
    End();
FirstRandomBarkBatteryEast:
    Speech(Localize("P_07_Battery_InteroBatteryEast", "Speech_0016L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_INT_07_120_07Yon', 1, 0, , 0, false);
    EndConversation(false);
    End();
SecondRandomBarkBatteryEast:
    Speech(Localize("P_07_Battery_InteroBatteryEast", "Speech_0017L", "Localization\\P_07_Battery"), Sound'SCX_Voice_07Battery.Play_INT_07_120_08Yon', 1, 0, , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

