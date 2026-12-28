//=============================================================================
// P_01_Lighthouse_SamProgress
//=============================================================================
class P_01_Lighthouse_SamProgress extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Barks_Sam.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int SaidDark;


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

    strOutput = strOutput @ "SaidDark =" @ SaidDark $ "LINE_BREAK";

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
    SaidDark = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("This pattern keeps track of how Sam continues along the lighthouse level.   This pattern also handles Sam's barks.");
SamEnterBeachCave:
    Log("Sam is on the Beach or in the Cave");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInBeachCave, 1, PEDVMT_SetTo);
    End();
SamEnterCavern:
    Log("Sam has entered the large cavern.");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInCavern, 1, PEDVMT_SetTo);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInBeachCave, 0, PEDVMT_SetTo);
    End();
SamEnterWineCellar:
    Log("Sam has entered the wine cellar area.");
    CheckVariables(V01_Lighthouse(Level.VarObject).SamInCavern, PEDOT_NotEqual, 1, 'SamExitWineCellar');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInCavern, 0, PEDVMT_SetTo);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInWineCellar, 1, PEDVMT_SetTo);
    End();
SamExitWineCellar:
    Log("Sam is actually exiting the wine cellar (back to the cavern)");
    CheckVariables(V01_Lighthouse(Level.VarObject).SamInWineCellar, PEDOT_NotEqual, 1, 'SamProgressError');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInCavern, 1, PEDVMT_SetTo);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInWineCellar, 0, PEDVMT_SetTo);
    End();
SamEnterAmpitheatre:
    Log("Sam has entered the Torture Chamber ampitheatre");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInWineCellar, 0, PEDVMT_SetTo);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInAmpitheatre, 1, PEDVMT_SetTo);
    End();
SamExitAmpitheatre:
    Log("Sam is actually exiting the ampitheatre chamber (back to the wine cellar)");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInWineCellar, 1, PEDVMT_SetTo);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInAmpitheatre, 0, PEDVMT_SetTo);
    End();
SamWitnessTorture:
    Log("Sam has witnessed the torture of Morgenholt.");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamWitnessMorgenholtTorture, 1, PEDVMT_SetTo);
    End();
SamEnterTortureChamber:
    Log("Sam has entered the Morgenholt torture chamber.");
    CheckVariables(V01_Lighthouse(Level.VarObject).SamInAmpitheatre, PEDOT_NotEqual, 1, 'SamExitTortureChamber');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInAmpitheatre, 0, PEDVMT_SetTo);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInTortureChamber, 1, PEDVMT_SetTo);
    End();
SamExitTortureChamber:
    Log("Sam is actually exiting the torture chamber (back to the ampitheatre)");
    CheckVariables(V01_Lighthouse(Level.VarObject).SamInWineCellar, PEDOT_NotEqual, 1, 'SamProgressError');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInAmpitheatre, 1, PEDVMT_SetTo);
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInTortureChamber, 0, PEDVMT_SetTo);
    End();
SamInTortureWindyPath:
    Log("Sam has entered the windy corridor between the Torture Dungeon and the Front Courtyard.");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInWindyPath, 1, PEDVMT_SetTo);
    End();
SamOutOfTortureWindyPath:
    Log("Sam has exited the windy corridor between the Torture Dungeon and the Front Courtyard.");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInWindyPath, 0, PEDVMT_SetTo);
    End();
SamEnterFrontCourtyard:
    Log("Sam has entered the front courtyard.");
    SendPatternEvent('Communications', 'GrimDataObj');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioFrontCourtyardAudible, 1, PEDVMT_SetTo);
    SendPatternEvent('RadioPlay', 'ListenAll');
    End();
SamExitFrontCourtyard:
    Log("Sam has exited the front courtyard.");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioFrontCourtyardAudible, 0, PEDVMT_SetTo);
    SendPatternEvent('RadioPlay', 'PlayCourtyardOff');
    End();
SamEnterRearCourtyard:
    Log("Sam has entered the rear courtyard");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInRearCourtyard, 1, PEDVMT_SetTo);
    End();
SamExitRearCourtyard:
    Log("Sam has exitted the rear courtyard");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).SamInRearCourtyard, 0, PEDVMT_SetTo);
    End();
SamEnterKeep:
    Log("Sam has entered the keep.");
    SendPatternEvent('KeepWaiting', 'Start_SittingAnims');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioKeepAudible, 1, PEDVMT_SetTo);
    SendPatternEvent('RadioPlay', 'ListenAll');
    End();
SamExitKeep:
    Log("Sam has exited the keep.");
    SendPatternEvent('KeepWaiting', 'Stop_Sitting');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioKeepAudible, 0, PEDVMT_SetTo);
    SendPatternEvent('RadioPlay', 'PlayKeepOff');
    End();
SamEnterSouthwestTower:
    Log("Sam has entered the southwest tower.");
    SendPatternEvent('IntTorture', 'Restart1');
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioSWTowerAudible, 1, PEDVMT_SetTo);
    SendPatternEvent('RadioPlay', 'ListenAll');
    End();
SamExitSouthwestTower:
    Log("Sam has exited the southwest tower.");
    ChangeVariableValue(V01_Lighthouse(Level.VarObject).gRadioSWTowerAudible, 0, PEDVMT_SetTo);
    SendPatternEvent('RadioPlay', 'PlaySWTowerOff');
    End();
SamEnterLookout:
    Log("Sam has entered the lookout area.");
SamEnterLighthouse:
    Log("Sam has entered the lighthouse.");
SamProgressError:
    Log("There is something wrong!  One of the variables isn't the way it should be!!!");
    End();
    Log("");
    Log("This pattern handles all scripted Sam comments");
SamGenericsRain:
    Log("Sam rain comments");
    Sleep(1 + FRand() * (3 - 1));
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Wea_LightRain', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsStinks:
    Log("Sam stinks comment");
    Sleep(0.25 + FRand() * (2 - 0.25));
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Env_Stinky', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsObjective:
    Log("Sam objective comment");
    Sleep(0.25);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_random_Sam_Sit_ObjDone', 0, , , 0, false);
    EndConversation(false);
    End();
SamGenericsDark:
    Log("Sam dark comment");
    CheckVariables(SaidDark, PEDOT_Equal, 1, 'TheEnd');
    ChangeVariableValue(SaidDark, 1, PEDVMT_SetTo);
    Sleep(1);
    BeginConversation(TR_CONVERSATION, 4, , , , , , , , , , , , , , true, false);
    Talk(Sound'SCX_Barks_Sam.Play_Sam_Env_Dark', 0, , , 0, true);
    EndConversation(false);
    End();
TheEnd:
    Log("Ends pattern");
    End();
PEDEnd:
    End();
}

