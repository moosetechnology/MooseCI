"
MooseCIJavaProjectLoaderTest is a test class for testing the behavior of MooseCIJavaProjectLoader.
"
Class {
	#name : 'MooseCIJavaProjectLoaderTest',
	#superclass : 'TestCase',
	#category : 'MooseCI-Tests',
	#package : 'MooseCI-Tests'
}

{ #category : 'tests' }
MooseCIJavaProjectLoaderTest >> testExcludedFilesAreNotParsed [

	| config model |
	config := MooseCIConfig new
		          verveineJ: { (#excludepath -> #( '*DummyClass.java' )) } asDictionary;
		          yourself.

	model := MooseCIJavaProjectLoader load: MooseCIBridge mockProjectTests / 'java-only' config: config.

	self deny: (model allModelClasses anySatisfy: [ :class | class name = 'DummyClass' ]).
	self assert: (model allModelClasses anySatisfy: [ :class | class name = 'Main' ])
]

{ #category : 'tests' }
MooseCIJavaProjectLoaderTest >> testJavaLoaderIsSelectedForJava [

	self
		assert: (MooseCIProjectLoader forLanguage: #java)
		equals: MooseCIJavaProjectLoader
]

{ #category : 'tests' }
MooseCIJavaProjectLoaderTest >> testLanguageNameSymbol [

	self assert: MooseCIJavaProjectLoader languageNameSymbol equals: #java
]

{ #category : 'tests' }
MooseCIJavaProjectLoaderTest >> testLoadJavaProjectReturnsFamixJavaModel [

	| model projectPath |
	projectPath := MooseCIBridge mockProjectTests / 'java-only'.
	model := MooseCIJavaProjectLoader load: projectPath.

	self assert: (model isKindOf: FamixJavaModel).
	self assert: model isNotEmpty.
	self assert: (model allClasses anySatisfy: [ :c | c name = 'Main' ]).
	self assert: (model allClasses anySatisfy: [ :c | c name = 'DummyClass' ]).
	self assert: (model allClasses anySatisfy: [ :c | c name = 'NoDocstring' ]).
	self
		assert: model rootFolder asFileReference fullName
		equals: projectPath fullName
]

{ #category : 'tests' }
MooseCIJavaProjectLoaderTest >> testLoadLeavesTheProjectFolderUntouched [

	| projectPath |
	projectPath := FileLocator temp / ('mci-java-project-' , UUID new asString).
	projectPath ensureCreateDirectory.
	[
		(MooseCIBridge mockProjectTests / 'java-only' filesMatching: '*.java') do: [ :file | file copyTo: projectPath / file basename ].

		MooseCIJavaProjectLoader load: projectPath.

		self assert: (projectPath children collect: #basename) asSet equals: #( 'DummyClass.java' 'Main.java' 'NoDocstring.java' ) asSet ]
		ensure: [ projectPath deleteAll ]
]
