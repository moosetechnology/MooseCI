Class {
	#name : 'MooseCIJavaProjectLoader',
	#superclass : 'MooseCIProjectLoader',
	#category : 'MooseCI-Core',
	#package : 'MooseCI-Core'
}

{ #category : 'as yet unclassified' }
MooseCIJavaProjectLoader class >> languageNameSymbol [

	^ #java
]

{ #category : 'as yet unclassified' }
MooseCIJavaProjectLoader class >> load: aProjectFilePath [

	^ self load: aProjectFilePath with: MCIVerveineJ new
]

{ #category : 'as yet unclassified' }
MooseCIJavaProjectLoader class >> load: aProjectFilePath config: aMooseCIConfig [

	^ self load: aProjectFilePath with: (MCIVerveineJ fromDictionary: aMooseCIConfig verveineJ in: aProjectFilePath)
]

{ #category : 'as yet unclassified' }
MooseCIJavaProjectLoader class >> load: aProjectFilePath with: aVerveineJ [

	| folder json model |
	folder := aProjectFilePath asFileReference.
	json := FileLocator temp / ('moose-ci-' , UUID new asString , '.json').
	[
		aVerveineJ parse: folder into: json.
		model := FamixJavaModel new.
		FamixJSONFileImporter new
			model: model;
			inputFile: json;
			run ] ensure: [ json ensureDelete ].

	^ model
		  name: folder basename;
		  rootFolder: aProjectFilePath;
		  yourself
]
