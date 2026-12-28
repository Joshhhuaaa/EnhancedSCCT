//=============================================================================
// P_03_Bank_GardenSensors
//=============================================================================
class P_03_Bank_GardenSensors extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Water.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int FountainOn;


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

    strOutput = strOutput @ "FountainOn =" @ FountainOn $ "LINE_BREAK";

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
        if (A.name == 'SM_Garden_Statue01_BNK_0')
            SoundActors[0] = A;
        if (A.name == 'ESprinkler25')
            SoundActors[1] = A;
        if (A.name == 'ESprinkler28')
            SoundActors[2] = A;
    }

    if (!bInit)
    {
		bInit = true;
    FountainOn = 1;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern handles motion sensors for the bank, triggering lights as they detect movement.");
GardenSwitch:
    Log("When the braker is being switched, fountain effetc going on or off");
    CheckVariables(FountainOn, PEDOT_Equal, 1, 'GardenSwitchB');
    ChangeVariableValue(FountainOn, 1, PEDVMT_SetTo);
    SendUnrealEvent('MotionPower', 'Activate');
    SendUnrealEvent('EmitFounD', 'Activate');
    SendUnrealEvent('EmitFounC', 'Activate');
    SendUnrealEvent('EmitFounB', 'Activate');
    SendUnrealEvent('EmitFounA', 'Activate');
    SendUnrealEvent('FountainMesh', 'Toggle');
	SoundActors[0].PlaySound(Sound'SCX_Water.Play_Sfx_Fountain_1', SLOT_SFX, 0.0f, FADE_LINEAR, 60.0f, true);
    End();
GardenSwitchB:
    Log("When the braker is being switched, fountain effetc going off");
    ChangeVariableValue(FountainOn, 0, PEDVMT_SetTo);
    SendUnrealEvent('MotionPower', 'Deactivate');
    SendUnrealEvent('EmitFounD', 'Deactivate');
    SendUnrealEvent('EmitFounC', 'Deactivate');
    SendUnrealEvent('EmitFounB', 'Deactivate');
    SendUnrealEvent('EmitFounA', 'Deactivate');
    SendUnrealEvent('FountainMesh', 'Toggle');
	SoundActors[0].PlaySound(Sound'SCX_Water.Stop_Sfx_Fountain_1', SLOT_SFX);
    SendPatternEvent('SamGen', 'SamGenericsDark');
    End();
GardenFrontMotionSensorA:
    Log("When Sam triggers the first motion sensor in the front garden.");
    SendUnrealEvent('MotionLigSwitsA', 'Activate');
    End();
GardenFrontMotionSensorB:
    Log("When Sam triggers the second motion sensor in the front garden.");
    SendUnrealEvent('MotionLigSwitsB', 'Activate');
    End();
GardenFrontMotionSensorC:
    Log("When Sam triggers the third motion sensor in the front garden.");
    SendUnrealEvent('MotionLigSwitsC', 'Activate');
    End();
RamonS:
    Log("RamonS");
    ChangeVariableValue(V03_Bank(Level.VarObject).RamonSearched, 1, PEDVMT_SetTo);
    End();
SprinklersGardenSensors:
    Log("When Sam turns on the valve.");
    CheckVariables(V03_Bank(Level.VarObject).SpinklerIsOn, PEDOT_Equal, 1, 'TheEnd');
	SoundActors[1].PlaySound(Sound'SCX_Water.Play_Sfx_Gsplinkler_Idle_1', SLOT_SFX);
	SoundActors[2].PlaySound(Sound'SCX_Water.Play_Sfx_Gsplinkler_Idle_1', SLOT_SFX);
    ChangeVariableValue(V03_Bank(Level.VarObject).SpinklerIsOn, 1, PEDVMT_SetTo);
    SendUnrealEvent('GrndSprinklerA', 'Activate');
    End();
TheEnd:
    Log("Ends pattern");
    End();
PEDEnd:
    End();
}

