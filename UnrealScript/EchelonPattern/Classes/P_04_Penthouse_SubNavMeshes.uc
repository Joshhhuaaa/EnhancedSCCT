//=============================================================================
// P_04_Penthouse_SubNavMeshes
//=============================================================================
class P_04_Penthouse_SubNavMeshes extends EPattern;

// FLAGS ///////////////////////////////////////////////////////////////////////

var int SamIsOnTheRoof;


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

    strOutput = strOutput @ "SamIsOnTheRoof =" @ SamIsOnTheRoof $ "LINE_BREAK";

    return strOutput;
}

function InitPattern()
{
    local Pawn P;

    Super.InitPattern();

    ForEach DynamicActors(class'Pawn', P)
    {
        if (P.name == 'EDisplaceSoldier10')
            Members[1] = P.controller;
        if (P.name == 'EDisplaceSoldier11')
            Members[2] = P.controller;
    }

    if (!bInit)
    {
		bInit = true;
    SamIsOnTheRoof = 1;
    }

}


// PATTERN /////////////////////////////////////////////////////////////////////

auto state Pattern
{

PEDBegin:
    Log("ce pattern s'occupe de tous les changements de navmeshes au cours du jeu");
    Log("Ce Label s'occupe des gardes qui sont au premier etage du server Building");
SamOnTheRoof_1:
    Log("*********************** Sam est sur le toit / les npcs restent aux fenetres ************************");
    ChangeVariableValue(SamIsOnTheRoof, 1, PEDVMT_SetTo);
    ChangeNavigationMesh(1, 'NavMeshActor_ServerBuilding', 'SrvB_Windows',);
    ChangeNavigationMesh(2, 'NavMeshActor_ServerBuilding', 'SrvB_Windows2',);
    End();
SamOnTheRoof_0:
    Log("*********************** Sam est dans le server building / les npcs ne restent plus aux fenetres ************************");
    ChangeVariableValue(SamIsOnTheRoof, 0, PEDVMT_SetTo);
    ChangeNavigationMesh(1, 'NavMeshActor_ServerBuilding', 'SrvB_titi',);
    ChangeNavigationMesh(2, 'NavMeshActor_ServerBuilding', 'Regular',);
    End();
check_roof:
    Log("************************* check si le player est sur le roof ou pas********************");
    CheckVariables(SamIsOnTheRoof, PEDOT_Equal, 1, 'SamOnTheRoof_1');
    Jump('SamOnTheRoof_0');
    End();
PEDEnd:
    End();
}

