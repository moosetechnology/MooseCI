Class {
	#name : 'MooseCICore',
	#superclass : 'Object',
	#instVars : [
		'criticModel',
		'violations',
		'metrics',
		'projectLanguage',
		'projectPath',
		'config',
		'mciProjectModel'
	],
	#category : 'MooseCI-Core',
	#package : 'MooseCI-Core'
}

{ #category : 'as yet unclassified' }
MooseCICore >> analysisReport [

	^ MCIAnalysisReport newFrom: config metrics: metrics violations: violations
]

{ #category : 'accessing' }
MooseCICore >> config [

	^ config
]

{ #category : 'accessing' }
MooseCICore >> config: aMooseCIConfig [

	config := aMooseCIConfig
]

{ #category : 'accessing' }
MooseCICore >> criticModel [

	^ criticModel
]

{ #category : 'accessing' }
MooseCICore >> criticModel: anObject [

	criticModel := anObject
]

{ #category : 'as yet unclassified' }
MooseCICore >> detectProjectLanguage: aDirectoryOrFileReference [

	config projectLanguage: (MooseCILanguageDetector detect: aDirectoryOrFileReference) primary
]

{ #category : 'writing' }
MooseCICore >> exportVisualizationsIn: aDirectory [
	"Answer each exported visualization -> its SVG file: a visualization whose view cannot show its entities is skipped"

	| exported |
	exported := OrderedCollection new.
	(config visualizations ifNil: [ #(  ) ]) withIndexDo: [ :entry :index |
			| visualization file |
			visualization := MCIVisualization fromDictionary: entry.
			file := aDirectory / (index printString , '-' , visualization fileName).

			(visualization canShowIn: self model)
				ifTrue: [
						visualization exportOn: self model to: file.
						exported add: visualization -> file ]
				ifFalse: [ ('Visualization ' , index printString , ' skipped: the view cannot show these entities') traceCr ] ].
	^ exported
]

{ #category : 'initialization' }
MooseCICore >> initialize [ 
	metrics := OrderedDictionary new
]

{ #category : 'loading' }
MooseCICore >> loadProject [

	| loader |
	self detectProjectLanguage: self projectPath.

	loader := MooseCIProjectLoader forLanguage: config projectLanguage.
	mciProjectModel := loader load: self projectPath config: config
]

{ #category : 'accessing' }
MooseCICore >> metrics [

	^ metrics
]

{ #category : 'accessing' }
MooseCICore >> metrics: anObject [

	metrics := anObject
]

{ #category : 'accessing' }
MooseCICore >> model [

	^ mciProjectModel
]

{ #category : 'accessing' }
MooseCICore >> model: anObject [

	mciProjectModel := anObject
]

{ #category : 'accessing' }
MooseCICore >> projectPath [

	^ projectPath
]

{ #category : 'accessing' }
MooseCICore >> projectPath: anObject [

	projectPath := anObject
]

{ #category : 'private' }
MooseCICore >> projectRelativeFileOf: aViolatingEntity [
	"The source file of an issue, relative to the analyzed project as the #ignore patterns are"

	| fileName root |
	fileName := (MCIAnalysisReport locatedEntityOf: aViolatingEntity) sourceAnchor ifNotNil: [ :anchor | anchor fileName ].
	(fileName isNil or: [ projectPath isNil ]) ifTrue: [ ^ fileName ].
	root := projectPath asFileReference fullName , '/'.
	^ (fileName beginsWith: root)
		  ifTrue: [ fileName allButFirst: root size ]
		  ifFalse: [ fileName ]
]

{ #category : 'loading' }
MooseCICore >> runAnalysis [

	self runMetricsAnalysis.
	self runCritics
]

{ #category : 'loading' }
MooseCICore >> runCritics [

	| rules |
	rules := config rules collect: [ :rule |
			         | mciQualityRule |
			         rule isAssociation
				         ifTrue: [
						         mciQualityRule := (MCIQualityRules ruleAt: rule key) new.
						         mciQualityRule thresholds: (mciQualityRule thresholds copy
								          addAll: rule value;
								          yourself) ]
				         ifFalse: [ mciQualityRule := (MCIQualityRules ruleAt: rule) new ].

			         mciQualityRule ].

	violations := self withoutIgnored: (MCIQualityRules runRules: rules on: mciProjectModel)
]

{ #category : 'loading' }
MooseCICore >> runMetricsAnalysis [

	metrics := MCIMetrics computeMetrics: (config metrics ifNil: [ #(  ) ]) on: mciProjectModel
]

{ #category : 'accessing' }
MooseCICore >> violations [

	^ violations
]

{ #category : 'accessing' }
MooseCICore >> violations: anObject [

	violations := anObject
]

{ #category : 'private' }
MooseCICore >> withoutIgnored: someViolationsByRule [
	"Drop the issues located in a file matched by #ignore; the files stay in the model, so their types still resolve"

	| ignored |
	ignored := config ignoredFiles.
	someViolationsByRule keysAndValuesDo: [ :rule :someViolations |
			someViolationsByRule
				at: rule
				put: (someViolations reject: [ :violation | ignored includesFile: (self projectRelativeFileOf: violation violatingEntity) ]) ].
	^ someViolationsByRule
]

{ #category : 'writing' }
MooseCICore >> writeVisualizationsIn: aDirectory [
	"Answer the written files"

	^ (self exportVisualizationsIn: aDirectory) collect: [ :each | each value ]
]
