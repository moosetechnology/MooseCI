"
Tests the validation of #verveineJ in moose-ci.ston.
"
Class {
	#name : 'MCIVerveineJConfigTest',
	#superclass : 'TestCase',
	#category : 'MooseCI-Tests',
	#package : 'MooseCI-Tests'
}

{ #category : 'helpers' }
MCIVerveineJConfigTest >> errorsFor: aStonValue [

	^ (STON fromString: 'MooseCIConfig {
	#projectLanguage : #java,
	#rules : [ #unused_parameter ],
	#isRemote : false,
	#verveineJ : ' , aStonValue , '
}') validationErrors asArray
]

{ #category : 'tests' }
MCIVerveineJConfigTest >> testAllLocalsMustBeABoolean [

	self assert: (self errorsFor: '{ #alllocals : ''yes'' }') equals: #( 'verveineJ alllocals must be true or false' )
]

{ #category : 'tests' }
MCIVerveineJConfigTest >> testAutoClasspathMustBeAPath [

	self assert: (self errorsFor: '{ #autocp : [ ''lib'' ] }') equals: #( 'verveineJ autocp must be a folder path' )
]

{ #category : 'tests' }
MCIVerveineJConfigTest >> testClasspathMustBeAListOfPaths [

	self assert: (self errorsFor: '{ #cp : ''a.jar'' }') equals: #( 'verveineJ cp must be a list of paths' ).
	self assert: (self errorsFor: '{ #cp : [ 3 ] }') equals: #( 'verveineJ cp must be a list of paths' )
]

{ #category : 'tests' }
MCIVerveineJConfigTest >> testExcludePathMustBeAListOfPatterns [

	self assert: (self errorsFor: '{ #excludepath : ''*Test.java'' }') equals: #( 'verveineJ excludepath must be a list of patterns' )
]

{ #category : 'tests' }
MCIVerveineJConfigTest >> testUnknownOption [

	self
		assert: (self errorsFor: '{ #anchor : ''none'' }')
		equals: #( 'unknown verveineJ option: anchor (alllocals, autocp, cp, excludepath)' )
]

{ #category : 'tests' }
MCIVerveineJConfigTest >> testValidVerveineJ [

	self assert:
		(self errorsFor: '{ #alllocals : false, #autocp : ''lib'', #cp : [ ''a.jar'' ], #excludepath : [ ''*/generated/*'' ] }') isEmpty
]

{ #category : 'tests' }
MCIVerveineJConfigTest >> testVerveineJMustBeADictionary [

	self assert: (self errorsFor: '[ ''-alllocals'' ]') equals: #( 'verveineJ must be a dictionary of options' )
]
