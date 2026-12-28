//=============================================================================
// P_01_Lighthouse_IntHighTechGun
//=============================================================================
class P_01_Lighthouse_IntHighTechGun extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Gun.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int GunLoopFirstTime;
var int IntHighTechGunPlayed;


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

    strOutput = strOutput @ "GunLoopFirstTime =" @ GunLoopFirstTime $ "LINE_BREAK";
    strOutput = strOutput @ "IntHighTechGunPlayed =" @ IntHighTechGunPlayed $ "LINE_BREAK";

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
        if (A.name == 'ESoundTrigger30')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    GunLoopFirstTime = 0;
    IntHighTechGunPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
BeginHighTechGunInt:
    Log("Handles the interrogation of the guard with the high tech gun.");
    CheckFlags(IntHighTechGunPlayed, true, 'HighTechIntLoop');
    SetFlags(IntHighTechGunPlayed, true);
    BeginConversation(TR_INTERROGATION, 2, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_02Fel', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_04Fel', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_06Fel', 1, , , 0, false);
    CheckVariables(V01_Lighthouse(Level.VarObject).SamWitnessMorgenholtTorture, PEDOT_Equal, 1, 'PlayerWitnessedTorture');
    Log("Player hasn't witnessed Morgenholt torture.");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_07Fis', 0, , , 0, false);
    AddNote("Localization\\P_01_Lighthouse", "P_01_Lighthouse_IntHighTechGun", "Note_0014L");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_08Fel', 1, , , 0, false);
    EndConversation(false);
    End();
PlayerWitnessedTorture:
    Log("Jump here if Player HAS witnessed Morgenholt torture.");
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_10Fel', 1, , , 0, false);
    EndConversation(false);
    End();
HighTechIntLoop:
    Log("Loops");
    JumpRandom('HighTechIntLoop1', 0.50, 'HighTechIntLoop2', 1.00, , , , , ,);
HighTechIntLoop1:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_11Fel', 1, , , 0, false);
    EndConversation(false);
    End();
HighTechIntLoop2:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_030_12Fel', 1, , , 0, false);
    EndConversation(false);
    End();
    Log("");
    Log("Controls the faked gun sound of the HighTechGunGuy before NPCControl takes over.");
GunLoop:
    Sleep(1 + FRand() * (2.5 - 1));
    JumpRandom('SingleShot', 0.20, 'PaPam', 0.50, 'Burst', 0.75, 'ShortBurst', 1.00, ,);
SingleShot:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Lighthouse_Aicw_Sin', SLOT_SFX);
    Jump('MeetHere');
PaPam:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Lighthouse_Aicw_Sin', SLOT_SFX);
    Sleep(0.2);
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Lighthouse_Aicw_Sin', SLOT_SFX);
    Jump('MeetHere');
ShortBurst:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Lighthouse_Aicw_Bur', SLOT_SFX);
    Sleep(0.9);
	SoundActors[0].PlaySound(Sound'SCX_Gun.StopNgo_Lighthouse_Aicw_Bur', SLOT_SFX);
    Jump('MeetHere');
Burst:
	SoundActors[0].PlaySound(Sound'SCX_Gun.Play_Lighthouse_Aicw_Bur', SLOT_SFX);
    Sleep(1.4);
	SoundActors[0].PlaySound(Sound'SCX_Gun.StopNgo_Lighthouse_Aicw_Bur', SLOT_SFX);
    Jump('MeetHere');
MeetHere:
    CheckVariables(GunLoopFirstTime, PEDOT_Equal, 0, 'ShortSleep');
    Sleep(10 + FRand() * (20 - 10));
    CheckVariables(V01_Lighthouse(Level.VarObject).gHighTechGunActivated, PEDOT_Equal, 0, 'GunLoop');
    End();
ShortSleep:
    Sleep(1 + FRand() * (2 - 1));
    ChangeVariableValue(GunLoopFirstTime, 1, PEDVMT_SetTo);
    Jump('GunLoop');
PEDEnd:
    End();
}

