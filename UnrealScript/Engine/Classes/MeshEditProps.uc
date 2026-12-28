//=============================================================================
// Object to facilitate properties editing
//=============================================================================
//  Animation / Mesh editor object to expose/shuttle only selected editable
//  parameters from UMeshAnim/ UMesh objects back and forth in the editor.
//

class MeshEditProps extends Object
	noexport
	hidecategories(Object)
	native;

// abstract, editinlinenew ?

var(Mesh) vector			 NewScale;
var(Mesh) vector             NewTranslation;
var(Mesh) rotator            NewRotation;
var(Mesh) vector             NewMinVisBound;
var(Mesh) vector			 NewMaxVisBound;
var(Redigest) int            NewLODStyle; //Make drop-down box w. styles...
var(Animation) MeshAnimation NewDefaultAnimation;

var(Skin) Material       Material00;
var(Skin) Material       Material01;
var(Skin) Material       Material02;
var(Skin) Material       Material03;
var(Skin) Material       Material04;
var(Skin) Material       Material05;
var(Skin) Material       Material06;
var(Skin) Material       Material07;
var(Skin) Material       Material08;
var(Skin) Material       Material09;
var(Skin) Material       Material10;
var(Skin) Material       Material11;
var(Skin) Material       Material12;
var(Skin) Material       Material13;
var(Skin) Material       Material14;
var(Skin) Material       Material15;

var(FallBackSkin) Material       FallBackMaterial00;
var(FallBackSkin) Material       FallBackMaterial01;
var(FallBackSkin) Material       FallBackMaterial02;
var(FallBackSkin) Material       FallBackMaterial03;
var(FallBackSkin) Material       FallBackMaterial04;
var(FallBackSkin) Material       FallBackMaterial05;
var(FallBackSkin) Material       FallBackMaterial06;
var(FallBackSkin) Material       FallBackMaterial07;
var(FallBackSkin) Material       FallBackMaterial08;
var(FallBackSkin) Material       FallBackMaterial09;
var(FallBackSkin) Material       FallBackMaterial10;
var(FallBackSkin) Material       FallBackMaterial11;
var(FallBackSkin) Material       FallBackMaterial12;
var(FallBackSkin) Material       FallBackMaterial13;
var(FallBackSkin) Material       FallBackMaterial14;
var(FallBackSkin) Material       FallBackMaterial15;

var(RenderOrder) int    MaterialOrder0;
var(RenderOrder) int    MaterialOrder1;
var(RenderOrder) int    MaterialOrder2;
var(RenderOrder) int    MaterialOrder3;
var(RenderOrder) int    MaterialOrder4;
var(RenderOrder) int    MaterialOrder5;
var(RenderOrder) int    MaterialOrder6;
var(RenderOrder) int    MaterialOrder7;
var(RenderOrder) int    MaterialOrder8;
var(RenderOrder) int    MaterialOrder9;
var(RenderOrder) int    MaterialOrder10;
var(RenderOrder) int    MaterialOrder11;
var(RenderOrder) int    MaterialOrder12;
var(RenderOrder) int    MaterialOrder13;
var(RenderOrder) int    MaterialOrder14;
var(RenderOrder) int    MaterialOrder15;

var(OriginalMaterial) name       OrigMat0;
var(OriginalMaterial) name       OrigMat1;
var(OriginalMaterial) name       OrigMat2;
var(OriginalMaterial) name       OrigMat3;
var(OriginalMaterial) name       OrigMat4;
var(OriginalMaterial) name       OrigMat5;
var(OriginalMaterial) name       OrigMat6;
var(OriginalMaterial) name       OrigMat7;
var(OriginalMaterial) name       OrigMat8;
var(OriginalMaterial) name       OrigMat9;
var(OriginalMaterial) name       OrigMat10;
var(OriginalMaterial) name       OrigMat11;
var(OriginalMaterial) name       OrigMat12;
var(OriginalMaterial) name       OrigMat13;
var(OriginalMaterial) name       OrigMat14;
var(OriginalMaterial) name       OrigMat15;

struct SMAttachment
{
	var()	name	BoneName;
	var()	name	TagName;
	var()	rotator	OffsetRot;
	var()	vector	OffsetPos;
};

var(Attachment) array<SMAttachment> Attachment;

struct SMPVertex
{
	var()	name	BoneName;
	var()	vector	OffsetPos;
};

struct SMPSphere
{
	var()	int		Vertex;
	var()	float	Radius;
	var()	int		Tag;
	var()	int		Priority;
};

struct SMPCylinder
{
	var()	int		Vertex1;
	var()	int		Vertex2;
	var()	float	Radius;
	var()	int		Tag;
	var()	int		Priority;
};

var(Pills) array<SMPVertex> PillVertex;
var(Pills) array<SMPSphere> PillSphere;
var(Pills) array<SMPCylinder> PillCylinder;

struct SMHBoxEditor
{
	var()	name	BoneName;
	var()	vector	OffsetPos;
	var()	vector	Size;
};

struct SMHHinge
{
	var()	int		Box1;
	var()	int		Box2;
	var()	vector	Pivot1;
	var()	vector	Pivot2;
	var()	vector	Axis1;
	var()	vector	Axis2;
	var()	vector	Axis1Perp;
	var()	vector	Axis2Perp;
	var()	float	AngleMin;
	var()	float	AngleMax;
	var()	float	Friction;
	var()	float	InitialDamping;
	var()	float	InitialConstant;
	var()	float	TargetDamping;
	var()	float	TargetConstant;
	var()	float	SpeedDamping;
	var()	float	SpeedConstant;
	var()	float	Neutrality;
};

struct SMHRagDoll
{
	var()	int		Box1;
	var()	int		Box2;
	var()	vector	Pivot1;
	var()	vector	Pivot2;
	var()	vector	PlaneAxis1;
	var()	vector	PlaneAxis2;
	var()	vector	TwistAxis1;
	var()	vector	TwistAxis2;
	var()	float	PlaneMin;
	var()	float	PlaneMax;
	var()	float	TwistMin;
	var()	float	TwistMax;
	var()	float	ConeMin;
	var()	float	ConeMax;
	var()	float	Friction;
	var()	float	InitialDamping;
	var()	float	InitialConstant;
	var()	float	TargetDamping;
	var()	float	TargetConstant;
	var()	float	SpeedDamping;
	var()	float	SpeedConstant;
	var()	float	Neutrality;
};

struct SMHLinkTest
{
	var() int Box;
	var() int Parent;
};

struct SMHTwinEditor
{
	var() name BoneName;
	var() name ParentBoneName;
};

var(Havok) array<SMHBoxEditor>	HavokBox;
var(Havok) array<SMHHinge>		HavokHinge;
var(Havok) array<SMHRagDoll>	HavokRagDoll;
var(Havok) array<SMHLinkTest>	HavokLinkTest;
var(Havok) array<SMHTwinEditor>	HavokTwin;

struct SMPointSpringE
{
	var()	name	BoneName;
	var()	float	Radius;
	var()	float	Damping;
	var()	float	SpringConstant;
	var()	vector	BoundMin;
	var()	vector	BoundMax;
	var()	int		PillTest;
	var()	int		Collides;
	var()	float	NoiseStrength;
	var()	float	NoiseSpeed;
	var()	int		NoRotation;
	var()	int		NoMovement;
	var()	float	MaxCollDist;
	var()	float	MaxSpeed;
	var()	float	CollisionNoise;
};

var(PointSpring) array<SMPointSpringE> PointSprings;

struct EmotionDef
{
	var()	name		EmotionAnimName;
	var()	float		EmotionPct;
	var()	bool		EmotionIsPermanentFacial;
	var()	BYTE		EmotionPriority;
};

//set the emotions on this mesh
var(Emotion) array<EmotionDef>	EMOTION_Neutral;
var(Emotion) array<EmotionDef>	EMOTION_Stress;
var(Emotion) array<EmotionDef>	EMOTION_Hurt;
var(Emotion) array<EmotionDef>	EMOTION_OutofBreath;
var(Emotion) array<EmotionDef>	EMOTION_Surprise;
var(Emotion) array<EmotionDef>	EMOTION_Pain;
var(Emotion) array<EmotionDef>	EMOTION_Relief;
var(Emotion) array<EmotionDef>	EMOTION_Curious;
var(Emotion) array<EmotionDef>	EMOTION_Satisfaction;
var(Emotion) array<EmotionDef>	EMOTION_Deception;
var(Emotion) array<EmotionDef>	EMOTION_Precision;
var(Emotion) array<EmotionDef>	EMOTION_AtWork;
var(Emotion) array<EmotionDef>	EMOTION_Dead;
var(Emotion) array<EmotionDef>	EMOTION_Unconscious;
var(Emotion) array<EmotionDef>	EMOTION_Waiting;
var(Emotion) array<EmotionDef>	EMOTION_Falls;
var(Emotion) array<EmotionDef>	EMOTION_Grab;
var(Emotion) array<EmotionDef>	EMOTION_Electrocution;
var(Emotion) array<EmotionDef>	EMOTION_Fire;
var(Emotion) array<EmotionDef>	EMOTION_Pickup;
var(Emotion) array<EmotionDef>	EMOTION_Drop;
var(Emotion) array<EmotionDef>	EMOTION_Rappeling;
var(Emotion) array<EmotionDef>	EMOTION_Trade;
var(Emotion) array<EmotionDef>	EMOTION_Balance;
var(Emotion) array<EmotionDef>	EMOTION_PartnerDied;
var(Emotion) array<EmotionDef>	EMOTION_Grabbed;
var(Emotion) array<EmotionDef>	EMOTION_GrabMove;
var(Emotion) array<EmotionDef>	EMOTION_Whistle;

var (LipSynch) editconst int LipsynchBonesPresent;

defaultproperties
{
    NewScale=(X=1.0000000,Y=1.0000000,Z=1.0000000)
}