//=============================================================================
// P_04_GCS_ConvCellPhoneChu
//=============================================================================
class P_04_GCS_ConvCellPhoneChu extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_54GSC.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Electronic.uax
#exec OBJ LOAD FILE=..\Sounds\SCX_Door.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int AlreadyPlayed;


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

    strOutput = strOutput @ "AlreadyPlayed =" @ AlreadyPlayed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;
    local Actor A;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'ELambert1')
            Members[1] = P.controller;
    }

    ForEach AllActors(class'Actor', A)
    {
        if (A.name == 'ESoundTrigger14')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    AlreadyPlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern deals with the conversation has on the cell phone and with his men.");
CellPhone:
    Log("This sound is the conversation that Chu has.");
    CheckVariables(AlreadyPlayed, PEDOT_Equal, 1, 'StopPlaying');
    ChangeVariableValue(AlreadyPlayed, 1, PEDVMT_SetTo);
	LatentPlaySound(0, Sound'SCX_Voice_54GSC.Play_CNV_54_000_01Chu', SLOT_Voice);
	LatentPlaySound(0, Sound'SCX_Voice_54GSC.Play_CNV_54_000_02Bae', SLOT_Voice);
	SoundActors[0].PlaySound(Sound'SCX_Electronic.Play_Sfx_Telephone_New_1', SLOT_Voice, 0.0f, FADE_LINEAR, 40.0f, true);
	LatentPlaySound(0, Sound'SCX_Voice_54GSC.Play_CNV_54_000_03Chu', SLOT_Voice);
	SoundActors[0].PlaySound(Sound'SCX_Door.StopAll', SLOT_Voice);
	LatentPlaySound(0, Sound'SCX_Voice_54GSC.Play_CNV_54_000_04Bae', SLOT_Voice);
	LatentPlaySound(0, Sound'SCX_Voice_54GSC.Play_CNV_54_000_05Chu', SLOT_Voice);
StopPlaying:
    End();
PEDEnd:
    End();
}

