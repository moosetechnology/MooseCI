"
I am a critic browser condition that runs a DCL constraint (a DCLAbstractConstraint).

DCL constraints are not critic browser conditions: they answer DCLViolations from #check. I run my constraint on the entities of my context and turn each of its violations into a FamixCBViolation of mine, so MooseCI reports them like the other quality rules.

Made by MCIArchitectureRule>>#conditionsOn: with `MCIArchitectureCondition on: aConstraint`.
"
Class {
	#name : 'MCIArchitectureCondition',
	#superclass : 'FamixCBCondition',
	#instVars : [
		'constraint'
	],
	#category : 'MooseCI-QualityRules',
	#package : 'MooseCI-QualityRules'
}

{ #category : 'instance creation' }
MCIArchitectureCondition class >> on: aConstraint [

	^ self new
		  constraint: aConstraint;
		  name: aConstraint name;
		  yourself
]

{ #category : 'accessing' }
MCIArchitectureCondition >> constraint [

	^ constraint
]

{ #category : 'accessing' }
MCIArchitectureCondition >> constraint: aConstraint [

	constraint := aConstraint
]

{ #category : 'accessing' }
MCIArchitectureCondition >> reportCategory [

	^ 'architecture'
]

{ #category : 'running' }
MCIArchitectureCondition >> runOn: aCollection [

	constraint runOn: aCollection.
	constraint violations do: [ :each | self addViolation: (FamixCBViolation new violatingEntity: each violatingEntity) ]
]
