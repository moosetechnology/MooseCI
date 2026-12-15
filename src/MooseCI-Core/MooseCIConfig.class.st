Class {
	#name : 'MooseCIConfig',
	#superclass : 'Object',
	#instVars : [
		'projectLanguage',
		'metrics',
		'rules',
		'outputFormats',
		'outputPath',
		'visualizations',
		'isRemote',
		'gitProjectUrl',
		'ignore',
		'verveineJ'
	],
	#category : 'MooseCI-Core',
	#package : 'MooseCI-Core'
}

{ #category : 'accessing' }
MooseCIConfig class >> configFileName [

	^ 'moose-ci.ston'
]

{ #category : 'as yet unclassified' }
MooseCIConfig class >> configForTemplate: aSymbol [

	(self templateNames includes: aSymbol) ifFalse: [
		MCIConfigTemplateNotFoundError signal: 'Unknown template: ' , aSymbol asString , '. Available: ' , self templateNames printString ].

	^ self perform: aSymbol
]

{ #category : 'accessing' }
MooseCIConfig class >> default [

	^ self new
		  projectLanguage: nil;
		  metrics: MCIMetrics defaultMetrics;
		  rules: MCIQualityRules defaultRules;
		  visualizations: #(  );
		  outputFormats: MCIReportWriter defaultOutputFormats;
		  outputPath: '.moose-ci/report';
		  isRemote: false;
		  yourself
]

{ #category : 'instance creation' }
MooseCIConfig class >> for: aSymbol [

	^ [ self perform: aSymbol ]
		  on: MessageNotUnderstood
		  do: [ Error signal: 'Default config not found for: ' , aSymbol asString ]
]

{ #category : 'accessing' }
MooseCIConfig class >> java [

	<mciConfigTemplate>
	^ self new
		  projectLanguage: #java;
		  metrics: MCIMetrics javaMetrics;
		  rules: MCIQualityRules javaRules;
		  visualizations: #(  );
		  outputFormats: MCIReportWriter defaultOutputFormats;
		  outputPath: '.moose-ci/report';
		  isRemote: false;
		  yourself
]

{ #category : 'as yet unclassified' }
MooseCIConfig class >> templateNames [

	^ (Pragma allNamed: #mciConfigTemplate) collect: [ :pragma | pragma methodSelector ]
]

{ #category : 'validation' }
MooseCIConfig >> checkArchitecture: options into: errors [

	| modules constraints |
	options isDictionary ifFalse: [
			errors add: '#architecture must be a dictionary with #modules and #constraints'.
			^ self ].

	modules := options at: #modules ifAbsent: [
			           errors add: '#architecture needs #modules'.
			           ^ self ].
	constraints := options at: #constraints ifAbsent: [
			               errors add: '#architecture needs #constraints'.
			               ^ self ].

	constraints isEmpty ifTrue: [
			errors add: '#constraints must be a collection of sentences'.
			^ self ].
	modules isDictionary ifFalse: [
			errors add: '#modules must be a dictionary of module name -> regex'.
			^ self ].

	modules keysAndValuesDo: [ :name :spec | self checkModule: spec named: name into: errors ].

	constraints do: [ :sentence | self checkConstraint: sentence modules: modules into: errors ]
]

{ #category : 'validation' }
MooseCIConfig >> checkBareRuleThresholds: aSymbol into: errors [

	| ruleClass |
	ruleClass := self ruleClassAt: aSymbol.
	ruleClass ifNil: [ ^ self ].

	self checkMissingThresholdsFor: ruleClass provided: #(  ) into: errors
]

{ #category : 'validation' }
MooseCIConfig >> checkConstraint: aSentence modules: modules into: errors [
	"aSentence must be '<module> <verb> <dependency> <module>'."

	| words |
	aSentence isString ifFalse: [
			errors add: 'Each constraint must be a string'.
			^ self ].

	words := aSentence substrings.
	words size = 4 ifFalse: [
			errors add: 'Constraint ''' , aSentence , ''' must be: <module> <verb> <dependency> <module>'.
			^ self ].

	(modules includesKey: words first asSymbol) ifFalse: [ errors add: 'Unknown module ''' , words first , ''' in ''' , aSentence , '''' ].

	(MCIArchitectureRule verbs includes: words second asSymbol) ifFalse: [
		errors add: 'Unknown verb ''' , words second , ''' in ''' , aSentence , ''' (expected: ' , (' ' join: MCIArchitectureRule verbs) , ')' ].

	(MCIArchitectureRule dependencies keys includes: words third asSymbol) ifFalse: [
			errors add:
				'Unknown dependency ''' , words third , ''' in ''' , aSentence , ''' (expected: ' , (' ' join: MCIArchitectureRule dependencies keys) , ')' ].

	(modules includesKey: words fourth asSymbol) ifFalse: [ errors add: 'Unknown module ''' , words fourth , ''' in ''' , aSentence , '''' ]
]

{ #category : 'validation' }
MooseCIConfig >> checkGitProjectUrlInto: errors [

	(isRemote and: [ gitProjectUrl isNil ]) ifTrue: [ errors add: 'gitProjectUrl is not set' ]
]

{ #category : 'validation' }
MooseCIConfig >> checkIgnoreInto: errors [

	ignore ifNil: [ ^ self ].
	(ignore isString or: [ ignore isCollection not ]) ifTrue: [ ^ errors add: 'ignore must be a list of path patterns' ].

	ignore do: [ :each | each isString ifFalse: [ errors add: 'ignore entries must be strings: ' , each printString ] ]
]

{ #category : 'validation' }
MooseCIConfig >> checkMetricSymbol: aSymbol into: errors [

	| metricSymbols |
	aSymbol isSymbol ifFalse: [
			errors add: 'metrics entries must be metric keys (Symbols)'.
			^ self ].

	metricSymbols := MCIAbstractMetric subclasses collect: #key.

	(metricSymbols includes: aSymbol) ifFalse: [
			errors add: 'Unknown metric: ' , aSymbol asString.
			^ self ].

	projectLanguage ifNil: [ ^ self ].

	((MCIMetrics metricAt: aSymbol) applicableFor: projectLanguage) ifFalse: [
		errors add: 'Metric #' , aSymbol , ' is not applicable to language #' , projectLanguage ]
]

{ #category : 'validation' }
MooseCIConfig >> checkMetricsInto: errors [

	metrics ifNil: [ ^ self ].

	metrics isCollection ifFalse: [
			errors add: 'metrics must be a collection'.
			^ self ].

	metrics do: [ :each | self checkMetricSymbol: each into: errors ]
]

{ #category : 'validation' }
MooseCIConfig >> checkMissingThresholdsFor: aRuleClass provided: someKeys into: errors [

	aRuleClass defaultThresholds keys do: [ :name |
			(someKeys includes: name) ifFalse: [
				errors add: 'Missing threshold #' , name , ' for the rule #' , aRuleClass key ] ]
]

{ #category : 'validation' }
MooseCIConfig >> checkModule: aSpec named: aName into: errors [

	aSpec isString ifTrue: [ ^ self checkRegex: aSpec for: 'module #' , aName into: errors ].

	aSpec isDictionary ifFalse: [ ^ errors add: 'Module #' , aName , ' must be a regex or a dictionary with #include and optional #exclude' ].

	(aSpec includesKey: #include)
		ifTrue: [ self checkRegex: (aSpec at: #include) for: 'module #' , aName into: errors ]
		ifFalse: [ errors add: 'Module #' , aName , ' needs #include' ].

	aSpec at: #exclude ifPresent: [ :regex | self checkRegex: regex for: 'exclude of module #' , aName into: errors ].

	(aSpec keys reject: [ :key | #( include exclude ) includes: key ]) do: [ :key | errors add: 'Unknown key #' , key , ' in module #' , aName ]
]

{ #category : 'validation' }
MooseCIConfig >> checkProjectLanguageInto: errors [

	projectLanguage isNil ifTrue: [ ^ self ].
	(MooseCILanguageDetector extensionMap values includes: projectLanguage) ifFalse: [
		errors add: 'Unsupported project language: ' , projectLanguage asString ]
]

{ #category : 'validation' }
MooseCIConfig >> checkRegex: aString for: aLabel into: errors [

	(aString isString and: [
			 [
				 aString asRegex.
				 true ]
				 on: Error
				 do: [ false ] ]) ifFalse: [ errors add: 'Invalid regex for ' , aLabel ]
]

{ #category : 'validation' }
MooseCIConfig >> checkRuleSymbol: aSymbol into: errors [

	aSymbol isSymbol ifFalse: [
			errors add: 'rules entries must be rule keys (Symbols)'.
			^ self ].

	(self ruleClassAt: aSymbol) ifNil: [
			errors add: 'Unknown rule: ' , aSymbol asString.
			^ self ].

	projectLanguage ifNil: [ ^ self ].

	((MCIQualityRules ruleAt: aSymbol) applicableFor: projectLanguage) ifFalse: [
		errors add: 'Rule #' , aSymbol , ' is not applicable to language #' , projectLanguage ]
]

{ #category : 'validation' }
MooseCIConfig >> checkRulesInto: errors [

	rules ifNil: [
			errors add: 'rules must not be empty'.
			^ errors ].

	rules isCollection ifFalse: [
			errors add: 'rules must be a collection'.
			^ errors ].

	rules isEmpty ifTrue: [
			errors add: 'rules must not be empty'.
			^ errors ].

	rules do: [ :each |
			each isAssociation
				ifTrue: [
						each key = MCIArchitectureRule key
							ifTrue: [ self checkArchitecture: each value into: errors ]
							ifFalse: [ self checkThresholdsValue: each into: errors ] ]
				ifFalse: [
						self checkRuleSymbol: each into: errors.
						self checkBareRuleThresholds: each into: errors ] ]
]

{ #category : 'validation' }
MooseCIConfig >> checkSettings: someSettings ofView: aView named: aLabel into: errors [
	"An unknown view is already reported: its settings are not checked"

	| accepted |
	someSettings isDictionary ifFalse: [ ^ errors add: '#settings of ' , aLabel , ' must be a dictionary' ].
	accepted := MCIVisualization settings at: aView ifAbsent: [ ^ self ].
	someSettings keysAndValuesDo: [ :setting :value |
			accepted
				at: setting
				ifPresent: [ :values |
						(values includesKey: value) ifFalse: [
								errors add: 'Wrong value ' , value printString , ' for setting #' , setting , ' in ' , aLabel , ' (expected: '
									, (' ' join: (values keys collect: #asString) sorted) , ')' ] ]
				ifAbsent: [ errors add: 'Unknown setting #' , setting , ' in ' , aLabel , ' (expected: ' , (' ' join: accepted keys sorted) , ')' ] ]
]

{ #category : 'validation' }
MooseCIConfig >> checkThresholdsValue: anAssociation into: errors [

	| thresholds ruleClass |
	self checkRuleSymbol: anAssociation key into: errors.
	thresholds := anAssociation value.

	thresholds isDictionary ifFalse: [
			errors add: 'Thresholds for #' , anAssociation key , ' must be a dictionary'.
			^ self ].

	ruleClass := self ruleClassAt: anAssociation key.
	ruleClass ifNil: [ ^ self ].

	self checkMissingThresholdsFor: ruleClass provided: thresholds keys into: errors.

	thresholds keysAndValuesDo: [ :key :value |
			(ruleClass defaultThresholds keys includes: key) ifFalse: [
				errors add: 'unknown threshold #' , key , ' for the rule #' , anAssociation key ].
			value isNumber ifFalse: [
				errors add: 'Thresholds for #' , anAssociation key , ' > #' , key , ' must be a number' ] ]
]

{ #category : 'validation' }
MooseCIConfig >> checkVerveineJInto: errors [

	verveineJ ifNil: [ ^ self ].
	verveineJ isDictionary ifFalse: [ ^ errors add: 'verveineJ must be a dictionary of options' ].

	verveineJ keysAndValuesDo: [ :option :value | (self checkVerveineJOption: option value: value) ifNotNil: [ :error | errors add: error ] ]
]

{ #category : 'validation' }
MooseCIConfig >> checkVerveineJOption: anOption value: aValue [
	"Answer the error of this #verveineJ option, or nil"

	| isPathList |
	isPathList := aValue isArray and: [ aValue allSatisfy: #isString ].
	anOption = #alllocals ifTrue: [ ^ (aValue isKindOf: Boolean) ifFalse: [ 'verveineJ alllocals must be true or false' ] ].
	anOption = #autocp ifTrue: [ ^ aValue isString ifFalse: [ 'verveineJ autocp must be a folder path' ] ].
	anOption = #cp ifTrue: [ ^ isPathList ifFalse: [ 'verveineJ cp must be a list of paths' ] ].
	anOption = #excludepath ifTrue: [ ^ isPathList ifFalse: [ 'verveineJ excludepath must be a list of patterns' ] ].
	^ 'unknown verveineJ option: ' , anOption asString , ' (alllocals, autocp, cp, excludepath)'
]

{ #category : 'validation' }
MooseCIConfig >> checkVisualization: aSpec named: aLabel into: errors [

	aSpec isDictionary ifFalse: [ ^ errors add: aLabel , ' must be a dictionary with #view, #of, and optional #in and #settings' ].
	aSpec
		at: #view
		ifPresent: [ :view |
				(MCIVisualization views includesKey: view) ifFalse: [
					errors add: 'Unknown view #' , view asString , ' in ' , aLabel , ' (expected: ' , (' ' join: MCIVisualization views keys sorted) , ')' ] ]
		ifAbsent: [ errors add: aLabel , ' needs #view' ].
	aSpec
		at: #of
		ifPresent: [ :kind |
				(MCIVisualization kinds includesKey: kind) ifFalse: [
					errors add: 'Unknown kind #' , kind asString , ' in ' , aLabel , ' (expected: ' , (' ' join: MCIVisualization kinds keys sorted) , ')' ] ]
		ifAbsent: [ errors add: aLabel , ' needs #of' ].
	aSpec at: #in ifPresent: [ :regex | self checkRegex: regex for: '#in of ' , aLabel into: errors ].
	aSpec at: #settings ifPresent: [ :settings |
			self
				checkSettings: settings
				ofView: (aSpec at: #view ifAbsent: [ nil ])
				named: aLabel
				into: errors ].
	(aSpec keys reject: [ :key | #( view of in settings ) includes: key ]) do: [ :key | errors add: 'Unknown key #' , key , ' in ' , aLabel ]
]

{ #category : 'validation' }
MooseCIConfig >> checkVisualizationsInto: errors [

	visualizations ifNil: [ ^ self ].
	visualizations isCollection ifFalse: [ ^ errors add: 'visualizations must be a collection' ].

	visualizations withIndexDo: [ :each :index | self checkVisualization: each named: 'visualization ' , index printString into: errors ]
]

{ #category : 'accessing' }
MooseCIConfig >> gitProjectUrl [

	^ gitProjectUrl
]

{ #category : 'accessing' }
MooseCIConfig >> gitProjectUrl: aString [

	gitProjectUrl := aString
]

{ #category : 'accessing' }
MooseCIConfig >> ignore [
	"Path patterns (see MCIIgnorePatterns) of the files whose issues are not reported"

	^ ignore
]

{ #category : 'accessing' }
MooseCIConfig >> ignore: someGlobs [

	ignore := someGlobs
]

{ #category : 'accessing' }
MooseCIConfig >> ignoredFiles [

	^ MCIIgnorePatterns on: (ignore ifNil: [ #(  ) ])
]

{ #category : 'accessing' }
MooseCIConfig >> isRemote [

	^ isRemote
]

{ #category : 'accessing' }
MooseCIConfig >> isRemote: aBoolean [

	isRemote := aBoolean
]

{ #category : 'accessing' }
MooseCIConfig >> metrics [

	^ metrics
]

{ #category : 'accessing' }
MooseCIConfig >> metrics: anArray [

	metrics := anArray
]

{ #category : 'accessing' }
MooseCIConfig >> outputFormats [

	^ outputFormats
]

{ #category : 'accessing' }
MooseCIConfig >> outputFormats: anArray [

	outputFormats := anArray
]

{ #category : 'accessing' }
MooseCIConfig >> outputPath [

	^ outputPath
]

{ #category : 'accessing' }
MooseCIConfig >> outputPath: aString [

	outputPath := aString
]

{ #category : 'accessing' }
MooseCIConfig >> projectLanguage [

	^ projectLanguage
]

{ #category : 'accessing' }
MooseCIConfig >> projectLanguage: aSymbol [

	projectLanguage := aSymbol
]

{ #category : 'validation' }
MooseCIConfig >> ruleClassAt: aSymbol [

	^ MCIQualityRules allRules detect: [ :each | each key = aSymbol ] ifNone: [ nil ]
]

{ #category : 'accessing' }
MooseCIConfig >> rules [

	^ rules
]

{ #category : 'accessing' }
MooseCIConfig >> rules: anArray [

	rules := anArray
]

{ #category : 'as yet unclassified' }
MooseCIConfig >> toSton [

	^ STON toStringPretty: self
]

{ #category : 'validation' }
MooseCIConfig >> validate [

	| errors |
	errors := self validationErrors.
	errors ifNotEmpty: [ MooseCIConfigValidationError signal: errors ]
]

{ #category : 'validation' }
MooseCIConfig >> validationErrors [

	| errors |
	errors := OrderedCollection new.
	self checkGitProjectUrlInto: errors.
	self checkRulesInto: errors.
	self checkMetricsInto: errors.
	self checkProjectLanguageInto: errors.
	self checkVisualizationsInto: errors.
	self checkIgnoreInto: errors.
	self checkVerveineJInto: errors.
	^ errors
]

{ #category : 'accessing' }
MooseCIConfig >> verveineJ [
	"The VerveineJ options of a Java project (see MCIVerveineJ class>>#fromDictionary:in:), or nil for the defaults"

	^ verveineJ
]

{ #category : 'accessing' }
MooseCIConfig >> verveineJ: aDictionary [

	verveineJ := aDictionary
]

{ #category : 'accessing' }
MooseCIConfig >> visualizations [

	^ visualizations
]

{ #category : 'accessing' }
MooseCIConfig >> visualizations: anArray [

	visualizations := anArray
]
