//=============================================================================
// P_05_Displace01_VIPEvents
//=============================================================================
class P_05_Displace01_VIPEvents extends EPattern;

#exec OBJ LOAD FILE=..\Sounds\SCX_Voice_05Displace.uax

// FLAGS ///////////////////////////////////////////////////////////////////////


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


    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier3')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier2')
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
    Log("This pattern will manage all events that go on while on the VIP floor.");
VIPHallwayConversation:
    Log("Sam gets on the landing of the VIP floor and 2 NPCs in the nearby hallway are speaking.");
    BeginConversation(TR_CONVERSATION, 3, , , , , , , , , 1, 2, , , , true, false);
CNV_05_030_01:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_030_01Mat', 1, , , 0, false);
CNV_05_030_02:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_030_02Pau', 2, , , 0, false);
CNV_05_030_03:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_030_03Mat', 1, , , 0, false);
CNV_05_030_04:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_030_04Pau', 2, , , 0, false);
CNV_05_030_05:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_030_05Mat', 1, , , 0, false);
CNV_05_030_06:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_030_06Pau', 2, , , 0, false);
CNV_05_030_07:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_030_07Mat', 1, , , 0, false);
CNV_05_030_08:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_030_08Pau', 2, , , 0, false);
CNV_05_030_09:
    Talk(Sound'SCX_Voice_05Displace.Play_CNV_05_030_09Mat', 1, , , 0, false);
    EndConversation(false);
    Goal_Default(1, GOAL_Patrol, '666', 1, , , , 'VIPFullFloorPatrol');
    Goal_Default(2, GOAL_Patrol, '666', 1, , , , 'VIPHallwayPatrol');
    CheckVariables(V05_Displace01(Level.VarObject).VIPProximity, PEDOT_Equal, 1, 'AddCEOMeetingNote');
    End();
AddCEOMeetingNote:
    Log("Player has retrieved CEO Meeting doorcode");
    SendUnrealEvent('EKeyPadCEOMeeting', 'event_ShowCode');
    AddNote("Localization\\P_05_Displace01", "P_05_Displace01_VIPEvents", "Note_0066L");
    End();
BaseAlert:
    Log("NPCs go into Base alert");
    SendUnrealEvent('EPawnVIPSoldierPaul', 'IgnoreSearchRequest');
    SendUnrealEvent('EPawnVIPSoldierMatthew', 'IgnoreSearchRequest');
    End();
PEDEnd:
    End();
}

