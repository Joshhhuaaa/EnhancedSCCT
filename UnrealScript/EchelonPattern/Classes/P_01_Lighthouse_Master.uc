//=============================================================================
// P_01_Lighthouse_Master
//=============================================================================
class P_01_Lighthouse_Master extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ExtractionActivated;
var int HighFlyerTakenOut;
var int HighTechGunCommTriggered;
var int LighthouseLight;
var int LighthouseLightLowered;
var int LightShot;
var int OceanRaised;
var int TortureTriggered;


// EVENTS //////////////////////////////////////////////////////////////////////

function EventCallBack(EAIEvent Event, Actor TriggerActor)
{
    if (!bDisableMessages)
    {
        switch (Event.EventType)
        {
        case AI_DEAD:
            if (TriggerActor == Members[1])
                EventJump('NPCDisabled');
            break;
        case AI_UNCONSCIOUS:
            if (TriggerActor == Members[1])
                EventJump('NPCDisabled');
        default:
            break;
        }
    }
}

// GetVariableValueStrings
function String GetVariableValueStrings()
{
    local String strOutput;

    strOutput = strOutput @ "ExtractionActivated =" @ ExtractionActivated $ "LINE_BREAK";
    strOutput = strOutput @ "HighFlyerTakenOut =" @ HighFlyerTakenOut $ "LINE_BREAK";
    strOutput = strOutput @ "HighTechGunCommTriggered =" @ HighTechGunCommTriggered $ "LINE_BREAK";
    strOutput = strOutput @ "LighthouseLight =" @ LighthouseLight $ "LINE_BREAK";
    strOutput = strOutput @ "LighthouseLightLowered =" @ LighthouseLightLowered $ "LINE_BREAK";
    strOutput = strOutput @ "LightShot =" @ LightShot $ "LINE_BREAK";
    strOutput = strOutput @ "OceanRaised =" @ OceanRaised $ "LINE_BREAK";
    strOutput = strOutput @ "TortureTriggered =" @ TortureTriggered $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EPeoplesVoiceSoldier5')
            Members[1] = P.controller;
        if (P.name == 'ELambert0')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    ExtractionActivated = 0;
    HighFlyerTakenOut = 0;
    HighTechGunCommTriggered = 0;
    LighthouseLight = 1;
    LighthouseLightLowered = 0;
    LightShot = 0;
    OceanRaised = 0;
    TortureTriggered = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This is the Master Pattern.  High level control for everything in the level.");
Start:
    Log("Initialize Master Pattern");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInBeachCave, 1, PEDVMT_SetTo);
    SendPatternEvent('Objectives', 'Start');
    SendPatternEvent('NPCControl', 'Start');
    End();
MorgenholtTorture:
    Log("Trigger the patterns and events to create the Morgenholt Torture sequence");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gStartTorture, 1, PEDVMT_SetTo);
    End();
MorgenholtTorturePrep:
    Log("Starts the loop to prepare the morgenholt torture sequence.");
    CheckVariables(TortureTriggered, PEDOT_Equal, 1, 'SkipTorturePrep');
    Log("checked");
    SendPatternEvent('CnvMorgenholt', 'TortureLoop');
    ChangeVariableValue(TortureTriggered, 1, PEDVMT_SetTo);
    End();
SkipTorturePrep:
    Log("skipped torture");
    End();
MorgenholtIsDead:
    Log("Sam enters the torture room and has a conversation with Lambert about Morgenholt being dead.");
    SendPatternEvent('Communications', 'MorgenholtRoom');
    End();
HighTechGunsComm:
    Log("Trigger the conversation between Lambert and Sam about High tech guns (if needed)");
    CheckVariables(HighTechGunCommTriggered, PEDOT_Equal, 1, 'HighTechCommSkip');
    SendPatternEvent('Communications', 'HighTechGuns');
HighTechCommTriggered:
    ChangeVariableValue(HighTechGunCommTriggered, 1, PEDVMT_SetTo);
HighTechCommSkip:
    End();
    Log("");
    Log("Level Finish Patterns");
LighthouseLightSwitched:
    Log("Light Switch Toggled");
    CheckVariables(LightShot, PEDOT_Equal, 2, 'SkipLevelFinish');
    CheckVariables(LightShot, PEDOT_Equal, 1, 'SkipToggle');
    SendUnrealEvent('SuperShaft', 'Toggle');
SkipToggle:
    CheckVariables(LighthouseLight, PEDOT_Equal, 1, 'LightOff');
    Log("Light has been switched on");
    ChangeVariableValue(LighthouseLight, 1, PEDVMT_SetTo);
    CheckVariables(ExtractionActivated, PEDOT_Equal, 1, 'EverythingUnReady');
    End();
LightOff:
    Log("Light has been switched off");
    SendPatternEvent('SamProgress', 'SamGenericsDark');
    ChangeVariableValue(LighthouseLight, 0, PEDVMT_SetTo);
    CheckVariables(V01_Lighthouse(Level.VarObject).gPrimariesComplete, PEDOT_Equal, 0, 'SkipLevelFinish');
    Jump('CheckNPCState');
LightShot:
    Log("The lighthouse light has been shot.  If both lights have been shot, check to see if the NPC is disabled.");
    CheckVariables(LightShot, PEDOT_Equal, 1, 'SkipToggle_Shot');
    CheckVariables(LighthouseLight, PEDOT_Equal, 0, 'SkipToggle_Shot');
    SendUnrealEvent('SuperShaft', 'Toggle');
SkipToggle_Shot:
    ChangeVariableValue(LightShot, 1, PEDVMT_IncreaseBy);
    CheckVariables(V01_Lighthouse(Level.VarObject).gPrimariesComplete, PEDOT_Equal, 0, 'SkipLevelFinish');
    CheckVariables(LighthouseLight, PEDOT_Equal, 0, 'SkipLevelFinish');
    CheckVariables(LightShot, PEDOT_Equal, 2, 'TwoLightsShot');
    End();
TwoLightsShot:
    Log("Two lights have been shot out.  Do 'Two lights have been shot out' stuff.");
    SendPatternEvent('SamProgress', 'SamGenericsDark');
    Jump('CheckNPCState');
NPCDisabled:
    Log("High Faller Taken Out");
    CheckVariables(HighFlyerTakenOut, PEDOT_Equal, 1, 'SkipLevelFinish');
    ChangeVariableValue(HighFlyerTakenOut, 1, PEDVMT_SetTo);
    CheckVariables(V01_Lighthouse(Level.VarObject).gPrimariesComplete, PEDOT_Equal, 0, 'SkipLevelFinish');
    CheckVariables(LighthouseLight, PEDOT_Equal, 0, 'EverythingReady');
    CheckVariables(LightShot, PEDOT_Equal, 2, 'EverythingReady');
    End();
StartMariaNarcissa:
    Log("Starts the Maria Narcissa conversation for real.");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gTriggerMariaNarcissa, 1, PEDVMT_SetTo);
    End();
PrimariesComplete:
    Log("Primary Objectives Complete.  Check for level finish conditions (light off, npc dead)");
    CheckVariables(LighthouseLight, PEDOT_Equal, 0, 'CheckNPCState');
    CheckVariables(LightShot, PEDOT_Equal, 2, 'CheckNPCState');
    End();
CheckNPCState:
    Log("Checks the state of the NPC");
    CheckNPCState(1, 'EverythingReady', NPCState_Dead);
    CheckNPCState(1, 'EverythingReady', NPCState_Unconscious);
    CheckVariables(HighFlyerTakenOut, PEDOT_Equal, 1, 'EverythingReady');
    End();
SkipLevelFinish:
    Log("Skip Level Finish - all conditions not yet met.");
    End();
EverythingUnReady:
    Log("The stupid player has turned the light back on again.  Disable the Extraction.");
    ChangeVariableValue(ExtractionActivated, 0, PEDVMT_SetTo);
    Jump('TriggerExtractInteract');
EverythingReady:
    Log("TriggerInteractions for extraction");
    ChangeVariableValue(ExtractionActivated, 1, PEDVMT_SetTo);
TriggerExtractInteract:
    SendUnrealEvent('ExtractInteract0');
    SendUnrealEvent('ExtractInteract1');
    SendUnrealEvent('ExtractInteract2');
    SendUnrealEvent('ExtractInteract3');
    SendUnrealEvent('ExtractInteract4');
    SendUnrealEvent('ExtractInteract5');
    SendUnrealEvent('ExtractInteract6');
    SendUnrealEvent('ExtractInteract7');
    SendUnrealEvent('ExtractInteract8');
    SendUnrealEvent('ExtractInteract9');
    SendUnrealEvent('ExtractInteract10');
    SendUnrealEvent('ExtractInteract11');
    End();
ThisIsTheEnd:
    SendPatternEvent('Objectives', 'ExtractionReached');
    EndMission(true, 0);
    End();
    Log("");
    Log("God patterns having to do with raising and lowering parts of the map to improve graphics performance.");
ToggleLighthouseLight:
    Log("Raises or lowers the lighthouse light.   NOTE:  LighthouseLightLowered = 0 means that the lighthouse light is visible.");
    SendUnrealEvent('WhateverIWant');
    CheckVariables(LighthouseLightLowered, PEDOT_Equal, 0, 'LightIsGoingDown');
    ChangeVariableValue(LighthouseLightLowered, 0, PEDVMT_SetTo);
    End();
LightIsGoingDown:
    ChangeVariableValue(LighthouseLightLowered, 1, PEDVMT_SetTo);
    End();
RaiseLighthouseLight:
    Log("Raises the lighthouse light.");
    CheckVariables(LighthouseLightLowered, PEDOT_Equal, 0, 'SkipRaisingLowering');
    SendUnrealEvent('WhateverIWant');
    ChangeVariableValue(LighthouseLightLowered, 0, PEDVMT_SetTo);
    End();
LowerLighthouseLightAndGrim:
    Log("Possibly triggers a Grimsdottir comm, and lowers the lighthouse light.");
LowerLighthouseLight:
    Log("Lowers the lighthouse light.");
    CheckVariables(LighthouseLightLowered, PEDOT_Equal, 1, 'SkipRaisingLowering');
    SendUnrealEvent('WhateverIWant');
    ChangeVariableValue(LighthouseLightLowered, 1, PEDVMT_SetTo);
SkipRaisingLowering:
    End();
LowerOcean:
    Log("Lowers the ocean past the bsp to keep it from being rendered");
    CheckVariables(OceanRaised, PEDOT_Equal, 0, 'SkipRaisingLowering');
    SendUnrealEvent('RaiseTheOcean');
    ChangeVariableValue(OceanRaised, 0, PEDVMT_SetTo);
    End();
RaiseOcean:
    Log("Raises the ocean so that it is rendered.");
    CheckVariables(OceanRaised, PEDOT_Equal, 1, 'SkipRaisingLowering');
    SendUnrealEvent('RaiseTheOcean');
    ChangeVariableValue(OceanRaised, 1, PEDVMT_SetTo);
    End();
    Log("");
    Log("Other God patterns");
MorgenholtLightOCPd:
    Log("The Morgenholt Light has been OCPd");
    SendPatternEvent('CnvMorgenholt', 'OCP_Interrupt');
    Log("sent event");
    End();
EnterCourtyard:
    Log("Triggers two patterns as Sam enters the courtyard.");
    SendPatternEvent('Communications', 'LambertInfoTemporary');
    SendPatternEvent('CnvRainPatrol', 'BeginRainPatrolConv');
    SendPatternEvent('SamProgress', 'SamGenericsRain');
    End();
    Log("");
MissionBriefings:
    Log("");
    Log("Below are the Mission Briefings which a played before the level starts.   NOTE: use Lambert pawn for now");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_01_Lighthouse_Master", "Speech_0001L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_BRF_01_000_01Lam', 2, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Master", "Speech_0002L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_BRF_01_000_02Gri', 2, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Master", "Speech_0003L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_BRF_01_000_03Red', 2, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Master", "Speech_0004L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_BRF_01_000_04Par', 2, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Master", "Speech_0005L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_BRF_01_000_05She', 2, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Master", "Speech_0006L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_SPC_01_020_01ODe', 2, 0, , 0, false);
    Speech(Localize("P_01_Lighthouse_Master", "Speech_0007L", "Localization\\P_01_Lighthouse"), Sound'SCX_Voice_01LightHouse.Play_SPC_01_020_03ODe', 2, 0, , 0, false);
    EndConversation(false);
PEDEnd:
    End();
}

