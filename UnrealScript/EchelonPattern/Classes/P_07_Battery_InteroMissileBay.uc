//=============================================================================
// P_07_Battery_InteroMissileBay
//=============================================================================
class P_07_Battery_InteroMissileBay extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_07Battery.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadySpokeMissileBay;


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

    strOutput = strOutput @ "AlreadySpokeMissileBay =" @ AlreadySpokeMissileBay $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ENorthKoreanSoldier6')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadySpokeMissileBay = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
InteroMissileBay:
    Log("This pattern handles the interogation of the guy in the control room of the missile bay.");
    CheckVariables(V07_Battery(Level.VarObject).BaseOnRedAlert, PEDOT_Equal, 1, 'AfterRedAlert');
    CheckVariables(V07_Battery(Level.VarObject).SamHeardCriticalSpeech, PEDOT_Equal, 1, 'EndThisPattern');
    CheckVariables(AlreadySpokeMissileBay, PEDOT_Equal, 1, 'RandomBarkMissileBay');
    ChangeVariableValue(AlreadySpokeMissileBay, 1, PEDVMT_SetTo);
    AddNote("Localization\\P_07_Battery", "P_07_Battery_InteroMissileBay", "Note_0016L");
    AddNote("Localization\\P_07_Battery", "P_07_Battery_InteroMissileBay", "Note_0017L");
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_02Zan', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_04Zan', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_05Fis', 0, , , 0, false);
    EndConversation(false);
    End();
AfterRedAlert:
    Log("This pattern handles the interogation of the guy in the control room of the missile bay... AFTER RED ALERT!");
    CheckVariables(AlreadySpokeMissileBay, PEDOT_Equal, 1, 'RandomBarkMissileBay');
    ChangeVariableValue(AlreadySpokeMissileBay, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_06Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_07Zan', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_08Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_09Zan', 1, , , 0, false);
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_10Fis', 0, , , 0, false);
    EndConversation(false);
    End();
RandomBarkMissileBay:
    JumpRandom('FirstRandomBarkMissileBay', 0.50, 'SecondRandomBarkMissileBay', 1.00, , , , , ,);
    End();
FirstRandomBarkMissileBay:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_11Zan', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomBarkMissileBay:
    Talk(Sound'SCX_Voice_07Battery.Play_INT_07_050_12Zan', 1, , , 0, false);
    EndConversation(false);
EndThisPattern:
    End();
PEDEnd:
    End();
}

