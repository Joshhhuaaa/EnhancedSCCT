//=============================================================================
// P_01_Lighthouse_IntTortureGuard
//=============================================================================
class P_01_Lighthouse_IntTortureGuard extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_01LightHouse.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int IntTorturePlayed;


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

    strOutput = strOutput @ "IntTorturePlayed =" @ IntTorturePlayed $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
    }

    if (!bInit)
    {
		bInit = true;
    IntTorturePlayed = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This Pattern controls the interrogation of one of the Torture Guards.  For various reasons, which I won't get into now, it also controls the flickering of the lights in the stairwell, ampitheatre and torture room itself.");
BegineTortureGuardInt:
    Log("Handles the interrogation of one of the guards torturing Morgenholt.");
    CheckVariables(IntTorturePlayed, PEDOT_Equal, 1, 'IntTortureGuardLoop');
    ChangeVariableValue(IntTorturePlayed, 1, PEDVMT_SetTo);
    BeginConversation(TR_INTERROGATION, 3, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_01Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_02Hor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_03Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_04Hor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_05Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_06Hor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_07Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_08Hor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_09Fis', 0, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_10Hor', 1, , , 0, false);
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_11Fis', 0, , , 0, false);
    EndConversation(false);
    End();
IntTortureGuardLoop:
    Log("Loops");
    JumpRandom('IntTortureGuardLoop1', 0.50, 'IntTortureGuardLoop2', 1.00, , , , , ,);
IntTortureGuardLoop1:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_12Hor', 1, , , 0, false);
    EndConversation(false);
    End();
IntTortureGuardLoop2:
    Talk(Sound'SCX_Voice_01LightHouse.Play_INT_01_050_13Hor', 1, , , 0, false);
    EndConversation(false);
    End();
    Log("");
    Log("Control the flickering lights during the torture scenes");
FlickerLights:
    Log("Flickers the lights in a random way.  Note: though the code flickers multiple lights, it's only the light in the Torture dungeon that flickers now.");
Loop:
    JumpRandom('DeactivateAll', 0.00, 'DeactivateNear', 0.00, 'DeactivateSpot', 1.00, , , ,);
DeactivateAll:
    SendUnrealEvent('TortureSpotlight', 'Deactivate');
    SendUnrealEvent('StairwellTopLight', 'Deactivate');
    SendUnrealEvent('AmpitheatreLight', 'Deactivate');
    Jump('Pause');
DeactivateNear:
    SendUnrealEvent('TortureSpotlight', 'Deactivate');
    SendUnrealEvent('AmpitheatreLight', 'Deactivate');
    Jump('Pause');
DeactivateSpot:
    SendUnrealEvent('TortureSpotlight', 'Deactivate');
Pause:
    Sleep(0.01 + FRand() * (0.05 - 0.01));
ActivateAll:
    SendUnrealEvent('TortureSpotlight', 'Activate');
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, PEDOT_Equal, 0, 'FinishIt');
    Sleep(0.01 + FRand() * (0.2 - 0.01));
    CheckVariables(V01_Lighthouse(Level.VarObject).gMorgenholtTorturing, PEDOT_Equal, 0, 'FinishIt');
    Jump('Loop');
FinishIt:
    End();
PEDEnd:
    End();
}

