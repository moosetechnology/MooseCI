"
I run VerveineJ, the Java parser, to turn a Java folder into a Famix JSON file.

## Where the jar comes from
1. the `VERVEINEJ_JAR` environment variable, when it names an existing file;
2. otherwise the jar of my `defaultVersion` in a cache folder shared by all projects and images (`~/.moose-ci/verveinej`), downloaded from the VerveineJ GitHub releases the first time.

I never write into the parsed folder.

## Main API
- `MCIVerveineJ new parse: aFolder into: aJsonFile`
- `#jar:` to force a jar, `#cacheDirectory:` to use another cache folder.
"
Class {
	#name : 'MCIVerveineJ',
	#superclass : 'Object',
	#instVars : [
		'jar',
		'cacheDirectory'
	],
	#category : 'MooseCI-Core',
	#package : 'MooseCI-Core'
}

{ #category : 'accessing' }
MCIVerveineJ class >> defaultCacheDirectory [

	^ FileLocator home / '.moose-ci' / 'verveinej'
]

{ #category : 'accessing' }
MCIVerveineJ class >> defaultVersion [

	^ 'v5.0.0'
]

{ #category : 'accessing' }
MCIVerveineJ >> assetUrl [
	"The API url of my jar in its GitHub release.
	We go through api.github.com because github.com answers headers longer than Zinc accepts (ZnLineTooLong)"

	| release |
	release := STONJSON fromString: (ZnClient new
			            url: 'https://api.github.com/repos/moosetechnology/VerveineJ/releases/tags/' , self class defaultVersion;
			            enforceHttpSuccess: true;
			            get).
	^ ((release at: 'assets')
		   detect: [ :asset | (asset at: 'name') = self jarName ]
		   ifNone: [ Error signal: 'No ' , self jarName , ' in the VerveineJ release ' , self class defaultVersion ]) at: 'url'
]

{ #category : 'accessing' }
MCIVerveineJ >> cacheDirectory [

	^ cacheDirectory ifNil: [ cacheDirectory := self class defaultCacheDirectory ]
]

{ #category : 'accessing' }
MCIVerveineJ >> cacheDirectory: aFileReference [

	cacheDirectory := aFileReference
]

{ #category : 'accessing' }
MCIVerveineJ >> cachedJar [
	"The jar of my version in the cache folder, downloaded the first time"

	| cached |
	cached := self cacheDirectory ensureCreateDirectory / self jarName.
	cached exists ifFalse: [ self download: cached ].
	^ cached
]

{ #category : 'running' }
MCIVerveineJ >> commandFor: aFolder output: aJsonFile [

	^ 'java -jar {1} -format json -alllocals -o {2} {3}' format: {
			  self jar fullName asComment.
			  aJsonFile fullName asComment.
			  aFolder fullName asComment }
]

{ #category : 'private' }
MCIVerveineJ >> download: aJarFile [
	"Download in a .part file first, so a broken download is never taken for the jar"

	| part |
	part := aJarFile parent / (aJarFile basename , '.part').
	part ensureDelete.
	[
		ZnClient new
			url: self assetUrl;
			accept: 'application/octet-stream';
			enforceHttpSuccess: true;
			downloadTo: part ]
		on: Error
		do: [ :error |
				part ensureDelete.
				Error signal: 'Cannot download VerveineJ ' , self class defaultVersion , ': ' , error description ].
	part renameTo: aJarFile basename
]

{ #category : 'accessing' }
MCIVerveineJ >> environmentJar [

	^ (Smalltalk os environment at: 'VERVEINEJ_JAR' ifAbsent: [ nil ]) ifNotNil: [ :path |
		  path asFileReference ifExists: [ :file | file ] ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
MCIVerveineJ >> jar [
	"The jar named by VERVEINEJ_JAR when it exists, else the cached jar of my version"

	^ jar ifNil: [ jar := self environmentJar ifNil: [ self cachedJar ] ]
]

{ #category : 'accessing' }
MCIVerveineJ >> jar: aFileReference [

	jar := aFileReference
]

{ #category : 'accessing' }
MCIVerveineJ >> jarName [

	^ 'VerveineJ-' , self class defaultVersion , '.jar'
]

{ #category : 'running' }
MCIVerveineJ >> parse: aFolder into: aJsonFile [

	| command |
	command := self commandFor: aFolder asFileReference output: aJsonFile asFileReference.
	(LibC runCommand: command) = 0 ifFalse: [ Error signal: 'VerveineJ command failed: ' , command ]
]
