//=============================================================================
// P_01_Lighthouse_DeathControl
//=============================================================================
class P_01_Lighthouse_DeathControl extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('CaptainChoked');
            else if (TriggerActor == Members[2])
                EventJump('RadioGuyDead');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('CaptainChoked');
            else if (TriggerActor == Members[2])
                EventJump('RadioGuyDead');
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
        if (P.name == 'EPeoplesVoiceSergent0')
            Members[1] = P.controller;
        if (P.name == 'EPeoplesVoiceTechnician2')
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
    Log("Handles various events that occur when an NPC dies.  This pattern is here to ensure that the events go through, even if the NPC is involved in a conversation.");
CaptainChoked:
    Log("The Captain has been choked.  Spawn some comms if needed.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gCaptainGrabbed, PEDOT_Equal, 0, 'SkipAllThis');
    CheckVariables(V01_Lighthouse(Level.VarObject).gLacerdaGoneSegundo, PEDOT_Equal, 0, 'LamberTemporaryComm');
    Log("Captain has been taken out without talking about the Lacerda objective.");
    Sleep(1);
    SendPatternEvent('Communications', 'ScratchLacerda');
    Sleep(2);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gLacerdaGoneSegundo, 0, PEDVMT_SetTo);
LamberTemporaryComm:
    CheckVariables(V01_Lighthouse(Level.VarObject).gCaptainGrabbed, PEDOT_Equal, 1, 'CaptainGrabbedFinish');
    Log("The Captain has been grabbed, and Lambert wanted to say his bit about the temporary setup at the same time.  Retrigger the Temporary setup comm.");
    SendPatternEvent('Communications', 'LambertInfoTemporary');
CaptainGrabbedFinish:
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gCaptainGrabbed, 0, PEDVMT_SetTo);
SkipAllThis:
    End();
    Log("");
    Log("Below is the logic to take care of most cases when the radio guy is shot.  If he's shot within 3 seconds of the radio, a special comm is sent, hence the slightly complicated logic.");
RadioGuyDead:
    Log("The Radio Guy has been shot!  Oh my god!");
    EndConversation(false);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioGuyDead, 1, PEDVMT_SetTo);
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioDestructionTimeout, PEDOT_Equal, 1, 'StandardRadioGuyDead');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioDestroyed, PEDOT_Equal, 1, 'RadioGuyOverkill');
    Sleep(3);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioGuyDeadTimeout, 1, PEDVMT_SetTo);
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioDestroyed, PEDOT_Equal, 1, 'RadioGuyOverkill');
    Jump('StandardRadioGuyDead');
RadioGuyOverkill:
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioConversationProgress, PEDOT_Equal, 1, 'RadioGuyOverkillConvDone');
    SendPatternEvent('Communications', 'GrimRadioDestroyKillBeforeConv');
    SendPatternEvent('Objectives', 'BonusObjectiveCompleteNoChecks');
    End();
RadioGuyOverkillConvDone:
    SendPatternEvent('Communications', 'GrimRadioDestroyKillAfterConv');
    SendPatternEvent('Objectives', 'BonusObjectiveCompleteNoChecks');
    End();
StandardRadioGuyDead:
    CheckVariables(V01_Lighthouse(Level.VarObject).gIntRadioRoomPlayed, PEDOT_Equal, 1, 'PostInterrogationRadioGuyDead');
    MultipleCheck(2, 2, 0, 0, 1, 1, 0, 0, V01_Lighthouse(Level.VarObject).gRadioConversationProgress, V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, 0, 0, 1, 0, 0, 0, 'RadioGuyDeadMariaNarcissaNoted');
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioConversationProgress, PEDOT_Equal, 1, 'RadioGuyDeadConvHeard');
    CheckVariables(V01_Lighthouse(Level.VarObject).gGrimMariaNarcissaNoted, PEDOT_Equal, 1, 'RadioGuyDeadMariaNarcissaNoted');
    Log("Check to see if Sam has already been berated for destroying the radio.  If so, don't worry about this...");
    CheckVariables(V01_Lighthouse(Level.VarObject).gRadioSamScolded, PEDOT_Equal, 1, 'RadioGuyDeadConvHeard');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioSamScolded, 1, PEDVMT_SetTo);
    SendPatternEvent('Communications', 'GrimKillOperatorNoConv');
    End();
RadioGuyDeadMariaNarcissaNoted:
    Log("The radio guy is dead, but we've noted that he was talking about Maria Narcissa some way.");
    SendPatternEvent('Communications', 'GrimRadioHeard');
    End();
PostInterrogationRadioGuyDead:
    Log("This pattern triggers the Lambert and Grimsdottir communications when Thomas (the Radio Room NPC) gets killed or strangled after an interrogation.");
    CheckVariables(V01_Lighthouse(Level.VarObject).gEquipmentSourceFound, PEDOT_Equal, 1, 'PostInterrogationLongLacerda');
    SendPatternEvent('Communications', 'ScratchLacerdaShort');
    Sleep(5);
    SendPatternEvent('Communications', 'GrimRadioHeard');
    End();
PostInterrogationLongLacerda:
    SendPatternEvent('Communications', 'ScratchLacerda');
    End();
RadioGuyDeadConvHeard:
    Log("The radio guy is dead, but that's okay because we heard the conversation.");
    End();
PEDEnd:
    End();
}

