"
The #ignore patterns of moose-ci.ston: a minimal gitignore-like syntax, matched against the file of an issue (relative to the analyzed project).

	*	any characters except /
	**	any characters, / included (**/ also matches nothing)
	?	one character except /
	a pattern without / matches the file name at any depth

	(MCIIgnorePatterns on: #('generated/**' '*Test.java')) includesFile: 'a/FooTest.java'	&quot;true&quot;
"
Class {
	#name : 'MCIIgnorePatterns',
	#superclass : 'Object',
	#instVars : [
		'matchers'
	],
	#category : 'MooseCI-Core',
	#package : 'MooseCI-Core'
}

{ #category : 'instance creation' }
MCIIgnorePatterns class >> on: someGlobs [

	^ self new initializeOn: someGlobs
]

{ #category : 'instance creation' }
MCIIgnorePatterns class >> regexFor: aGlob [
	"A regex matching a whole path, from the minimal glob syntax described in the class comment"

	| glob index |
	glob := aGlob.
	index := 1.
	^ String streamContents: [ :regex |
			  (glob includes: $/) ifFalse: [ regex nextPutAll: '(.*/)?' ].
			  [ index <= glob size ] whileTrue: [
					  | char |
					  char := glob at: index.
					  (char = $* and: [ index < glob size and: [ (glob at: index + 1) = $* ] ])
						  ifTrue: [
								  (index + 2 <= glob size and: [ (glob at: index + 2) = $/ ])
									  ifTrue: [
											  regex nextPutAll: '(.*/)?'.
											  index := index + 3 ]
									  ifFalse: [
											  regex nextPutAll: '.*'.
											  index := index + 2 ] ]
						  ifFalse: [
								  char = $*
									  ifTrue: [ regex nextPutAll: '[^/]*' ]
									  ifFalse: [
											  char = $?
												  ifTrue: [ regex nextPutAll: '[^/]' ]
												  ifFalse: [
														  ('.+()[]{}^$|\' includes: char) ifTrue: [ regex nextPut: $\ ].
														  regex nextPut: char ] ].
								  index := index + 1 ] ] ]
]

{ #category : 'testing' }
MCIIgnorePatterns >> includesFile: aPath [
	"An entity without source file (nil) is never ignored"

	| path |
	aPath isEmptyOrNil ifTrue: [ ^ false ].
	path := (aPath beginsWith: './')
		        ifTrue: [ aPath allButFirst: 2 ]
		        ifFalse: [ aPath ].
	^ matchers anySatisfy: [ :each | each matches: path ]
]

{ #category : 'initialization' }
MCIIgnorePatterns >> initializeOn: someGlobs [

	matchers := someGlobs collect: [ :each | (self class regexFor: each) asRegex ]
]
