"
Tests the minimal gitignore-like patterns of #ignore in moose-ci.ston.
"
Class {
	#name : 'MCIIgnorePatternsTest',
	#superclass : 'TestCase',
	#category : 'MooseCI-Tests',
	#package : 'MooseCI-Tests'
}

{ #category : 'helpers' }
MCIIgnorePatternsTest >> patterns: someGlobs [

	^ MCIIgnorePatterns on: someGlobs
]

{ #category : 'tests' }
MCIIgnorePatternsTest >> testDotIsNotAWildcard [

	self deny: ((self patterns: #( '*.py' )) includesFile: 'a_py')
]

{ #category : 'tests' }
MCIIgnorePatternsTest >> testFileNameAtAnyDepth [

	| patterns |
	patterns := self patterns: #( '*Test.java' ).

	self assert: (patterns includesFile: 'FooTest.java').
	self assert: (patterns includesFile: 'a/b/FooTest.java').
	self deny: (patterns includesFile: 'a/Test.java.bak')
]

{ #category : 'tests' }
MCIIgnorePatternsTest >> testFolder [

	| patterns |
	patterns := self patterns: #( 'generated/**' ).

	self assert: (patterns includesFile: 'generated/antlr/SparqlParser.java').
	self deny: (patterns includesFile: 'src/generatedX/A.java').
	self deny: (patterns includesFile: 'src/generated/A.java')
]

{ #category : 'tests' }
MCIIgnorePatternsTest >> testFolderAtAnyDepth [

	| patterns |
	patterns := self patterns: #( '**/test/**' ).

	self assert: (patterns includesFile: 'test/A.py').
	self assert: (patterns includesFile: 'a/test/b/A.py').
	self deny: (patterns includesFile: 'a/tests/A.py')
]

{ #category : 'tests' }
MCIIgnorePatternsTest >> testLeadingDotSlashIsIgnored [

	self assert: ((self patterns: #( 'generated/**' )) includesFile: './generated/A.java')
]

{ #category : 'tests' }
MCIIgnorePatternsTest >> testNoPatternMatchesNothing [

	self deny: ((self patterns: #(  )) includesFile: 'A.java').
	self deny: ((self patterns: #( '*.java' )) includesFile: nil)
]

{ #category : 'tests' }
MCIIgnorePatternsTest >> testOneCharacter [

	| patterns |
	patterns := self patterns: #( '?.py' ).

	self assert: (patterns includesFile: 'a.py').
	self deny: (patterns includesFile: 'ab.py')
]
