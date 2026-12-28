//=============================================================================
// Object to facilitate properties editing
//=============================================================================
//  Sequence / Mesh editor object to expose/shuttle only selected editable
//

class SequEditProps extends Object
	noexport
	hidecategories(Object)
	native;

enum eAType
{
	NORMAL, //normal blending
	FACIAL, //facial anim
	ADDITIVE//additive blending
};

enum eAOpt
{
	NOT_PROCESSED,	//anim is not optimized, will be optimized automatically on loading.  Next time it is saved, will be set to one below
	NOT_OPT, //This anim don't wan't any optimization
	OPT_HEAD,	//set head bones to identity, remove all keys (normal anims).  This anim don't touch the head bone hierarchy
	OPT_BODY,	//set body bones to identity, jeeping only childs of head (for facial anims). This anim only touches head bones hierarchy
};

enum eEmotCat
{
	EMOTION_Neutral,
	EMOTION_Stress,
	EMOTION_Hurt,
	EMOTION_OutofBreath,
	EMOTION_Surprise,
	EMOTION_Pain,
	EMOTION_Relief,
	EMOTION_Curious,
	EMOTION_Satisfaction,
	EMOTION_Deception,
	EMOTION_Precision,
	EMOTION_AtWork,
	EMOTION_Dead,
	EMOTION_Unconscious,
	EMOTION_Waiting,
	EMOTION_Falls,
	EMOTION_Grab,
	EMOTION_Electrocution,
	EMOTION_Fire,
	EMOTION_Pickup,
	EMOTION_Drop,
	EMOTION_Rappeling,
	EMOTION_Trade,
	EMOTION_Balance,
	EMOTION_PartnerDied,
	EMOTION_Grabbed,
	EMOTION_GrabMove,
	EMOTION_Whistle
};

struct AnimEmotionGrp
{
	var()	eEmotCat	EmotionCat;				//which emotion of the mesh propertie we want to play
	var()	float		EmotionCatPct;			//if more than one, at wich random pct ?
	var()	float		EmotionCatDur;			//for how long ?
	var()	bool		EmotionCatClearStack;	//will clear all emotion on the temporary stack
};


var() float             NewRate;
var() eAType            AnimType;
var() editconst eAOpt   AnimOptimized;
var(Name) name          NewSeqName;

var(Flags) bool			UseHeadBone;
var(Flags) bool			CanFireWeapon;
var(Flags) bool			bCrouched;

// sound management flags
var(Flags) bool			SoundNeeded;
var(Flags) bool			ApprovedAndLocked; // (Overwrite disabled)
var(Flags) bool			SoundOrdered; // (Overwrite disabled)
var(Flags) bool			SoundDone; // (Overwrite disabled)
var(Flags) bool			RetakeSound;
var(Flags) bool			SnapHandToGun;
var(Flags) bool			EnableBreathing;
var(Flags) bool			EnableBreathingNoArms;//cannot have EnableBreathing and EnableBreathingNoArms both set to true. if EnableBreathingNoArms is true, EnableBreathing will be set to false automatically
// AI anim handedness flags
var(Flags) bool			OneHanded;
var(Flags) bool			TwoHanded;
var(Flags) bool			DontDoHeadNoise;
var(Flags) bool			DisableFeetIK;

//set the emotions on this mesh
var(EmotionSeq)  array<AnimEmotionGrp>	EmotionSequence;	//will play these one after another
var(EmotionRnd)  array<AnimEmotionGrp>	EmotionRandom;		//will play these randomly


