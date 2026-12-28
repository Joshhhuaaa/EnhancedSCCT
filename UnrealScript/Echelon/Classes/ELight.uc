class ELight extends Light
	native;

struct native stLightCtrlInfo
{
	var EGameplayObjectLight	Light;
	var bool					bNormal;
};
var		ELightType	InitialLightType;
var		float		fLightBrightnessDist,	// Each controllers have this part of the brightness
					fSpecBrightnessDist;
var(Lighting) bool	bFlickers;
var(AI) bool		bNPCShadowDetect;
var		bool		bDeadLight;				// This light is dead
var		bool		bHasController;
var		float		InitialHeatIntensity;


var array<stLightCtrlInfo>	LightCtrls;		// Light percent system for multiple linked GameplayObject light

native(2050) final function ProcessTurn(bool bOn);
native(2051) final function Flicker(bool bOn);

//------------------------------------------------------------------------
// Description
//		Turns on and off lights
//------------------------------------------------------------------------
function Trigger(actor Other, pawn EventInstigator, optional Name EventID)
{
	//log(self $ " gets triggered by " @ Other);
	switch (Other.GetStateName())
	{
		case 's_On':
			ProcessTurn(true);
			break;

		case 's_Off':
			ProcessTurn(false);
			break;
	}

	if (Other.IsA('EPattern'))
		Flicker(!bFlickers);
}

cpptext
{
	virtual void PreBuild();
	virtual void PostBuild();
	virtual void PreBeginPlay();
	virtual void PostBeginPlay();
	virtual void PostScriptDestroyed();
	virtual void CheckForErrors();
#ifndef RETAIL
	virtual void RenderDebug(FLevelSceneNode* SceneNode, FRenderInterface* RI);
#endif
	virtual UBOOL hasController() const { return bHasController; };
	virtual EValidToActorReturn ValidToActor( AActor* actor, INT currentStep=0, UBOOL bCheckLuminosity=true, INT* NextStep=NULL );
	UBOOL CheckLightProjectionPoint( AActor* actor, FVector& end, FVector& start );

	UBOOL IsFlickering() const;
	void SetController( AEGameplayObjectLight *goLight, UBOOL bNormal );
	void CalculateBrightness();
	void ProcessTurn( UBOOL bOn );
	void RefreshStatus();
	void Flicker( UBOOL bOn );
}

defaultproperties
{
    bStatic=False
    bIsEchelonLight=True
}