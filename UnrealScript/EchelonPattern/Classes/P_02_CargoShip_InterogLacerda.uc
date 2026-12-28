//=============================================================================
// P_02_CargoShip_InterogLacerda
//=============================================================================
class P_02_CargoShip_InterogLacerda extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_02CargoShip.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FirstInterogateDone;
var int InterogationFinished;
var int UndetectFinalPartDone;
var int UndetectFirstPartDone;
var int UndetectSecondPartDone;
var int UndetectThirdPartDone;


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

    strOutput = strOutput @ "FirstInterogateDone =" @ FirstInterogateDone $ "LINE_BREAK";
    strOutput = strOutput @ "InterogationFinished =" @ InterogationFinished $ "LINE_BREAK";
    strOutput = strOutput @ "UndetectFinalPartDone =" @ UndetectFinalPartDone $ "LINE_BREAK";
    strOutput = strOutput @ "UndetectFirstPartDone =" @ UndetectFirstPartDone $ "LINE_BREAK";
    strOutput = strOutput @ "UndetectSecondPartDone =" @ UndetectSecondPartDone $ "LINE_BREAK";
    strOutput = strOutput @ "UndetectThirdPartDone =" @ UndetectThirdPartDone $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EHugoLacerda0')
            Members[1] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    FirstInterogateDone = 0;
    InterogationFinished = 0;
    UndetectFinalPartDone = 0;
    UndetectFirstPartDone = 0;
    UndetectSecondPartDone = 0;
    UndetectThirdPartDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("P_InterogLacerda******************Start Interogation*********");
    CheckVariables(V02_CargoShip(Level.VarObject).AlarmBaseAlertLevel, PEDOT_Equal, 0, 'IntrerogLacerdaUndetected');
    CheckVariables(InterogationFinished, PEDOT_Equal, 1, 'JumpRandomSentences');
    CheckVariables(FirstInterogateDone, PEDOT_Equal, 1, 'detectedSecInterogation');
    Log("P_InterogLacerda******************(Comment) Interogation if Fisher have been detected");
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_02Lac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_04Lac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_06Lac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_08Lac', 1, , , 0, false);
    EndConversation(false);
    Log("P_InterogLacerda*************************(Comment)**Set Flag Interogation Finished To TRUE");
    ChangeVariableValue(FirstInterogateDone, 1, PEDVMT_SetTo);
    End();
detectedSecInterogation:
    Log("P_InterogLacerda*****************(Label)*detectedSecInterogation*********");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_10Lac', 1, , , 0, false);
    Log("P_InterogLacerda****************************(Comment)**Send Pattern Event *BonusObjCompleted* To > P_Obj");
    SendPatternEvent('Obj', 'ContactObjCompleted');
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_11Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_12Lac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_13Fis', 0, , , 0, false);
    EndConversation(false);
    ChangeVariableValue(InterogationFinished, 1, PEDVMT_SetTo);
    End();
IntrerogLacerdaUndetected:
    Log("P_IntrerogLacerdaUnde************************(Comment) IntrerogLacerdaUndetected");
    CheckVariables(UndetectFinalPartDone, PEDOT_Equal, 1, 'JumpRandomSentences');
    CheckVariables(UndetectThirdPartDone, PEDOT_Equal, 1, 'IntreogLastPart');
    CheckVariables(UndetectSecondPartDone, PEDOT_Equal, 1, 'IntreogThirdPart');
    CheckVariables(UndetectFirstPartDone, PEDOT_Equal, 1, 'IntreogSecondPart');
    BeginConversation(TR_INTERROGATION, 1, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_02Lac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_04Lac', 1, , , 0, false);
    EndConversation(false);
    Log("P_IntrerogLacerdaUnde************************(Comment)**Set Flag First Part Finished To TRUE");
    ChangeVariableValue(UndetectFirstPartDone, 1, PEDVMT_SetTo);
    CheckVariables(V02_CargoShip(Level.VarObject).LacerdaIsInOrOut, PEDOT_Equal, 1, 'ForceEndFirstPart');
    CheckVariables(V02_CargoShip(Level.VarObject).BodyGuardDead, PEDOT_Equal, 1, 'ForceEndFirstPart');
    Log("P_IntrerogLacerdaUnde************************(Comment)**Send Pattern Event *DamFirstIntervInLacerdasInterogation* To >P_DisplaceEliteOne ");
    SendPatternEvent('MemorableM', 'DamFirstIntervInLacerdasInterogation');
    End();
ForceEndFirstPart:
    Log("P_IntrerogLacerdaUnde************************(Label)**ForceEndFirstPart (Undetected)");
    End();
IntreogSecondPart:
    Log("P_IntrerogLacerdaUnde************************(Label)**IntreogSecondPart");
    CheckVariables(V02_CargoShip(Level.VarObject).LacerdaIsInOrOut, PEDOT_Equal, 1, 'ForceJumpThirdPart');
    CheckVariables(V02_CargoShip(Level.VarObject).BodyGuardDead, PEDOT_Equal, 1, 'ForceJumpThirdPart');
    SendPatternEvent('MemorableM', 'DontGo');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_06Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_07Lac', 1, , , 0, false);
    EndConversation(false);
    Log("P_IntrerogLacerdaUnde************************(Comment)**Set Flag Second Part Finished To TRUE");
    ChangeVariableValue(UndetectSecondPartDone, 1, PEDVMT_SetTo);
    Log("P_IntrerogLacerdaUnde************************(Comment)**Send Pattern Event *DamSecondIntervInLacerdasInterogation* To >P_DisplaceEliteOne ");
    SendPatternEvent('MemorableM', 'DamSecondIntervInLacerdasInterogation');
    End();
IntreogThirdPart:
    Log("P_IntrerogLacerdaUnde************************(Label)**IntreogThirdPart");
    SendPatternEvent('MemorableM', 'DontGo');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_09Lac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_10Fis', 0, , , 0, false);
ForceJumpThirdPart:
    Log("P_IntrerogLacerdaUnde************************(Label)**ForceJumpThirdPart (Undetected)");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_11Lac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_12Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_13Lac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_14Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_15Lac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_16Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_17Lac', 1, , , 0, false);
    EndConversation(false);
    Log("P_IntrerogLacerdaUnde************************(Comment)**Set Flag Third Part Finished To TRUE and Send Pattern Event *BonusObjCompleted* To > P_Obj");
    SendPatternEvent('Obj', 'BonusObjCompleted');
    ChangeVariableValue(UndetectThirdPartDone, 1, PEDVMT_SetTo);
    CheckVariables(V02_CargoShip(Level.VarObject).LacerdaIsInOrOut, PEDOT_Equal, 1, 'ForceEndThirdPart');
    Log("P_IntrerogLacerdaUnde************************(Comment)**Send Pattern Event *DamThirdIntervInLacerdasInterogation* To >P_DisplaceEliteOne ");
    SendPatternEvent('MemorableM', 'DamThirdIntervInLacerdasInterogation');
    End();
ForceEndThirdPart:
    Log("P_IntrerogLacerdaUnde************************(Label)**ForceEndThirdPart (Undetected)");
    ChangeVariableValue(UndetectFinalPartDone, 1, PEDVMT_SetTo);
    End();
IntreogLastPart:
    Log("P_IntrerogLacerdaUnde************************(Label)**IntreogLastPart");
    SendPatternEvent('MemorableM', 'DontGo');
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_19Lac', 1, , , 0, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_20Fis', 0, , , 0, false);
    EndConversation(false);
    Log("P_IntrerogLacerdaUnde************************(Comment)**Set Flag Interogation Finished To TRUE");
    ChangeVariableValue(UndetectFinalPartDone, 1, PEDVMT_SetTo);
    End();
JumpRandomSentences:
    Log("P_IntrerogLacerdaUnde************************(Label)**JumpRandomSentences");
    JumpRandom('FirstRandomSentence', 0.34, 'SecondRandomSentence', 0.67, 'ThirdRandomSentence', 1.00, , , ,);
    End();
FirstRandomSentence:
    Log("P_IntrerogLacerdaUnde************************(Label)**FirstRandomSentence");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_21Lac', 1, , , 0, false);
    EndConversation(false);
    End();
SecondRandomSentence:
    Log("P_InterogLacerda******************SecondRandomSentence*");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_SPC_02_020_22Lac', 1, , , 0, false);
    EndConversation(false);
    End();
ThirdRandomSentence:
    Log("P_InterogLacerda******************ThirdRandomSentence*");
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_02CargoShip.Play_INT_02_010_15Lac', 1, , , 0, false);
    EndConversation(false);
    End();
PEDEnd:
    End();
}

