"
Tests the validation of #ignore in moose-ci.ston.
"
Class {
	#name : 'MCIIgnoreConfigTest',
	#superclass : 'TestCase',
	#category : 'MooseCI-Tests',
	#package : 'MooseCI-Tests'
}

{ #category : 'tests' }
MCIIgnoreConfigTest >> errorsFor: aStonValue [

	^ (STON fromString: 'MooseCIConfig {
	#projectLanguage : #java,
	#rules : [ #unused_parameter ],
	#isRemote : false,
	#ignore : ' , aStonValue , '
}') validationErrors
]

{ #category : 'tests' }
MCIIgnoreConfigTest >> testIgnoreEntriesMustBeStrings [

	self assert: (self errorsFor: '[ ''generated/**'', 3 ]') asArray equals: #( 'ignore entries must be strings: 3' )
]

{ #category : 'tests' }
MCIIgnoreConfigTest >> testIgnoreMustBeAList [

	self assert: (self errorsFor: '''generated/**''') asArray equals: #( 'ignore must be a list of path patterns' )
]

{ #category : 'tests' }
MCIIgnoreConfigTest >> testIgnoredFiles [

	| config |
	config := STON fromString: 'MooseCIConfig { #ignore : [ ''generated/**'' ] }'.

	self assert: (config ignoredFiles includesFile: 'generated/A.java').
	self deny: (MooseCIConfig new ignoredFiles includesFile: 'generated/A.java')
]

{ #category : 'tests' }
MCIIgnoreConfigTest >> testValidIgnore [

	self assert: (self errorsFor: '[ ''generated/**'', ''*Test.java'' ]') isEmpty
]
