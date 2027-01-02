//=============================================================================
// P_10_Bathhouse_MeetingSecurity
//=============================================================================
class P_10_Bathhouse_MeetingSecurity extends EPattern;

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
        if (P.name == 'EDisplaceTechnician0')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier0')
            Members[2] = P.controller;
        if (P.name == 'EDisplaceSoldier1')
            Members[3] = P.controller;
        if (P.name == 'EDisplaceSoldier2')
            Members[4] = P.controller;
        if (P.name == 'EDisplaceSoldier3')
            Members[5] = P.controller;
        if (P.name == 'EJapaneseSDFElite0')
            Members[6] = P.controller;
        if (P.name == 'EJapaneseSDFElite1')
            Members[7] = P.controller;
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
StartMeetingSecurityPattern:
    Log("This pattern handles the secutiry setup that happens when Sam find the information on the location and time of the meeting between Shetland and the I-SDF. The security gets increased in the Private Baths area.");
    Teleport(1, 'EInfoPoint_PrivateBaths_VentChat01', false, false,);
    Teleport(2, 'EInfoPoint_PrivateBaths_DG_MeetingReadySpawn01', false, false,);
    Teleport(6, 'EInfoPoint_PrivateBaths_ISDF05_PrivateBathsFight', false, false,);
    Teleport(7, 'EInfoPoint_PrivateBaths_ISDF02_MeetingReadySpawn01', false, false,);
    Teleport(3, 'EInfoPoint_PrivateBaths_DisplaceGuards_HiddenBox_01', true, true,);
    Teleport(4, 'EInfoPoint_PrivateBaths_DisplaceGuards_HiddenBox_02', true, true,);
    Teleport(5, 'EInfoPoint_PrivateBaths_DisplaceGuards_HiddenBox_03', true, true,);
    SendUnrealEvent('ELaptop_PrivateBaths_ShetlandLaptop', 'UnHide');
    SendUnrealEvent('EAIVolume_MeetingSpyingReminder');
    TriggerDynamicEvent('MeetingTurret');
StopMeetingSecurityPattern:
    Log("This pattern handles the secutiry setup that happens when Sam find the information on the location and time of the meeting between Shetland and the I-SDF. The security gets increased in the Private Baths area.");
    End();
PEDEnd:
    End();
}

