"
I test MCIVerveineJ: the VerveineJ command line and where the jar is taken from.
"
Class {
	#name : 'MCIVerveineJTest',
	#superclass : 'TestCase',
	#category : 'MooseCI-Tests',
	#package : 'MooseCI-Tests'
}

{ #category : 'helpers' }
MCIVerveineJTest >> commandWith: aStonDictionary [

	^ (MCIVerveineJ fromDictionary: (STON fromString: aStonDictionary) in: '/project' asFileReference)
		  jar: '/vvj.jar' asFileReference;
		  commandFor: '/project' asFileReference output: '/out.json' asFileReference
]

{ #category : 'tests' }
MCIVerveineJTest >> testAllLocalsCanBeTurnedOff [

	self assert: (self commandWith: '{ #alllocals : false }') equals: 'java -jar "/vvj.jar" -format json -o "/out.json" "/project"'
]

{ #category : 'tests' }
MCIVerveineJTest >> testAutoClasspathIsResolvedInTheProject [

	self
		assert: (self commandWith: '{ #autocp : ''lib'' }')
		equals: 'java -jar "/vvj.jar" -format json -alllocals -autocp "/project/lib" -o "/out.json" "/project"'
]

{ #category : 'tests' }
MCIVerveineJTest >> testCachedJarIsReusedWithoutDownloading [

	| cache jar |
	cache := FileLocator temp / ('mci-vvj-cache-' , UUID new asString).
	jar := cache ensureCreateDirectory / ('VerveineJ-' , MCIVerveineJ defaultVersion , '.jar').
	[
		jar writeStreamDo: [ :stream | stream nextPutAll: 'not a real jar' ].

		self
			assert: (MCIVerveineJ new
					 cacheDirectory: cache;
					 cachedJar)
			equals: jar.
		self assert: jar contents equals: 'not a real jar' ] ensure: [ cache deleteAll ]
]

{ #category : 'tests' }
MCIVerveineJTest >> testClasspathEntriesAreResolvedAndJoined [

	self
		assert: (self commandWith: '{ #cp : [ ''libs/a.jar'', ''/opt/b.jar'' ] }')
		equals: 'java -jar "/vvj.jar" -format json -alllocals -cp "/project/libs/a.jar:/opt/b.jar" -o "/out.json" "/project"'
]

{ #category : 'tests' }
MCIVerveineJTest >> testCommandQuotesPathsAndAsksForJson [

	| verveineJ |
	verveineJ := MCIVerveineJ new
		             jar: '/opt/vvj/VerveineJ.jar' asFileReference;
		             yourself.

	self
		assert: (verveineJ commandFor: '/my project' asFileReference output: '/tmp/out.json' asFileReference)
		equals: 'java -jar "/opt/vvj/VerveineJ.jar" -format json -alllocals -o "/tmp/out.json" "/my project"'
]

{ #category : 'tests' }
MCIVerveineJTest >> testDefaultOptionsGiveTheUsualCommand [

	self
		assert: ((MCIVerveineJ fromDictionary: nil in: '/project' asFileReference)
				 jar: '/vvj.jar' asFileReference;
				 commandFor: '/project' asFileReference output: '/out.json' asFileReference)
		equals: 'java -jar "/vvj.jar" -format json -alllocals -o "/out.json" "/project"'
]

{ #category : 'tests' }
MCIVerveineJTest >> testEachExcludePathGetsItsOwnFlag [

	self
		assert: (self commandWith: '{ #excludepath : [ ''*/generated/*'', ''*Test.java'' ] }')
		equals: 'java -jar "/vvj.jar" -format json -alllocals -excludepath "*/generated/*" -excludepath "*Test.java" -o "/out.json" "/project"'
]
