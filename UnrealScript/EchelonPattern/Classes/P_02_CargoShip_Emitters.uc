//=============================================================================
// P_02_CargoShip_Emitters
//=============================================================================
class P_02_CargoShip_Emitters extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCx_DestroyableObject.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Water.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int ExploDone;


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

    strOutput = strOutput @ "ExploDone =" @ ExploDone $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger27')
            SoundActors[0] = A;
        if (A.name == 'ESoundTrigger26')
            SoundActors[1] = A;
        if (A.name == 'ESoundTrigger25')
            SoundActors[2] = A;
        if (A.name == 'ESoundTrigger12')
            SoundActors[3] = A;
        if (A.name == 'ESoundTrigger23')
            SoundActors[4] = A;
    }

    if (!bInit)
    {
		bInit = true;
    ExploDone = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
StartExplo:
    Log("P_Emitters**************************************(Label)*****StartExplo");
    SendUnrealEvent('EVolumeExplo');
    EndConversation(true);
	SoundActors[0].PlaySound(Sound'SCx_DestroyableObject.Play_Sfx_Cargo_Explosion_1', SLOT_SFX, 0.0f, FADE_LINEAR, 119.9f, true);
    SendUnrealEvent('Emitter10');
    Sleep(0.05);
    SendUnrealEvent('Emitter14');
    SendUnrealEvent('Emitter29');
    SendUnrealEvent('Emitter31');
    Sleep(0.1);
    SendUnrealEvent('Emitter11');
    SendUnrealEvent('Emitter18');
    SendUnrealEvent('UpDoorFloodedEffect');
    Sleep(0.1);
    SendUnrealEvent('EFireVolume1');
    SendUnrealEvent('EFireVolume2');
    SendUnrealEvent('EFireVolume3');
    Sleep(0.05);
    SendUnrealEvent('UpDoorFloodedEffect');
    SendUnrealEvent('UpDoorFloodedEffect');
    Sleep(0.1);
    SendUnrealEvent('UpDoorFloodedEffect');
    SendUnrealEvent('UpDoorFloodedEffect');
    SendUnrealEvent('UpDoorFloodedEffect');
    Sleep(1);
	SoundActors[1].PlaySound(Sound'SCx_DestroyableObject.Play_Sfx_Cargo_Explosion_1', SLOT_SFX, 0.0f, FADE_LINEAR, 119.9f, true);
    SendUnrealEvent('BombonneExplo');
    Sleep(1);
	SoundActors[2].PlaySound(Sound'SCx_DestroyableObject.Play_Sfx_Cargo_Explosion_1', SLOT_SFX, 0.0f, FADE_LINEAR, 119.9f, true);
    SendUnrealEvent('CentalExplo');
    Sleep(2);
    EndMission(false, 0);
    End();
ExploAlreadyDone:
    Log("P_Emitters**************************************(Label)*****ExploAlreadyDone");
    End();
SetLacerdaIsInVariable:
    Log("P_Emitters**************************************(Label)*****SetLacerdaIsInVariable");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).LacerdaIsInOrOut, 0, PEDVMT_SetTo);
    End();
SetLacerdaIsOutVariable:
    Log("P_Emitters**************************************(Label)*****SetLacerdaIsOutVariable");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).LacerdaIsInOrOut, 1, PEDVMT_SetTo);
    End();
SetCaptainIsInVariable:
    Log("P_Emitters**************************************(Label)*****SetCaptainIsInVariable");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).CaptainPosition, 1, PEDVMT_SetTo);
    SendPatternEvent('obj', 'FindLacerdaObjCompletedSpecialCas');
    SendPatternEvent('MemorableM', 'TelePortLacerda');
    SendPatternEvent('LambertComms', 'SetFindLacerdaSpeechDoneEvenIfItsNot');
    End();
ShowPopUpMessageFindLac:
    Log("P_Emitters**************************************(Label)*****ShowPopUpMessageFindLac");
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_Emitters", "POPUPMESSAGE_0004", false, false);
    End();
ShowOppotunityPopUpMessage:
    Log("P_Emitters**************************************(Label)*****ShowOppotunityPopUpMessage");
    PopUpMessage("Localization\\P_02_CargoShip", "P_02_CargoShip_Emitters", "POPUPMESSAGE_0005", false, false);
    End();
ShowCabinetFilleBeacon:
    Log("P_Emitters**************************************(Label)*****ShowCabinetFilleBeacon******()****Hide Computer Beacon.");
    ChangeObjectiveBeaconStatus("TransitBeacon", false, , "", false);
    Sleep(1);
    ChangeObjectiveBeaconStatus("CabinetFilleBeacon", true, , "", false);
    End();
HideCabinetFilleBeacon:
    Log("P_Emitters**************************************(Label)*****HideCabinetFilleBeacon");
    ChangeObjectiveBeaconStatus("CabinetFilleBeacon", false, , "", false);
    End();
SetFisherIsIn:
    Log("P_Emitters**************************************(Label)*****SetFisherIsIn");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).FisherPosition, 1, PEDVMT_SetTo);
    End();
SetFisherIsOut:
    Log("P_Emitters**************************************(Label)*****SetFisherIsOut");
    ChangeVariableValue(V02_CargoShip(Level.VarObject).FisherPosition, 0, PEDVMT_SetTo);
    End();
SendShowerWaterSound:
    Log("P_LambertComms********************(Label)**SendShowerWaterSound");
	SoundActors[3].PlaySound(Sound'SCX_Water.Start_Shower_Idle', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    End();
SendPumpRoomWaterSound:
    Log("P_LambertComms********************(Label)**SendPumpRoomWaterSound");
	SoundActors[4].PlaySound(Sound'SCX_Water.Play_Sfx_WaterTube_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    End();
PEDEnd:
    End();
}

