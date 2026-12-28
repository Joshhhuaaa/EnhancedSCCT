//=============================================================================
// P_02_Seoulthree_Lambertcomms
//=============================================================================
class P_02_Seoulthree_Lambertcomms extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_52Seoul3.uax
#exec OBJ LOAD FILE=..\Sounds\Coop_Seoul_Amb.uax

// FLAGS ///////////////////////////////////////////////////////////////////////

var int tank;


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

    strOutput = strOutput @ "tank =" @ tank $ "LINE_BREAK";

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
        if (A.name == 'EAnimatedObject0')
            SoundActors[0] = A;
    }

    if (!bInit)
    {
		bInit = true;
    tank = 0;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
startmap:
    Log("When we start the map, we get a briefing from Lambert.");
    SendPatternEvent('Goalsactiv', 'firstobjective');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0001L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_01Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
fakej_dead_interro:
    Log("When we interrogate fake Jong and kill him after");
    SendPatternEvent('Goalsactiv', 'secondobjective');
    CheckVariables(V02_seoulthree(Level.VarObject).interro_officer, PEDOT_Equal, 1, 'interro_officerfirst');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0011L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_03Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
fakej_uncon_interro:
    Log("When we interrogate fake jong and knock him after");
    SendPatternEvent('Goalsactiv', 'secondobjective');
    CheckVariables(V02_seoulthree(Level.VarObject).interro_officer, PEDOT_Equal, 1, 'interro_officerfirst');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0012L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_02Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
interro_officerfirst:
    Log("When we interrogate the officer first, Lambert doesn't say anything about the Colonel.");
    End();
backalley_dead_officer:
    Log("When we found out that the officer in the back alley didn't have any information for us, Lambert briefs in again saying that he will ask Sam for help. ( when we killed the officer without interrogation )");
    SendPatternEvent('Goalsactiv', 'deleteofficer');
    End();
backalley_officer_alive:
    Log("After interrogating the officer and knowing that he doesn't have any information for us, Lambert tells us that he will ask Sam for help.");
    SendPatternEvent('Goalsactiv', 'deleteofficer');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0004L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_07Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
planeshot:
    Log("When we see the plane getting shot, we get another briefing from Lambert and another objective");
    SendUnrealEvent('avion_eanim', 'activate');
    SendUnrealEvent('XEM_BigFire', 'activate');
    Sleep(0.7);
    SendUnrealEvent('3SE_AntiAirFire', 'activate');
    Sleep(2);
	SoundActors[0].PlaySound(Sound'Coop_Seoul_Amb.Play_Sfx_C02_PlaneCrash', SLOT_SFX);
    Sleep(3.7);
    SendPatternEvent('Goalsactiv', 'fifthobjective');
    SendPatternEvent('hotel', 'fake_time_tanks');
    ChangeVariableValue(V02_seoulthree(Level.VarObject).plane_gone_by, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0005L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_08Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
destroytanks:
    Log("We get another brief from Lambert that another plane is coming and we get to destroy the tanks before 5 minutes");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0040L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_17Lam', 1, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0041L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_18Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
tank_fourmin:
    Log("When there is 4 minutes left to destroy the tanks");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0042L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_19Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
tank_threemin:
    Log("When there is 3 minutes left to destroy the tanks");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0043L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_20Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
tank_twomin:
    Log("2 minutes left to destroy the tanks");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0044L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_21Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
tank_onemin:
    Log("1 minute left to destroy both tanks");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0045L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_23Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
tank_nomoretime:
    Log("When there is no more time left to destroy the tanks");
    DisableMessages(true, true);
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0046L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_24Lam', 1, 0, , 0, false);
    EndConversation(false);
    EndMission(false, 0);
    End();
secondtank:
    Log("When we destroy the first tank, Lambert tells us to take care of the second one.");
    CheckVariables(tank, PEDOT_Equal, 1, 'alreadyplacedfirstbomb');
    ChangeVariableValue(tank, 1, PEDVMT_SetTo);
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0038L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_09Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
alreadyplacedfirstbomb:
    Log("We already placed the first bomb so there is no reason for Lamber to speak again.");
    End();
bothtanksdestroyed:
    Log("After destroying both tanks, Lambert is happy");
    SendPatternEvent('hotel', 'timer_tanks_over');
    SendPatternEvent('Goalsactiv', 'tanksdestroyed');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0039L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_10Lam', 1, 0, , 0, false);
    EndConversation(false);
    Sleep(5 + FRand() * (15 - 5));
fisherhelp:
    Log("Sam gives feedback to the players");
    SendUnrealEvent('lambert_jong_cyber');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0014L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_01Lam', 1, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0015L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_02MP1', 0, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0016L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_03Lam', 1, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0017L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_04Fis', 1, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0018L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_05MP1', 0, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0019L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_06Fis', 1, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0020L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_07Soo', 1, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0021L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_08Fis', 1, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0022L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_09MP1', 0, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0023L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_10Fis', 1, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0024L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_11Soo', 1, 0, , 0, false);
    SendPatternEvent('GoalsActiv', 'jongcyber_obj');
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0025L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_12Fis', 1, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0026L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_13MP1', 0, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0027L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_14Fis', 1, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0028L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_15MP1', 0, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0029L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_16MP2', 0, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0030L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_17MP1', 0, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0031L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_18MP2', 0, 0, , 0, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0032L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_SPC_52_010_19Lam', 1, 0, , 0, false);
    EndConversation(false);
    SendUnrealEvent('check_jong_mission_success');
    End();
lambert_boat_remind:
    Log("Lambert tells the players that Jong's boat is close by");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0047L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_11Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
jong_cyber:
    Log("Lambert tells the players that Jong is in the cyber café");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0033L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_12Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
jongknock:
    Log("When we knock Jong, Lambert is happy");
    SendPatternEvent('GoalsActiv', 'foundjong');
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0037L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_15Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
missioncomp:
    Log("When we drop Jong near the truck, we are mission success");
    SendPatternEvent('GoalsActiv', 'jongextraction');
    Sleep(0.5);
    EndMission(true, 0);
    End();
jongescape:
    Log("When Jong escapes, no matter if the boat is disabled or not.");
    SendUnrealEvent('fish_escape_guard');
    ChangeVariableValue(V02_seoulthree(Level.VarObject).escape_jong_lamb_speech, 1, PEDVMT_SetTo);
    CheckVariables(V02_seoulthree(Level.VarObject).jong_boat_disabled, PEDOT_Equal, 1, 'boat_disable');
boat_not_disabled:
    Log("When Jong's boat is NOT disabled, Lambert tells the players to hurry up and find him before he leaves.");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0035L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_13Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
boat_disable:
    Log("When Jong boat is disabled, Lambert tells the player to go and pick him up in the fish market");
    BeginConversation(TR_HEADQUARTER, 1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0036L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_14Lam', 1, 0, , 0, false);
    EndConversation(false);
    End();
Jongboat:
    Log("When Jong is at the boat, we get a mission over.");
    DisableMessages(true, true);
    EndMission(false, 0);
    End();
jongdead:
    Log("When Jong is dead, Lambert gives the mission over");
    DisableMessages(true, true);
    BeginConversation(TR_HEADQUARTER, -1, , , , , , , , , , , , , , true, false);
    Speech(Localize("P_02_Seoulthree_Lambertcomms", "Speech_0034L", "Localization\\P_02_seoulthree"), Sound'SCX_Voice_52Seoul3.Play_COM_52_010_16Lam', 1, 0, , 0, false);
    EndConversation(false);
    EndMission(false, 0);
    End();
PEDEnd:
    End();
}

